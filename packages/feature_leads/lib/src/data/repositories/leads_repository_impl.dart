import 'package:core_common/core_common.dart';
import 'package:core_network/core_network.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/lead.dart';
import '../../domain/entities/lead_status.dart';
import '../../domain/entities/paginated_leads.dart';
import '../../domain/entities/sync_operation.dart';
import '../../domain/repositories/leads_repository.dart';
import '../../domain/services/sync_queue_service.dart';
import '../../domain/validators/lead_validators.dart';
import '../datasources/leads_local_data_source.dart';
import '../datasources/leads_remote_data_source.dart';

@LazySingleton(as: LeadsRepository)
class LeadsRepositoryImpl implements LeadsRepository {
  const LeadsRepositoryImpl(
    this._localDataSource,
    this._remoteDataSource,
    this._sessionProvider,
    this._networkStatus,
    this._syncQueueService,
  );

  static const int _pageSize = 20;
  static const Uuid _uuid = Uuid();

  final LeadsLocalDataSource _localDataSource;
  final LeadsRemoteDataSource _remoteDataSource;
  final SessionProvider _sessionProvider;
  final NetworkStatusController _networkStatus;
  final SyncQueueService _syncQueueService;

  @override
  Future<Result<PaginatedLeads>> getLeads({
    int page = 1,
    String query = '',
  }) async {
    final session = _sessionProvider.currentSession;
    if (session == null) {
      return const Err<PaginatedLeads>(Failure.unauthorized());
    }

    final safePage = page < 1 ? 1 : page;
    final trimmedQuery = query.trim();

    if (_networkStatus.isOffline) {
      return _loadFromOfflineCache(
        page: safePage,
        query: trimmedQuery,
        session: session,
      );
    }

    try {
      final remotePage = await _remoteDataSource.getLeads(
        page: safePage,
        query: trimmedQuery,
      );

      final pendingOps = await _localDataSource.getPendingOperations();
      final pendingById = <String, SyncOperation>{
        for (final op in pendingOps) op.leadId: op,
      };

      // Cache remote items in Hive without clobbering unsynced local mutations.
      final toCache = <Lead>[];
      final mergedItems = <Lead>[];

      for (final remoteLead in remotePage.items) {
        final pendingOp = pendingById[remoteLead.id];
        if (pendingOp != null) {
          final overlaid = _applyPendingOverlay(remoteLead, pendingOp);
          mergedItems.add(overlaid);
          toCache.add(overlaid);
        } else {
          mergedItems.add(remoteLead);
          toCache.add(remoteLead);
        }
      }

      await _localDataSource.upsertLeads(toCache);

      // Include any pending offline-created leads on Page 1 that haven't synced yet.
      if (safePage == 1) {
        final existingIds = mergedItems.map((e) => e.id).toSet();
        final unsyncedCreates = pendingOps
            .where(
              (op) =>
                  op.type == SyncOperationType.create &&
                  !existingIds.contains(op.leadId) &&
                  _matchesSessionAndQuery(op, session, trimmedQuery),
            )
            .toList()
          ..sort((a, b) => b.enqueuedAt.compareTo(a.enqueuedAt));

        for (final createOp in unsyncedCreates.reversed) {
          final localLead = await _localDataSource.getLeadById(createOp.leadId);
          if (localLead != null) {
            mergedItems.insert(0, localLead.copyWith(isPendingSync: true));
          }
        }
      }

      return Success<PaginatedLeads>(
        remotePage.copyWith(
          items: mergedItems,
          isFromCache: false,
        ),
      );
    } on DioException catch (e) {
      final failure = DioErrorMapper.map(e);
      if (failure is NetworkFailure) {
        return _loadFromOfflineCache(
          page: safePage,
          query: trimmedQuery,
          session: session,
        );
      }
      return Err<PaginatedLeads>(failure);
    }
  }

  @override
  Future<Result<Lead?>> getLeadById(String id) async {
    final session = _sessionProvider.currentSession;
    if (session == null) {
      return const Err<Lead?>(Failure.unauthorized());
    }

    final cached = await _localDataSource.getLeadById(id);
    if (cached != null) {
      if (!session.role.isManager && cached.assignedTo != session.email) {
        return const Err<Lead?>(
          Failure.permissionDenied(
            message: 'Sales Reps can only access their own leads.',
          ),
        );
      }
      return Success<Lead?>(cached);
    }

    if (_networkStatus.isOffline) {
      return const Success<Lead?>(null);
    }

    try {
      final remote = await _remoteDataSource.getLeadById(id);
      await _localDataSource.upsertLead(remote);
      return Success<Lead?>(remote);
    } on DioException catch (e) {
      return Err<Lead?>(DioErrorMapper.map(e));
    }
  }

