// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SyncEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SyncEvent()';
}


}

/// @nodoc
class $SyncEventCopyWith<$Res>  {
$SyncEventCopyWith(SyncEvent _, $Res Function(SyncEvent) __);
}


/// Adds pattern-matching-related methods to [SyncEvent].
extension SyncEventPatterns on SyncEvent {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SyncQueueChanged value)?  queueChanged,TResult Function( SyncCompletedEvent value)?  synced,TResult Function( SyncConflictResolvedEvent value)?  conflictResolved,TResult Function( SyncFailedEvent value)?  syncFailed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SyncQueueChanged() when queueChanged != null:
return queueChanged(_that);case SyncCompletedEvent() when synced != null:
return synced(_that);case SyncConflictResolvedEvent() when conflictResolved != null:
return conflictResolved(_that);case SyncFailedEvent() when syncFailed != null:
return syncFailed(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SyncQueueChanged value)  queueChanged,required TResult Function( SyncCompletedEvent value)  synced,required TResult Function( SyncConflictResolvedEvent value)  conflictResolved,required TResult Function( SyncFailedEvent value)  syncFailed,}){
final _that = this;
switch (_that) {
case SyncQueueChanged():
return queueChanged(_that);case SyncCompletedEvent():
return synced(_that);case SyncConflictResolvedEvent():
return conflictResolved(_that);case SyncFailedEvent():
return syncFailed(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SyncQueueChanged value)?  queueChanged,TResult? Function( SyncCompletedEvent value)?  synced,TResult? Function( SyncConflictResolvedEvent value)?  conflictResolved,TResult? Function( SyncFailedEvent value)?  syncFailed,}){
final _that = this;
switch (_that) {
case SyncQueueChanged() when queueChanged != null:
return queueChanged(_that);case SyncCompletedEvent() when synced != null:
return synced(_that);case SyncConflictResolvedEvent() when conflictResolved != null:
return conflictResolved(_that);case SyncFailedEvent() when syncFailed != null:
return syncFailed(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int pendingCount)?  queueChanged,TResult Function( int syncedCount,  int remainingCount)?  synced,TResult Function( String leadId,  String leadName,  int serverVersion)?  conflictResolved,TResult Function( Failure failure,  int remainingCount)?  syncFailed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SyncQueueChanged() when queueChanged != null:
return queueChanged(_that.pendingCount);case SyncCompletedEvent() when synced != null:
return synced(_that.syncedCount,_that.remainingCount);case SyncConflictResolvedEvent() when conflictResolved != null:
return conflictResolved(_that.leadId,_that.leadName,_that.serverVersion);case SyncFailedEvent() when syncFailed != null:
return syncFailed(_that.failure,_that.remainingCount);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int pendingCount)  queueChanged,required TResult Function( int syncedCount,  int remainingCount)  synced,required TResult Function( String leadId,  String leadName,  int serverVersion)  conflictResolved,required TResult Function( Failure failure,  int remainingCount)  syncFailed,}) {final _that = this;
switch (_that) {
case SyncQueueChanged():
return queueChanged(_that.pendingCount);case SyncCompletedEvent():
return synced(_that.syncedCount,_that.remainingCount);case SyncConflictResolvedEvent():
return conflictResolved(_that.leadId,_that.leadName,_that.serverVersion);case SyncFailedEvent():
return syncFailed(_that.failure,_that.remainingCount);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int pendingCount)?  queueChanged,TResult? Function( int syncedCount,  int remainingCount)?  synced,TResult? Function( String leadId,  String leadName,  int serverVersion)?  conflictResolved,TResult? Function( Failure failure,  int remainingCount)?  syncFailed,}) {final _that = this;
switch (_that) {
case SyncQueueChanged() when queueChanged != null:
return queueChanged(_that.pendingCount);case SyncCompletedEvent() when synced != null:
return synced(_that.syncedCount,_that.remainingCount);case SyncConflictResolvedEvent() when conflictResolved != null:
return conflictResolved(_that.leadId,_that.leadName,_that.serverVersion);case SyncFailedEvent() when syncFailed != null:
return syncFailed(_that.failure,_that.remainingCount);case _:
  return null;

}
}

}

/// @nodoc


class SyncQueueChanged implements SyncEvent {
  const SyncQueueChanged({required this.pendingCount});
  

 final  int pendingCount;

/// Create a copy of SyncEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncQueueChangedCopyWith<SyncQueueChanged> get copyWith => _$SyncQueueChangedCopyWithImpl<SyncQueueChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncQueueChanged&&(identical(other.pendingCount, pendingCount) || other.pendingCount == pendingCount));
}


@override
int get hashCode => Object.hash(runtimeType,pendingCount);

@override
String toString() {
  return 'SyncEvent.queueChanged(pendingCount: $pendingCount)';
}


}

