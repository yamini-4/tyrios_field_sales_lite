import 'package:freezed_annotation/freezed_annotation.dart';

import 'lead_status.dart';

part 'sync_operation.freezed.dart';

enum SyncOperationType {
  create,
  update;
}

@freezed
abstract class SyncOperation with _$SyncOperation {
  const factory SyncOperation({
    required String leadId,
    required SyncOperationType type,
    required String name,
    required String company,
    required String phone,
    required LeadStatus status,
    required String assignedTo,
    required int baseVersion,
    required DateTime enqueuedAt,
    @Default(0) int retryCount,
  }) = _SyncOperation;
}
