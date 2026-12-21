import 'dart:async';

import 'package:core_common/core_common.dart';
import 'package:core_network/core_network.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/lead.dart';
import '../../domain/entities/sync_event.dart';
import '../../domain/entities/sync_operation.dart';
import '../../domain/services/sync_queue_service.dart';
import '../datasources/leads_local_data_source.dart';
import '../datasources/leads_remote_data_source.dart';
import '../models/lead_mapper.dart';

@LazySingleton(as: SyncQueueService)
class SyncQueueServiceImpl implements SyncQueueService {
  SyncQueueServiceImpl(
    this._localDataSource,
    this._remoteDataSource,
    this._networkStatus,
  )   : _baseBackoff = const Duration(milliseconds: 500),
        _maxImmediateRetries = 3 {
    _subscribeToConnectivity();
  }

  @visibleForTesting
  SyncQueueServiceImpl.forTesting({
    required LeadsLocalDataSource localDataSource,
    required LeadsRemoteDataSource remoteDataSource,
    required NetworkStatusController networkStatus,
    Duration baseBackoff = const Duration(milliseconds: 10),
    int maxImmediateRetries = 3,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource,
        _networkStatus = networkStatus,
        _baseBackoff = baseBackoff,
        _maxImmediateRetries = maxImmediateRetries {
    _subscribeToConnectivity();
  }

  final LeadsLocalDataSource _localDataSource;
  final LeadsRemoteDataSource _remoteDataSource;
  final NetworkStatusController _networkStatus;
  final Duration _baseBackoff;
  final int _maxImmediateRetries;

  final StreamController<SyncEvent> _eventController =
      StreamController<SyncEvent>.broadcast();

  StreamSubscription<bool>? _connectivitySub;
  Timer? _scheduledRetryTimer;
  Future<void>? _activeSyncFuture;
  bool _isSyncing = false;
  bool _isDisposed = false;
  bool _resyncRequestedWhileBusy = false;

  @override
  Stream<SyncEvent> get events => _eventController.stream;

  @override
  bool get isSyncing => _isSyncing;

  void _subscribeToConnectivity() {
    _connectivitySub = _networkStatus.onOnlineChanged.listen((isOnline) {
      if (isOnline) {
        AppLogger.info(
          'SYNC',
          'Network online detected -> flushing persistent offline sync queue.',
        );
        unawaited(syncPendingOperations());
      }
    });
  }

  @override
  Future<int> getPendingCount() => _localDataSource.getPendingCount();

  @override
  Future<void> onOperationEnqueued() async {
    final count = await _localDataSource.getPendingCount();
    _emit(SyncEvent.queueChanged(pendingCount: count));
    if (_networkStatus.isOnline) {
      unawaited(syncPendingOperations());
    }
  }

  @override
  Future<void> syncPendingOperations() async {
    if (_isDisposed || _networkStatus.isOffline) {
      return;
    }

    if (_isSyncing) {
      _resyncRequestedWhileBusy = true;
      return _activeSyncFuture ?? Future<void>.value();
    }

    final future = _runSyncLoop();
    _activeSyncFuture = future;
    try {
      await future;
    } finally {
      if (identical(_activeSyncFuture, future)) {
        _activeSyncFuture = null;
      }
    }
  }

  Future<void> _runSyncLoop() async {
    _scheduledRetryTimer?.cancel();
    _isSyncing = true;

    var syncedInPass = 0;

    try {
      do {
        _resyncRequestedWhileBusy = false;
        if (_isDisposed) break;
        final pending = await _localDataSource.getPendingOperations();
        if (pending.isEmpty || _isDisposed) {
          break;
        }

        AppLogger.info(
          'SYNC',
          'Starting sync pass for ${pending.length} queued operation(s)...',
        );

        for (final snapshotOp in pending) {
          if (_isDisposed || _networkStatus.isOffline) {
            if (!_isDisposed) {
              AppLogger.warn('SYNC', 'Offline mid-sync; pausing queue flush.');
            }
            break;
          }

          // Re-read latest coalesced version of this lead's operation from Hive.
          final currentOp = await _localDataSource.getPendingOperationForLead(
            snapshotOp.leadId,
          );
          if (currentOp == null || _isDisposed) {
            continue;
          }

          final stopPass = await _processSingleOperation(
            currentOp,
            onSynced: () => syncedInPass++,
          );
          if (stopPass || _isDisposed) {
            break;
          }
        }
      } while (!_isDisposed &&
          _resyncRequestedWhileBusy &&
          _networkStatus.isOnline);
    } finally {
      _isSyncing = false;
      if (!_isDisposed) {
        final remaining = await _localDataSource.getPendingCount();
        _emit(SyncEvent.queueChanged(pendingCount: remaining));
        if (syncedInPass > 0) {
          _emit(
            SyncEvent.synced(
              syncedCount: syncedInPass,
              remainingCount: remaining,
            ),
          );
        }
      }
    }
  }

  /// Returns `true` if the sync pass should pause (e.g. network offline or exhausted 5xx backoff).
  Future<bool> _processSingleOperation(
    SyncOperation op, {
    required VoidCallback onSynced,
  }) async {
    for (var attempt = 0; attempt < _maxImmediateRetries; attempt++) {
      if (_networkStatus.isOffline) {
        return true;
      }

      if (attempt > 0) {
        final delay = _baseBackoff * (1 << (attempt - 1));
        AppLogger.info(
          'SYNC',
          'Exponential backoff retry #$attempt for lead ${op.leadId} after ${delay.inMilliseconds}ms',
        );
        await Future<void>.delayed(delay);
      }

      try {
        final Lead syncedLead;
        if (op.type == SyncOperationType.create) {
          syncedLead = await _remoteDataSource.createLead(<String, dynamic>{
            'id': op.leadId,
            'name': op.name,
            'company': op.company,
            'phone': op.phone,
            'status': op.status.apiValue,
            'assignedTo': op.assignedTo,
          });
        } else {
          syncedLead = await _remoteDataSource.patchLead(
            op.leadId,
            <String, dynamic>{
              'name': op.name,
              'company': op.company,
              'phone': op.phone,
              'status': op.status.apiValue,
              'assignedTo': op.assignedTo,
              'version': op.baseVersion,
            },
          );
        }

        if (_isDisposed) {
          return true;
        }
        await _localDataSource.upsertLead(
          syncedLead.copyWith(isPendingSync: false),
        );
        await _localDataSource.removePendingOperation(op.leadId);
        AppLogger.info(
          'SYNC',
          'Synced ${op.type.name.toUpperCase()} for lead ${op.leadId} -> server v${syncedLead.version}',
        );
        onSynced();
        return false;
      } on DioException catch (e) {
        final statusCode = e.response?.statusCode;

        // 409 Conflict -> Server-Wins strategy: adopt server's authoritative state,
        // drop the stale queued edit so the queue never blocks, and notify the user.
        if (statusCode == 409) {
          await _resolveConflictServerWins(op, e);
          return false;
        }

        // Unrecoverable client error (400, 403, 404) -> drop poison item & notify.
        if (statusCode != null &&
            statusCode >= 400 &&
            statusCode < 500 &&
            statusCode != 401) {
          AppLogger.warn(
            'SYNC',
            'Dropping rejected operation (${op.type.name} ${op.leadId}, HTTP $statusCode)',
          );
          await _localDataSource.removePendingOperation(op.leadId);
          final remaining = await _localDataSource.getPendingCount();
          _emit(
            SyncEvent.syncFailed(
              failure: DioErrorMapper.map(e),
              remainingCount: remaining,
            ),
          );
          return false;
        }

        final failure = DioErrorMapper.map(e);
        if (failure is NetworkFailure) {
          return true;
        }

        // Transient 5xx -> retry up to _maxImmediateRetries with exponential backoff.
        if (attempt == _maxImmediateRetries - 1) {
          final updatedOp = op.copyWith(retryCount: op.retryCount + 1);
          await _localDataSource.putPendingOperation(updatedOp);
          final remaining = await _localDataSource.getPendingCount();
          AppLogger.warn(
            'SYNC',
            '5xx persisted after $_maxImmediateRetries attempts for lead ${op.leadId}; keeping in queue.',
          );
          _emit(
            SyncEvent.syncFailed(
              failure: failure,
              remainingCount: remaining,
            ),
          );
          _scheduleDeferredRetry();
          return true;
        }
      }
    }
    return false;
  }

  Future<void> _resolveConflictServerWins(
    SyncOperation op,
    DioException conflictError,
  ) async {
    Lead? serverLead;
    final data = conflictError.response?.data;
    if (data is Map && data['serverLead'] is Map) {
      serverLead = LeadMapper.fromJson(
        Map<String, dynamic>.from(data['serverLead'] as Map),
        isPendingSync: false,
      );
    } else {
      try {
        serverLead = await _remoteDataSource.getLeadById(op.leadId);
      } catch (_) {
        // Ignore fallback error if offline right after 409.
      }
    }

    await _localDataSource.removePendingOperation(op.leadId);

    if (serverLead != null) {
      await _localDataSource.upsertLead(
        serverLead.copyWith(isPendingSync: false),
      );
      AppLogger.warn(
        'SYNC',
        '409 Conflict resolved (Server-Wins) on "${serverLead.name}" -> kept server v${serverLead.version}',
      );
      _emit(
        SyncEvent.conflictResolved(
          leadId: serverLead.id,
          leadName: serverLead.name,
          serverVersion: serverLead.version,
        ),
      );
    }
  }

  void _scheduleDeferredRetry() {
    _scheduledRetryTimer?.cancel();
    if (_baseBackoff >= const Duration(milliseconds: 100)) {
      _scheduledRetryTimer = Timer(const Duration(seconds: 5), () {
        if (_networkStatus.isOnline) {
          unawaited(syncPendingOperations());
        }
      });
    }
  }

  void _emit(SyncEvent event) {
    if (!_eventController.isClosed) {
      _eventController.add(event);
    }
  }

  @disposeMethod
  @override
  Future<void> dispose() async {
    _isDisposed = true;
    _scheduledRetryTimer?.cancel();
    await _connectivitySub?.cancel();
    if (_activeSyncFuture != null) {
      await _activeSyncFuture;
    }
    await _eventController.close();
  }
}
