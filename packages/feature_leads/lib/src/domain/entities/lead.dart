import 'package:freezed_annotation/freezed_annotation.dart';

import 'lead_status.dart';

part 'lead.freezed.dart';

@freezed
abstract class Lead with _$Lead {
  const factory Lead({
    required String id,
    required String name,
    required String company,
    required String phone,
    required LeadStatus status,
    required String assignedTo,
    required int version,
    required DateTime updatedAt,
    @Default(false) bool isPendingSync,
  }) = _Lead;
}
