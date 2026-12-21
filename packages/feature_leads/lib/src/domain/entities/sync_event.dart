import 'package:core_common/core_common.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_event.freezed.dart';

@freezed
sealed class SyncEvent with _$SyncEvent {
  const factory SyncEvent.queueChanged({
    required int pendingCount,
  }) = SyncQueueChanged;

  const factory SyncEvent.synced({
    required int syncedCount,
    required int remainingCount,
  }) = SyncCompletedEvent;

  const factory SyncEvent.conflictResolved({
    required String leadId,
    required String leadName,
    required int serverVersion,
  }) = SyncConflictResolvedEvent;

  const factory SyncEvent.syncFailed({
    required Failure failure,
    required int remainingCount,
  }) = SyncFailedEvent;
}
