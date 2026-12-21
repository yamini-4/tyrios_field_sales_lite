import 'package:freezed_annotation/freezed_annotation.dart';

import 'lead.dart';

part 'paginated_leads.freezed.dart';

@freezed
abstract class PaginatedLeads with _$PaginatedLeads {
  const factory PaginatedLeads({
    required List<Lead> items,
    required int page,
    required int pageSize,
    required int totalCount,
    required bool hasMore,
    @Default(false) bool isFromCache,
  }) = _PaginatedLeads;
}
