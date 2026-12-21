// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SyncState {

 bool get isOffline; bool get isSimulatingOffline; bool get isSyncing; int get pendingCount; String? get noticeMessage; bool get isConflictNotice;
/// Create a copy of SyncState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncStateCopyWith<SyncState> get copyWith => _$SyncStateCopyWithImpl<SyncState>(this as SyncState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncState&&(identical(other.isOffline, isOffline) || other.isOffline == isOffline)&&(identical(other.isSimulatingOffline, isSimulatingOffline) || other.isSimulatingOffline == isSimulatingOffline)&&(identical(other.isSyncing, isSyncing) || other.isSyncing == isSyncing)&&(identical(other.pendingCount, pendingCount) || other.pendingCount == pendingCount)&&(identical(other.noticeMessage, noticeMessage) || other.noticeMessage == noticeMessage)&&(identical(other.isConflictNotice, isConflictNotice) || other.isConflictNotice == isConflictNotice));
}


@override
int get hashCode => Object.hash(runtimeType,isOffline,isSimulatingOffline,isSyncing,pendingCount,noticeMessage,isConflictNotice);

@override
String toString() {
  return 'SyncState(isOffline: $isOffline, isSimulatingOffline: $isSimulatingOffline, isSyncing: $isSyncing, pendingCount: $pendingCount, noticeMessage: $noticeMessage, isConflictNotice: $isConflictNotice)';
}


}

/// @nodoc
abstract mixin class $SyncStateCopyWith<$Res>  {
  factory $SyncStateCopyWith(SyncState value, $Res Function(SyncState) _then) = _$SyncStateCopyWithImpl;
@useResult
$Res call({
 bool isOffline, bool isSimulatingOffline, bool isSyncing, int pendingCount, String? noticeMessage, bool isConflictNotice
});




}
/// @nodoc
class _$SyncStateCopyWithImpl<$Res>
    implements $SyncStateCopyWith<$Res> {
  _$SyncStateCopyWithImpl(this._self, this._then);

  final SyncState _self;
  final $Res Function(SyncState) _then;

/// Create a copy of SyncState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isOffline = null,Object? isSimulatingOffline = null,Object? isSyncing = null,Object? pendingCount = null,Object? noticeMessage = freezed,Object? isConflictNotice = null,}) {
  return _then(_self.copyWith(
isOffline: null == isOffline ? _self.isOffline : isOffline // ignore: cast_nullable_to_non_nullable
as bool,isSimulatingOffline: null == isSimulatingOffline ? _self.isSimulatingOffline : isSimulatingOffline // ignore: cast_nullable_to_non_nullable
as bool,isSyncing: null == isSyncing ? _self.isSyncing : isSyncing // ignore: cast_nullable_to_non_nullable
as bool,pendingCount: null == pendingCount ? _self.pendingCount : pendingCount // ignore: cast_nullable_to_non_nullable
as int,noticeMessage: freezed == noticeMessage ? _self.noticeMessage : noticeMessage // ignore: cast_nullable_to_non_nullable
as String?,isConflictNotice: null == isConflictNotice ? _self.isConflictNotice : isConflictNotice // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SyncState].
extension SyncStatePatterns on SyncState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncState value)  $default,){
final _that = this;
switch (_that) {
case _SyncState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncState value)?  $default,){
final _that = this;
switch (_that) {
case _SyncState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isOffline,  bool isSimulatingOffline,  bool isSyncing,  int pendingCount,  String? noticeMessage,  bool isConflictNotice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncState() when $default != null:
return $default(_that.isOffline,_that.isSimulatingOffline,_that.isSyncing,_that.pendingCount,_that.noticeMessage,_that.isConflictNotice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isOffline,  bool isSimulatingOffline,  bool isSyncing,  int pendingCount,  String? noticeMessage,  bool isConflictNotice)  $default,) {final _that = this;
switch (_that) {
case _SyncState():
return $default(_that.isOffline,_that.isSimulatingOffline,_that.isSyncing,_that.pendingCount,_that.noticeMessage,_that.isConflictNotice);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isOffline,  bool isSimulatingOffline,  bool isSyncing,  int pendingCount,  String? noticeMessage,  bool isConflictNotice)?  $default,) {final _that = this;
switch (_that) {
case _SyncState() when $default != null:
return $default(_that.isOffline,_that.isSimulatingOffline,_that.isSyncing,_that.pendingCount,_that.noticeMessage,_that.isConflictNotice);case _:
  return null;

}
}

}

/// @nodoc


class _SyncState implements SyncState {
  const _SyncState({this.isOffline = false, this.isSimulatingOffline = false, this.isSyncing = false, this.pendingCount = 0, this.noticeMessage, this.isConflictNotice = false});
  

@override@JsonKey() final  bool isOffline;
@override@JsonKey() final  bool isSimulatingOffline;
@override@JsonKey() final  bool isSyncing;
@override@JsonKey() final  int pendingCount;
@override final  String? noticeMessage;
@override@JsonKey() final  bool isConflictNotice;

/// Create a copy of SyncState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncStateCopyWith<_SyncState> get copyWith => __$SyncStateCopyWithImpl<_SyncState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncState&&(identical(other.isOffline, isOffline) || other.isOffline == isOffline)&&(identical(other.isSimulatingOffline, isSimulatingOffline) || other.isSimulatingOffline == isSimulatingOffline)&&(identical(other.isSyncing, isSyncing) || other.isSyncing == isSyncing)&&(identical(other.pendingCount, pendingCount) || other.pendingCount == pendingCount)&&(identical(other.noticeMessage, noticeMessage) || other.noticeMessage == noticeMessage)&&(identical(other.isConflictNotice, isConflictNotice) || other.isConflictNotice == isConflictNotice));
}


@override
int get hashCode => Object.hash(runtimeType,isOffline,isSimulatingOffline,isSyncing,pendingCount,noticeMessage,isConflictNotice);

@override
String toString() {
  return 'SyncState(isOffline: $isOffline, isSimulatingOffline: $isSimulatingOffline, isSyncing: $isSyncing, pendingCount: $pendingCount, noticeMessage: $noticeMessage, isConflictNotice: $isConflictNotice)';
}


}

