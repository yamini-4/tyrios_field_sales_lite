import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_state.freezed.dart';

@freezed
abstract class SyncState with _$SyncState {
  const factory SyncState({
    @Default(false) bool isOffline,
    @Default(false) bool isSimulatingOffline,
    @Default(false) bool isSyncing,
    @Default(0) int pendingCount,
    String? noticeMessage,
    @Default(false) bool isConflictNotice,
  }) = _SyncState;
}
