import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/lead.dart';
import '../../domain/entities/sync_event.dart';
import '../../domain/repositories/leads_repository.dart';
import '../../domain/services/sync_queue_service.dart';
import 'lead_list_state.dart';

@injectable
class LeadListCubit extends Cubit<LeadListState> {
  LeadListCubit(
    this._repository,
    this._syncQueueService, {
    @ignoreParam Duration searchDebounce = const Duration(milliseconds: 300),
  })  : _searchDebounce = searchDebounce,
        super(const LeadListState()) {
    _syncSub = _syncQueueService.events.listen((event) {
      if (isClosed) return;
      if (event is SyncCompletedEvent || event is SyncConflictResolvedEvent) {
        unawaited(refresh(silent: true));
      }
    });
  }

  final LeadsRepository _repository;
  final SyncQueueService _syncQueueService;
  final Duration _searchDebounce;

  Timer? _debounceTimer;
  StreamSubscription<SyncEvent>? _syncSub;
  int _activeRequestToken = 0;

  Future<void> loadInitial() async {
    final requestToken = ++_activeRequestToken;
    emit(
      state.copyWith(
        isInitialLoading: true,
        initialFailure: null,
        actionFailure: null,
      ),
    );

    final result = await _repository.getLeads(
      page: 1,
      query: state.searchQuery,
    );
    if (isClosed || requestToken != _activeRequestToken) return;

    result.fold(
      onFailure: (failure) {
        if (state.leads.isEmpty) {
          emit(
            state.copyWith(
              isInitialLoading: false,
              initialFailure: failure,
            ),
          );
        } else {
          emit(
            state.copyWith(
              isInitialLoading: false,
              actionFailure: failure,
            ),
          );
        }
      },
      onSuccess: (page) {
        emit(
          state.copyWith(
            leads: page.items,
            currentPage: page.page,
            totalCount: page.totalCount,
            hasMore: page.hasMore,
            isFromOfflineCache: page.isFromCache,
            isInitialLoading: false,
            initialFailure: null,
            actionFailure: null,
          ),
        );
      },
    );
  }

  Future<void> refresh({bool silent = false}) async {
    final requestToken = ++_activeRequestToken;
    if (!silent) {
      emit(
        state.copyWith(
          isRefreshing: true,
          actionFailure: null,
        ),
      );
    }

    final result = await _repository.getLeads(
      page: 1,
      query: state.searchQuery,
    );
    if (isClosed || requestToken != _activeRequestToken) return;

    result.fold(
      onFailure: (failure) {
        emit(
          state.copyWith(
            isRefreshing: false,
            initialFailure: state.leads.isEmpty ? failure : null,
            actionFailure: state.leads.isNotEmpty ? failure : null,
          ),
        );
      },
      onSuccess: (page) {
        emit(
          state.copyWith(
            leads: page.items,
            currentPage: page.page,
            totalCount: page.totalCount,
            hasMore: page.hasMore,
            isFromOfflineCache: page.isFromCache,
            isRefreshing: false,
            initialFailure: null,
            actionFailure: null,
          ),
        );
      },
    );
  }

  Future<void> loadNextPage() async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.isInitialLoading ||
        state.isRefreshing) {
      return;
    }

    final nextPage = state.currentPage + 1;
    final queryAtCall = state.searchQuery;
    emit(state.copyWith(isLoadingMore: true, actionFailure: null));

    final result = await _repository.getLeads(
      page: nextPage,
      query: queryAtCall,
    );
    if (isClosed || state.searchQuery != queryAtCall) return;

    result.fold(
      onFailure: (failure) {
        emit(
          state.copyWith(
            isLoadingMore: false,
            actionFailure: failure,
          ),
        );
      },
      onSuccess: (page) {
        final existingIds = state.leads.map((e) => e.id).toSet();
        final appended = <Lead>[
          ...state.leads,
          ...page.items.where((item) => !existingIds.contains(item.id)),
        ];
        emit(
          state.copyWith(
            leads: appended,
            currentPage: page.page,
            totalCount: page.totalCount,
            hasMore: page.hasMore,
            isFromOfflineCache: page.isFromCache,
            isLoadingMore: false,
            actionFailure: null,
          ),
        );
      },
    );
  }

  void onSearchChanged(String query) {
    _debounceTimer?.cancel();
    emit(state.copyWith(searchQuery: query, actionFailure: null));
    _debounceTimer = Timer(_searchDebounce, () {
      if (!isClosed) {
        unawaited(loadInitial());
      }
    });
  }

  void clearActionFailure() {
    emit(state.copyWith(actionFailure: null));
  }

  @override
  Future<void> close() async {
    _debounceTimer?.cancel();
    await _syncSub?.cancel();
    return super.close();
  }
}