/// @nodoc
abstract mixin class _$SyncStateCopyWith<$Res> implements $SyncStateCopyWith<$Res> {
  factory _$SyncStateCopyWith(_SyncState value, $Res Function(_SyncState) _then) = __$SyncStateCopyWithImpl;
@override @useResult
$Res call({
 bool isOffline, bool isSimulatingOffline, bool isSyncing, int pendingCount, String? noticeMessage, bool isConflictNotice
});




}
/// @nodoc
class __$SyncStateCopyWithImpl<$Res>
    implements _$SyncStateCopyWith<$Res> {
  __$SyncStateCopyWithImpl(this._self, this._then);

  final _SyncState _self;
  final $Res Function(_SyncState) _then;

/// Create a copy of SyncState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isOffline = null,Object? isSimulatingOffline = null,Object? isSyncing = null,Object? pendingCount = null,Object? noticeMessage = freezed,Object? isConflictNotice = null,}) {
  return _then(_SyncState(
isOffline: null == isOffline ? _self.isOffline : isOffline // ignore: cast_nullable_to_non_nullable
as bool,isSimulatingOffline: null == isSimulatingOffline ? _self.isSimulatingOffline : isSimulatingOffline // ignore: cast_nullable_to_non_nullable
as bool,isSyncing: null == isSyncing ? _self.isSyncing : isSyncing // ignore: cast_nullable_to_non_nullable
as bool,pendingCount: null == pendingCount ? _self.pendingCount : pendingCount // ignore: cast_nullable_to_non_nullable
as int,noticeMessage: freezed == noticeMessage ? _self.noticeMessage : noticeMessage // ignore: cast_nullable_to_non_nullable
as String?,isConflictNotice: null == isConflictNotice ? _self.isConflictNotice : isConflictNotice // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