/// @nodoc
abstract mixin class $SyncQueueChangedCopyWith<$Res> implements $SyncEventCopyWith<$Res> {
  factory $SyncQueueChangedCopyWith(SyncQueueChanged value, $Res Function(SyncQueueChanged) _then) = _$SyncQueueChangedCopyWithImpl;
@useResult
$Res call({
 int pendingCount
});




}
/// @nodoc
class _$SyncQueueChangedCopyWithImpl<$Res>
    implements $SyncQueueChangedCopyWith<$Res> {
  _$SyncQueueChangedCopyWithImpl(this._self, this._then);

  final SyncQueueChanged _self;
  final $Res Function(SyncQueueChanged) _then;

/// Create a copy of SyncEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? pendingCount = null,}) {
  return _then(SyncQueueChanged(
pendingCount: null == pendingCount ? _self.pendingCount : pendingCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class SyncCompletedEvent implements SyncEvent {
  const SyncCompletedEvent({required this.syncedCount, required this.remainingCount});
  

 final  int syncedCount;
 final  int remainingCount;

/// Create a copy of SyncEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncCompletedEventCopyWith<SyncCompletedEvent> get copyWith => _$SyncCompletedEventCopyWithImpl<SyncCompletedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncCompletedEvent&&(identical(other.syncedCount, syncedCount) || other.syncedCount == syncedCount)&&(identical(other.remainingCount, remainingCount) || other.remainingCount == remainingCount));
}


@override
int get hashCode => Object.hash(runtimeType,syncedCount,remainingCount);

@override
String toString() {
  return 'SyncEvent.synced(syncedCount: $syncedCount, remainingCount: $remainingCount)';
}


}

/// @nodoc
abstract mixin class $SyncCompletedEventCopyWith<$Res> implements $SyncEventCopyWith<$Res> {
  factory $SyncCompletedEventCopyWith(SyncCompletedEvent value, $Res Function(SyncCompletedEvent) _then) = _$SyncCompletedEventCopyWithImpl;
@useResult
$Res call({
 int syncedCount, int remainingCount
});




}
/// @nodoc
class _$SyncCompletedEventCopyWithImpl<$Res>
    implements $SyncCompletedEventCopyWith<$Res> {
  _$SyncCompletedEventCopyWithImpl(this._self, this._then);

  final SyncCompletedEvent _self;
  final $Res Function(SyncCompletedEvent) _then;

/// Create a copy of SyncEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? syncedCount = null,Object? remainingCount = null,}) {
  return _then(SyncCompletedEvent(
syncedCount: null == syncedCount ? _self.syncedCount : syncedCount // ignore: cast_nullable_to_non_nullable
as int,remainingCount: null == remainingCount ? _self.remainingCount : remainingCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class SyncConflictResolvedEvent implements SyncEvent {
  const SyncConflictResolvedEvent({required this.leadId, required this.leadName, required this.serverVersion});
  

 final  String leadId;
 final  String leadName;
 final  int serverVersion;

/// Create a copy of SyncEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncConflictResolvedEventCopyWith<SyncConflictResolvedEvent> get copyWith => _$SyncConflictResolvedEventCopyWithImpl<SyncConflictResolvedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncConflictResolvedEvent&&(identical(other.leadId, leadId) || other.leadId == leadId)&&(identical(other.leadName, leadName) || other.leadName == leadName)&&(identical(other.serverVersion, serverVersion) || other.serverVersion == serverVersion));
}


@override
int get hashCode => Object.hash(runtimeType,leadId,leadName,serverVersion);

@override
String toString() {
  return 'SyncEvent.conflictResolved(leadId: $leadId, leadName: $leadName, serverVersion: $serverVersion)';
}


}

/// @nodoc
abstract mixin class $SyncConflictResolvedEventCopyWith<$Res> implements $SyncEventCopyWith<$Res> {
  factory $SyncConflictResolvedEventCopyWith(SyncConflictResolvedEvent value, $Res Function(SyncConflictResolvedEvent) _then) = _$SyncConflictResolvedEventCopyWithImpl;
@useResult
$Res call({
 String leadId, String leadName, int serverVersion
});




}
/// @nodoc
class _$SyncConflictResolvedEventCopyWithImpl<$Res>
    implements $SyncConflictResolvedEventCopyWith<$Res> {
  _$SyncConflictResolvedEventCopyWithImpl(this._self, this._then);

  final SyncConflictResolvedEvent _self;
  final $Res Function(SyncConflictResolvedEvent) _then;

/// Create a copy of SyncEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? leadId = null,Object? leadName = null,Object? serverVersion = null,}) {
  return _then(SyncConflictResolvedEvent(
leadId: null == leadId ? _self.leadId : leadId // ignore: cast_nullable_to_non_nullable
as String,leadName: null == leadName ? _self.leadName : leadName // ignore: cast_nullable_to_non_nullable
as String,serverVersion: null == serverVersion ? _self.serverVersion : serverVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class SyncFailedEvent implements SyncEvent {
  const SyncFailedEvent({required this.failure, required this.remainingCount});
  

 final  Failure failure;
 final  int remainingCount;

/// Create a copy of SyncEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncFailedEventCopyWith<SyncFailedEvent> get copyWith => _$SyncFailedEventCopyWithImpl<SyncFailedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncFailedEvent&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.remainingCount, remainingCount) || other.remainingCount == remainingCount));
}


@override
int get hashCode => Object.hash(runtimeType,failure,remainingCount);

@override
String toString() {
  return 'SyncEvent.syncFailed(failure: $failure, remainingCount: $remainingCount)';
}


}

/// @nodoc
abstract mixin class $SyncFailedEventCopyWith<$Res> implements $SyncEventCopyWith<$Res> {
  factory $SyncFailedEventCopyWith(SyncFailedEvent value, $Res Function(SyncFailedEvent) _then) = _$SyncFailedEventCopyWithImpl;
@useResult
$Res call({
 Failure failure, int remainingCount
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$SyncFailedEventCopyWithImpl<$Res>
    implements $SyncFailedEventCopyWith<$Res> {
  _$SyncFailedEventCopyWithImpl(this._self, this._then);

  final SyncFailedEvent _self;
  final $Res Function(SyncFailedEvent) _then;

/// Create a copy of SyncEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,Object? remainingCount = null,}) {
  return _then(SyncFailedEvent(
failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,remainingCount: null == remainingCount ? _self.remainingCount : remainingCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of SyncEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res> get failure {
  
  return $FailureCopyWith<$Res>(_self.failure, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
