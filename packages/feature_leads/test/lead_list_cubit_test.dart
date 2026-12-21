import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:core_common/core_common.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLeadsRepository extends Mock implements LeadsRepository {}

class _MockSyncQueueService extends Mock implements SyncQueueService {}

void main() {
  late _MockLeadsRepository repository;
  late _MockSyncQueueService syncService;
  late StreamController<SyncEvent> syncEventsController;

  Lead sampleLead(int index, {String? name}) {
    return Lead(
      id: 'lead_$index',
      name: name ?? 'Customer $index',
      company: 'Karnataka Store $index',
      phone: '+91 9845011201',
      status: LeadStatus.newLead,
      assignedTo: 'rep1@tyrios.test',
      version: 1,
      updatedAt: DateTime.utc(2026, 6, 1),
    );
  }

  setUp(() {
    repository = _MockLeadsRepository();
    syncService = _MockSyncQueueService();
    syncEventsController = StreamController<SyncEvent>.broadcast();
    when(() => syncService.events)
        .thenAnswer((_) => syncEventsController.stream);
  });

  tearDown(() async {
    await syncEventsController.close();
  });

  blocTest<LeadListCubit, LeadListState>(
    'loadInitial emits loading then populated first page of 20 leads',
    build: () {
      when(() => repository.getLeads(page: 1, query: '')).thenAnswer(
        (_) async => Success<PaginatedLeads>(
          PaginatedLeads(
            items: List<Lead>.generate(20, (i) => sampleLead(i + 1)),
            page: 1,
            pageSize: 20,
            totalCount: 22,
            hasMore: true,
          ),
        ),
      );
      return LeadListCubit(repository, syncService);
    },
    act: (cubit) => cubit.loadInitial(),
    expect: () => <Matcher>[
      isA<LeadListState>()
          .having((s) => s.isInitialLoading, 'isInitialLoading', isTrue),
      isA<LeadListState>()
          .having((s) => s.isInitialLoading, 'isInitialLoading', isFalse)
          .having((s) => s.leads.length, 'leads.length', 20)
          .having((s) => s.hasMore, 'hasMore', isTrue)
          .having((s) => s.totalCount, 'totalCount', 22),
    ],
  );

  blocTest<LeadListCubit, LeadListState>(
    'loadInitial emits initialFailure when HTTP 500 occurs with empty list',
    build: () {
      when(() => repository.getLeads(page: 1, query: '')).thenAnswer(
        (_) async => const Err<PaginatedLeads>(
          Failure.server(
            message: 'Simulated transient server error (HTTP 500).',
            statusCode: 500,
          ),
        ),
      );
      return LeadListCubit(repository, syncService);
    },
    act: (cubit) => cubit.loadInitial(),
    expect: () => <Matcher>[
      isA<LeadListState>()
          .having((s) => s.isInitialLoading, 'isInitialLoading', isTrue),
      isA<LeadListState>()
          .having((s) => s.isInitialLoading, 'isInitialLoading', isFalse)
          .having((s) => s.initialFailure, 'initialFailure', isA<ServerFailure>()),
    ],
  );

  blocTest<LeadListCubit, LeadListState>(
    'loadNextPage appends page 2 items and updates hasMore to false',
    build: () {
      when(() => repository.getLeads(page: 1, query: '')).thenAnswer(
        (_) async => Success<PaginatedLeads>(
          PaginatedLeads(
            items: List<Lead>.generate(20, (i) => sampleLead(i + 1)),
            page: 1,
            pageSize: 20,
            totalCount: 22,
            hasMore: true,
          ),
        ),
      );
      when(() => repository.getLeads(page: 2, query: '')).thenAnswer(
        (_) async => Success<PaginatedLeads>(
          PaginatedLeads(
            items: <Lead>[sampleLead(21), sampleLead(22)],
            page: 2,
            pageSize: 20,
            totalCount: 22,
            hasMore: false,
          ),
        ),
      );
      return LeadListCubit(repository, syncService);
    },
    act: (cubit) async {
      await cubit.loadInitial();
      await cubit.loadNextPage();
    },
    expect: () => <Matcher>[
      isA<LeadListState>()
          .having((s) => s.isInitialLoading, 'isInitialLoading', isTrue),
      isA<LeadListState>()
          .having((s) => s.leads.length, 'page 1 count', 20)
          .having((s) => s.hasMore, 'hasMore', isTrue),
      isA<LeadListState>()
          .having((s) => s.isLoadingMore, 'isLoadingMore', isTrue),
      isA<LeadListState>()
          .having((s) => s.isLoadingMore, 'isLoadingMore', isFalse)
          .having((s) => s.leads.length, 'combined count', 22)
          .having((s) => s.currentPage, 'currentPage', 2)
          .having((s) => s.hasMore, 'hasMore', isFalse),
    ],
  );

  blocTest<LeadListCubit, LeadListState>(
    'onSearchChanged debounces rapid input and queries offline cache cleanly',
    build: () {
      when(() => repository.getLeads(page: 1, query: 'Ramesh')).thenAnswer(
        (_) async => Success<PaginatedLeads>(
          PaginatedLeads(
            items: <Lead>[sampleLead(1, name: 'Ramesh Gowda')],
            page: 1,
            pageSize: 20,
            totalCount: 1,
            hasMore: false,
            isFromCache: true,
          ),
        ),
      );
      return LeadListCubit(
        repository,
        syncService,
        searchDebounce: const Duration(milliseconds: 30),
      );
    },
    act: (cubit) async {
      cubit.onSearchChanged('Ram');
      cubit.onSearchChanged('Ramesh');
      await Future<void>.delayed(const Duration(milliseconds: 60));
    },
    verify: (_) {
      verifyNever(() => repository.getLeads(page: 1, query: 'Ram'));
      verify(() => repository.getLeads(page: 1, query: 'Ramesh')).called(1);
    },
    expect: () => <Matcher>[
      isA<LeadListState>().having((s) => s.searchQuery, 'searchQuery', 'Ram'),
      isA<LeadListState>().having((s) => s.searchQuery, 'searchQuery', 'Ramesh'),
      isA<LeadListState>()
          .having((s) => s.isInitialLoading, 'isInitialLoading', isTrue),
      isA<LeadListState>()
          .having((s) => s.leads.length, 'leads.length', 1)
          .having((s) => s.isFromOfflineCache, 'isFromOfflineCache', isTrue),
    ],
  );
}