  @override
  Future<Result<Lead>> createLead({
    String? clientId,
    required String name,
    required String company,
    required String phone,
    required LeadStatus status,
    String? assignedTo,
  }) async {
    final session = _sessionProvider.currentSession;
    if (session == null) {
      return const Err<Lead>(Failure.unauthorized());
    }

    // F4: Enforce Role-Based Access in the Data Layer using JWT role claim.
    final rbacViolation = LeadValidators.validateRoleStatusTransition(
      role: session.role,
      targetStatus: status,
    );
    if (rbacViolation != null) {
      AppLogger.warn(
        'RBAC',
        'Data layer rejected createLead by ${session.email} (${session.role.claimValue}) with status=${status.apiValue}',
      );
      return Err<Lead>(Failure.permissionDenied(message: rbacViolation));
    }

    final validationFailure = _validateFields(
      name: name,
      company: company,
      phone: phone,
    );
    if (validationFailure != null) {
      return Err<Lead>(validationFailure);
    }

    final leadId = (clientId != null && clientId.trim().isNotEmpty)
        ? clientId.trim()
        : _uuid.v4();
    final effectiveAssignedTo = session.role.isManager
        ? ((assignedTo != null && assignedTo.trim().isNotEmpty)
            ? assignedTo.trim()
            : session.email)
        : session.email;
    final now = DateTime.now().toUtc();

    final optimisticLead = Lead(
      id: leadId,
      name: name.trim(),
      company: company.trim(),
      phone: phone.trim(),
      status: status,
      assignedTo: effectiveAssignedTo,
      version: 1,
      updatedAt: now,
      isPendingSync: true,
    );

    final operation = SyncOperation(
      leadId: leadId,
      type: SyncOperationType.create,
      name: optimisticLead.name,
      company: optimisticLead.company,
      phone: optimisticLead.phone,
      status: optimisticLead.status,
      assignedTo: optimisticLead.assignedTo,
      baseVersion: 1,
      enqueuedAt: now,
    );

    await _localDataSource.upsertLead(optimisticLead);
    await _localDataSource.putPendingOperation(operation);
    await _syncQueueService.onOperationEnqueued();

    AppLogger.info(
      'LEADS',
      'Enqueued CREATE for lead $leadId (${optimisticLead.name}) [online=${_networkStatus.isOnline}]',
    );
    return Success<Lead>(optimisticLead);
  }

