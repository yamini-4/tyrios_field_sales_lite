import '../entities/sync_event.dart';

abstract interface class SyncQueueService {
  Stream<SyncEvent> get events;
  bool get isSyncing;
  Future<int> getPendingCount();
  Future<void> onOperationEnqueued();
  Future<void> syncPendingOperations();
  Future<void> dispose();
}
