import 'package:core_common/core_common.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/lead.dart';

part 'lead_list_state.freezed.dart';

@freezed
abstract class LeadListState with _$LeadListState {
  const factory LeadListState({
    @Default(<Lead>[]) List<Lead> leads,
    @Default(false) bool isInitialLoading,
    @Default(false) bool isLoadingMore,
    @Default(false) bool isRefreshing,
    @Default(1) int currentPage,
    @Default(0) int totalCount,
    @Default(false) bool hasMore,
    @Default(false) bool isFromOfflineCache,
    @Default('') String searchQuery,
    Failure? initialFailure,
    Failure? actionFailure,
  }) = _LeadListState;
}