  @override
  Future<Result<Lead>> updateLead({
    required String id,
    required String name,
    required String company,
    required String phone,
    required LeadStatus status,
    String? assignedTo,
  }) async {
    final session = _sessionProvider.currentSession;
    if (session == null) {
      return const Err<Lead>(Failure.unauthorized());
    }

    final existingLead = await _localDataSource.getLeadById(id);
    if (existingLead == null) {
      return const Err<Lead>(
        Failure.cache(message: 'Cannot edit lead: local record not found.'),
      );
    }

    if (!session.role.isManager && existingLead.assignedTo != session.email) {
      AppLogger.warn(
        'RBAC',
        'Data layer rejected updateLead: ${session.email} does not own lead $id',
      );
      return const Err<Lead>(
        Failure.permissionDenied(
          message: 'Sales Reps can only edit their own leads.',
        ),
      );
    }

    // F4: Enforce Won/Lost status rules in the Data Layer using JWT role claim.
    final rbacViolation = LeadValidators.validateRoleStatusTransition(
      role: session.role,
      targetStatus: status,
      existingStatus: existingLead.status,
    );
    if (rbacViolation != null) {
      AppLogger.warn(
        'RBAC',
        'Data layer rejected updateLead by ${session.email} (${session.role.claimValue}): ${existingLead.status.apiValue} -> ${status.apiValue}',
      );
      return Err<Lead>(Failure.permissionDenied(message: rbacViolation));
    }

    final validationFailure = _validateFields(
      name: name,
      company: company,
      phone: phone,
    );
    if (validationFailure != null) {
      return Err<Lead>(validationFailure);
    }

    final effectiveAssignedTo = session.role.isManager
        ? ((assignedTo != null && assignedTo.trim().isNotEmpty)
            ? assignedTo.trim()
            : existingLead.assignedTo)
        : existingLead.assignedTo;
    final now = DateTime.now().toUtc();

    // Queue coalescing:
    // - CREATE + UPDATE -> keep single CREATE with latest fields (baseVersion: 1)
    // - UPDATE + UPDATE -> keep single UPDATE preserving original server baseVersion
    final existingOp = await _localDataSource.getPendingOperationForLead(id);
    final SyncOperation coalescedOp;
    if (existingOp != null && existingOp.type == SyncOperationType.create) {
      coalescedOp = existingOp.copyWith(
        name: name.trim(),
        company: company.trim(),
        phone: phone.trim(),
        status: status,
        assignedTo: effectiveAssignedTo,
        retryCount: 0,
      );
      AppLogger.info(
        'SYNC',
        'Coalesced CREATE + UPDATE into single CREATE for lead $id',
      );
    } else if (existingOp != null &&
        existingOp.type == SyncOperationType.update) {
      coalescedOp = existingOp.copyWith(
        name: name.trim(),
        company: company.trim(),
        phone: phone.trim(),
        status: status,
        assignedTo: effectiveAssignedTo,
        retryCount: 0,
      );
      AppLogger.info(
        'SYNC',
        'Coalesced UPDATE + UPDATE into single PATCH (baseVersion=v${existingOp.baseVersion}) for lead $id',
      );
    } else {
      coalescedOp = SyncOperation(
        leadId: id,
        type: SyncOperationType.update,
        name: name.trim(),
        company: company.trim(),
        phone: phone.trim(),
        status: status,
        assignedTo: effectiveAssignedTo,
        baseVersion: existingLead.version,
        enqueuedAt: now,
      );
    }

    final updatedLocalLead = existingLead.copyWith(
      name: coalescedOp.name,
      company: coalescedOp.company,
      phone: coalescedOp.phone,
      status: coalescedOp.status,
      assignedTo: coalescedOp.assignedTo,
      version: coalescedOp.baseVersion,
      updatedAt: now,
      isPendingSync: true,
    );

    await _localDataSource.upsertLead(updatedLocalLead);
    await _localDataSource.putPendingOperation(coalescedOp);
    await _syncQueueService.onOperationEnqueued();

    return Success<Lead>(updatedLocalLead);
  }

  Future<Result<PaginatedLeads>> _loadFromOfflineCache({
    required int page,
    required String query,
    required UserSession session,
  }) async {
    try {
      final allCached = await _localDataSource.getAllCachedLeads();
      final lowerQuery = query.toLowerCase();

      final filtered = allCached.where((lead) {
        if (!session.role.isManager && lead.assignedTo != session.email) {
          return false;
        }
        if (lowerQuery.isNotEmpty) {
          return lead.name.toLowerCase().contains(lowerQuery);
        }
        return true;
      }).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      final total = filtered.length;
      final start = (page - 1) * _pageSize;
      final slice = start >= total
          ? <Lead>[]
          : filtered.skip(start).take(_pageSize).toList();

      return Success<PaginatedLeads>(
        PaginatedLeads(
          items: slice,
          page: page,
          pageSize: _pageSize,
          totalCount: total,
          hasMore: start + slice.length < total,
          isFromCache: true,
        ),
      );
    } catch (e) {
      return Err<PaginatedLeads>(
        Failure.cache(message: 'Failed reading offline leads cache: $e'),
      );
    }
  }

  Lead _applyPendingOverlay(Lead remoteLead, SyncOperation pendingOp) {
    return remoteLead.copyWith(
      name: pendingOp.name,
      company: pendingOp.company,
      phone: pendingOp.phone,
      status: pendingOp.status,
      assignedTo: pendingOp.assignedTo,
      isPendingSync: true,
    );
  }

  bool _matchesSessionAndQuery(
    SyncOperation op,
    UserSession session,
    String query,
  ) {
    if (!session.role.isManager && op.assignedTo != session.email) {
      return false;
    }
    if (query.isNotEmpty) {
      return op.name.toLowerCase().contains(query.toLowerCase());
    }
    return true;
  }

  Failure? _validateFields({
    required String name,
    required String company,
    required String phone,
  }) {
    final nameErr = LeadValidators.validateName(name);
    if (nameErr != null) return Failure.validation(message: nameErr);

    final companyErr = LeadValidators.validateCompany(company);
    if (companyErr != null) return Failure.validation(message: companyErr);

    final phoneErr = LeadValidators.validatePhone(phone);
    if (phoneErr != null) return Failure.validation(message: phoneErr);

    return null;
  }
}
