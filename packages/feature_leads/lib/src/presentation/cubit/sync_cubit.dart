import 'dart:async';

import 'package:core_common/core_common.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/sync_event.dart';
import '../../domain/services/sync_queue_service.dart';
import 'sync_state.dart';

@injectable
class SyncCubit extends Cubit<SyncState> {
  SyncCubit(
    this._syncQueueService,
    this._networkStatus,
  ) : super(
          SyncState(
            isOffline: _networkStatus.isOffline,
            isSimulatingOffline: _networkStatus.isSimulatingOffline,
            isSyncing: _syncQueueService.isSyncing,
          ),
        ) {
    unawaited(_loadInitialCount());
    _networkSub = _networkStatus.onOnlineChanged.listen((isOnline) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isOffline: !isOnline,
          isSimulatingOffline: _networkStatus.isSimulatingOffline,
        ),
      );
    });
    _syncSub = _syncQueueService.events.listen(_onSyncEvent);
  }

  final SyncQueueService _syncQueueService;
  final NetworkStatusController _networkStatus;

  StreamSubscription<bool>? _networkSub;
  StreamSubscription<SyncEvent>? _syncSub;

  Future<void> _loadInitialCount() async {
    final count = await _syncQueueService.getPendingCount();
    if (!isClosed) {
      emit(state.copyWith(pendingCount: count));
    }
  }

  void _onSyncEvent(SyncEvent event) {
    if (isClosed) return;
    switch (event) {
      case SyncQueueChanged(:final pendingCount):
        emit(
          state.copyWith(
            pendingCount: pendingCount,
            isSyncing: _syncQueueService.isSyncing,
          ),
        );
      case SyncCompletedEvent(:final syncedCount, :final remainingCount):
        emit(
          state.copyWith(
            pendingCount: remainingCount,
            isSyncing: false,
            noticeMessage:
                'Synced $syncedCount offline change${syncedCount == 1 ? '' : 's'} to server.',
            isConflictNotice: false,
          ),
        );
      case SyncConflictResolvedEvent(:final leadName, :final serverVersion):
        emit(
          state.copyWith(
            isSyncing: _syncQueueService.isSyncing,
            noticeMessage:
                'Conflict (409) on "$leadName": kept latest server version (v$serverVersion).',
            isConflictNotice: true,
          ),
        );
      case SyncFailedEvent(:final failure, :final remainingCount):
        emit(
          state.copyWith(
            pendingCount: remainingCount,
            isSyncing: false,
            noticeMessage: 'Sync paused: ${failure.message}',
            isConflictNotice: false,
          ),
        );
    }
  }

  void toggleSimulateOffline(bool value) {
    _networkStatus.setSimulateOffline(value);
    emit(
      state.copyWith(
        isSimulatingOffline: value,
        isOffline: _networkStatus.isOffline,
      ),
    );
  }

  Future<void> syncNow() async {
    if (state.isOffline) return;
    emit(state.copyWith(isSyncing: true));
    await _syncQueueService.syncPendingOperations();
    if (!isClosed) {
      final count = await _syncQueueService.getPendingCount();
      emit(state.copyWith(isSyncing: false, pendingCount: count));
    }
  }

  void dismissNotice() {
    emit(state.copyWith(noticeMessage: null, isConflictNotice: false));
  }

  @override
  Future<void> close() async {
    await _networkSub?.cancel();
    await _syncSub?.cancel();
    return super.close();
  }
}
