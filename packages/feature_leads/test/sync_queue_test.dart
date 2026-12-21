import 'dart:io';

import 'package:core_common/core_common.dart';
import 'package:core_network/core_network.dart';
import 'package:dio/dio.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  late Directory tempDir;
  late CacheClearerRegistry cacheRegistry;
  late InMemorySessionManager sessionManager;
  late NetworkStatusController networkStatus;
  late MockBackendAdapter mockBackend;
  late Dio dio;
  late HiveLeadsLocalDataSource localDataSource;
  late DioLeadsRemoteDataSource remoteDataSource;
  late SyncQueueServiceImpl syncService;
  late LeadsRepositoryImpl repository;

  const jwtDecoder = JwtDecoder();

  Future<UserSession> signInAs(String email) async {
    final response = await dio.post<Map<String, dynamic>>(
      '/auth/token',
      data: <String, dynamic>{
        'email': email,
        'password': r'Pass@123',
      },
    );
    final tokens = TokenPair(
      accessToken: response.data!['accessToken'] as String,
      refreshToken: response.data!['refreshToken'] as String,
    );
    final session = jwtDecoder.toSession(tokens);
    sessionManager.updateSession(session);
    dio.options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
    return session;
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('tyrios_hive_sync_test_');
    Hive.init(tempDir.path);

    cacheRegistry = CacheClearerRegistry();
    sessionManager = InMemorySessionManager();
    networkStatus = NetworkStatusController.forTesting();
    mockBackend = MockBackendAdapter(
      networkStatus: networkStatus,
      failureRate: 0,
      simulatedLatency: Duration.zero,
      tokenTtl: const Duration(minutes: 10),
    );

    dio = Dio(BaseOptions(baseUrl: 'https://api.dev.tyrios.test'))
      ..httpClientAdapter = mockBackend;

    final boxSuffix = DateTime.now().microsecondsSinceEpoch.toString();
    localDataSource = HiveLeadsLocalDataSource.forTesting(
      cacheClearerRegistry: cacheRegistry,
      leadsBoxName: 'leads_$boxSuffix',
      syncQueueBoxName: 'queue_$boxSuffix',
    );
    remoteDataSource = DioLeadsRemoteDataSource(dio);
    syncService = SyncQueueServiceImpl.forTesting(
      localDataSource: localDataSource,
      remoteDataSource: remoteDataSource,
      networkStatus: networkStatus,
      baseBackoff: const Duration(milliseconds: 5),
    );
    repository = LeadsRepositoryImpl(
      localDataSource,
      remoteDataSource,
      sessionManager,
      networkStatus,
      syncService,
    );
  });

  tearDown(() async {
    await syncService.dispose();
    await networkStatus.dispose();
    await sessionManager.dispose();
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'offline CREATE + UPDATE coalesces into a single persistent CREATE and syncs on reconnect without duplicates',
    () async {
      await signInAs(MockSeedData.rep1Email);

      // Go offline
      networkStatus.setSimulateOffline(true);

      final createRes = await repository.createLead(
        clientId: '11111111-2222-4333-8444-555555555555',
        name: 'Kiran Shetty',
        company: 'Udupi Agro Mart',
        phone: '+91 9845099900',
        status: LeadStatus.newLead,
      );
      expect(createRes.isSuccess, isTrue);

      // Edit the newly created lead while still offline
      final updateRes = await repository.updateLead(
        id: '11111111-2222-4333-8444-555555555555',
        name: 'Kiran Shetty',
        company: 'Udupi Agro Super Mart',
        phone: '+91 9845099911',
        status: LeadStatus.contacted,
      );
      expect(updateRes.isSuccess, isTrue);

      // Queue must hold exactly 1 coalesced CREATE operation
      final pendingBeforeReconnect =
          await localDataSource.getPendingOperations();
      expect(pendingBeforeReconnect, hasLength(1));
      expect(pendingBeforeReconnect.single.type, SyncOperationType.create);
      expect(pendingBeforeReconnect.single.company, 'Udupi Agro Super Mart');
      expect(pendingBeforeReconnect.single.status, LeadStatus.contacted);

      // Verify idempotency directly on mock backend if repeated UUID arrives
      // Reconnect -> automatic queue flush
      final syncedFuture = syncService.events.firstWhere(
        (e) => e is SyncCompletedEvent,
      );
      networkStatus.setSimulateOffline(false);
      await syncedFuture;

      expect(await localDataSource.getPendingCount(), 0);
      final cachedLead = await localDataSource.getLeadById(
        '11111111-2222-4333-8444-555555555555',
      );
      expect(cachedLead, isNotNull);
      expect(cachedLead!.isPendingSync, isFalse);
      expect(cachedLead.company, 'Udupi Agro Super Mart');
      expect(cachedLead.version, 1);

      // Repeating POST /leads with same UUID returns existing lead (no duplicates)
      final duplicatePost = await remoteDataSource.createLead(<String, dynamic>{
        'id': '11111111-2222-4333-8444-555555555555',
        'name': 'Kiran Shetty',
        'company': 'Udupi Agro Super Mart',
        'phone': '+91 9845099911',
        'status': 'contacted',
        'assignedTo': MockSeedData.rep1Email,
      });
      expect(duplicatePost.id, '11111111-2222-4333-8444-555555555555');
    },
  );

  test(
    'offline UPDATE + UPDATE coalesces preserving server baseVersion to prevent self-inflicted 409',
    () async {
      await signInAs(MockSeedData.rep1Email);
      final initialPage = await repository.getLeads(page: 1);
      final targetLead = initialPage.dataOrNull!.items
          .firstWhere((l) => l.status == LeadStatus.newLead);
      expect(targetLead.version, 1);

      networkStatus.setSimulateOffline(true);

      await repository.updateLead(
        id: targetLead.id,
        name: targetLead.name,
        company: targetLead.company,
        phone: targetLead.phone,
        status: LeadStatus.contacted,
      );
      await repository.updateLead(
        id: targetLead.id,
        name: targetLead.name,
        company: '${targetLead.company} (Updated)',
        phone: targetLead.phone,
        status: LeadStatus.qualified,
      );

      final ops = await localDataSource.getPendingOperations();
      expect(ops, hasLength(1));
      expect(ops.single.type, SyncOperationType.update);
      expect(ops.single.baseVersion, 1);
      expect(ops.single.status, LeadStatus.qualified);

      final syncedFuture = syncService.events.firstWhere(
        (e) => e is SyncCompletedEvent,
      );
      networkStatus.setSimulateOffline(false);
      await syncedFuture;

      final synced = await localDataSource.getLeadById(targetLead.id);
      expect(synced!.version, 2);
      expect(synced.status, LeadStatus.qualified);
      expect(synced.isPendingSync, isFalse);
    },
  );

  test(
    'resolves 409 Conflict via Server-Wins: adopts server lead into Hive, clears stale op, and emits conflict event',
    () async {
      await signInAs(MockSeedData.rep1Email);
      final initialPage = await repository.getLeads(page: 1);
      final targetLead = initialPage.dataOrNull!.items
          .firstWhere((l) => l.status == LeadStatus.qualified);

      // Rep goes offline and edits lead (queued at baseVersion=1)
      networkStatus.setSimulateOffline(true);
      await repository.updateLead(
        id: targetLead.id,
        name: targetLead.name,
        company: 'Rep Offline Stale Company',
        phone: targetLead.phone,
        status: LeadStatus.contacted,
      );

      // Meanwhile, Sales Manager marks the lead WON on the server (bumps v1 -> v2)
      mockBackend.mutateLeadOnServer(
        id: targetLead.id,
        status: 'won',
        company: 'Manager Approved Enterprise',
      );

      final events = <SyncEvent>[];
      final sub = syncService.events.listen(events.add);

      // Rep reconnects -> PATCH fails with 409 -> Server-Wins keeps Manager's v2 Won state
      networkStatus.setSimulateOffline(false);
      await syncService.syncPendingOperations();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await sub.cancel();

      expect(await localDataSource.getPendingCount(), 0);
      final resolvedLead = await localDataSource.getLeadById(targetLead.id);
      expect(resolvedLead!.version, 2);
      expect(resolvedLead.status, LeadStatus.won);
      expect(resolvedLead.company, 'Manager Approved Enterprise');
      expect(resolvedLead.isPendingSync, isFalse);
      expect(events.whereType<SyncConflictResolvedEvent>(), hasLength(1));
    },
  );

  test(
    'enforces Role-Based Access in the Data Layer (F4): blocks Sales Rep from setting or reopening Won/Lost',
    () async {
      await signInAs(MockSeedData.rep1Email);
      final page = await repository.getLeads(page: 1);
      final openLead = page.dataOrNull!.items
          .firstWhere((l) => l.status == LeadStatus.newLead);
      final wonLead =
          page.dataOrNull!.items.firstWhere((l) => l.status == LeadStatus.won);

      // 1. Rep cannot create a lead directly as Won
      final createWon = await repository.createLead(
        name: 'Test Customer',
        company: 'Test Retail',
        phone: '+91 9845012345',
        status: LeadStatus.won,
      );
      expect(createWon.failureOrNull, isA<PermissionDeniedFailure>());

      // 2. Rep cannot update an open lead to Lost
      final updateLost = await repository.updateLead(
        id: openLead.id,
        name: openLead.name,
        company: openLead.company,
        phone: openLead.phone,
        status: LeadStatus.lost,
      );
      expect(updateLost.failureOrNull, isA<PermissionDeniedFailure>());

      // 3. Rep cannot reopen a Manager-closed Won lead back to Contacted
      final reopenWon = await repository.updateLead(
        id: wonLead.id,
        name: wonLead.name,
        company: wonLead.company,
        phone: wonLead.phone,
        status: LeadStatus.contacted,
      );
      expect(reopenWon.failureOrNull, isA<PermissionDeniedFailure>());

      // 4. Manager CAN mark the open lead Won
      await signInAs(MockSeedData.managerEmail);
      final managerClose = await repository.updateLead(
        id: openLead.id,
        name: openLead.name,
        company: openLead.company,
        phone: openLead.phone,
        status: LeadStatus.won,
      );
      expect(managerClose.isSuccess, isTrue);
      expect(managerClose.dataOrNull!.status, LeadStatus.won);
    },
  );

  test(
    'retries transient HTTP 500 errors with exponential backoff and completes sync cleanly',
    () async {
      await signInAs(MockSeedData.rep1Email);

      // Enqueue while offline
      networkStatus.setSimulateOffline(true);
      const clientUuid = '99999999-8888-4777-8666-555555555555';
      await repository.createLead(
        clientId: clientUuid,
        name: 'Ganesh Prabhu',
        company: 'Mangaluru Spice House',
        phone: '+91 9845077788',
        status: LeadStatus.newLead,
      );

      // Force 100% HTTP 500 on initial flush -> exhausts 3 immediate retries, item stays persisted
      mockBackend.failureRate = 1.0;
      networkStatus.setSimulateOffline(false);
      await syncService.syncPendingOperations();

      final stillQueued = await localDataSource.getPendingOperations();
      expect(stillQueued, hasLength(1));
      expect(stillQueued.single.retryCount, greaterThanOrEqualTo(1));

      // Server recovers -> next sync pass succeeds with same client UUID
      mockBackend.failureRate = 0.0;
      await syncService.syncPendingOperations();

      expect(await localDataSource.getPendingCount(), 0);
      final synced = await localDataSource.getLeadById(clientUuid);
      expect(synced, isNotNull);
      expect(synced!.isPendingSync, isFalse);
    },
  );
}
