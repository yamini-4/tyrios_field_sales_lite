// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_operation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SyncOperation {

 String get leadId; SyncOperationType get type; String get name; String get company; String get phone; LeadStatus get status; String get assignedTo; int get baseVersion; DateTime get enqueuedAt; int get retryCount;
/// Create a copy of SyncOperation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncOperationCopyWith<SyncOperation> get copyWith => _$SyncOperationCopyWithImpl<SyncOperation>(this as SyncOperation, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncOperation&&(identical(other.leadId, leadId) || other.leadId == leadId)&&(identical(other.type, type) || other.type == type)&&(identical(other.name, name) || other.name == name)&&(identical(other.company, company) || other.company == company)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.status, status) || other.status == status)&&(identical(other.assignedTo, assignedTo) || other.assignedTo == assignedTo)&&(identical(other.baseVersion, baseVersion) || other.baseVersion == baseVersion)&&(identical(other.enqueuedAt, enqueuedAt) || other.enqueuedAt == enqueuedAt)&&(identical(other.retryCount, retryCount) || other.retryCount == retryCount));
}


@override
int get hashCode => Object.hash(runtimeType,leadId,type,name,company,phone,status,assignedTo,baseVersion,enqueuedAt,retryCount);

@override
String toString() {
  return 'SyncOperation(leadId: $leadId, type: $type, name: $name, company: $company, phone: $phone, status: $status, assignedTo: $assignedTo, baseVersion: $baseVersion, enqueuedAt: $enqueuedAt, retryCount: $retryCount)';
}


}

/// @nodoc
abstract mixin class $SyncOperationCopyWith<$Res>  {
  factory $SyncOperationCopyWith(SyncOperation value, $Res Function(SyncOperation) _then) = _$SyncOperationCopyWithImpl;
@useResult
$Res call({
 String leadId, SyncOperationType type, String name, String company, String phone, LeadStatus status, String assignedTo, int baseVersion, DateTime enqueuedAt, int retryCount
});




}
/// @nodoc
class _$SyncOperationCopyWithImpl<$Res>
    implements $SyncOperationCopyWith<$Res> {
  _$SyncOperationCopyWithImpl(this._self, this._then);

  final SyncOperation _self;
  final $Res Function(SyncOperation) _then;

/// Create a copy of SyncOperation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? leadId = null,Object? type = null,Object? name = null,Object? company = null,Object? phone = null,Object? status = null,Object? assignedTo = null,Object? baseVersion = null,Object? enqueuedAt = null,Object? retryCount = null,}) {
  return _then(_self.copyWith(
leadId: null == leadId ? _self.leadId : leadId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as SyncOperationType,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,company: null == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LeadStatus,assignedTo: null == assignedTo ? _self.assignedTo : assignedTo // ignore: cast_nullable_to_non_nullable
as String,baseVersion: null == baseVersion ? _self.baseVersion : baseVersion // ignore: cast_nullable_to_non_nullable
as int,enqueuedAt: null == enqueuedAt ? _self.enqueuedAt : enqueuedAt // ignore: cast_nullable_to_non_nullable
as DateTime,retryCount: null == retryCount ? _self.retryCount : retryCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SyncOperation].
extension SyncOperationPatterns on SyncOperation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncOperation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncOperation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncOperation value)  $default,){
final _that = this;
switch (_that) {
case _SyncOperation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncOperation value)?  $default,){
final _that = this;
switch (_that) {
case _SyncOperation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String leadId,  SyncOperationType type,  String name,  String company,  String phone,  LeadStatus status,  String assignedTo,  int baseVersion,  DateTime enqueuedAt,  int retryCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncOperation() when $default != null:
return $default(_that.leadId,_that.type,_that.name,_that.company,_that.phone,_that.status,_that.assignedTo,_that.baseVersion,_that.enqueuedAt,_that.retryCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String leadId,  SyncOperationType type,  String name,  String company,  String phone,  LeadStatus status,  String assignedTo,  int baseVersion,  DateTime enqueuedAt,  int retryCount)  $default,) {final _that = this;
switch (_that) {
case _SyncOperation():
return $default(_that.leadId,_that.type,_that.name,_that.company,_that.phone,_that.status,_that.assignedTo,_that.baseVersion,_that.enqueuedAt,_that.retryCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String leadId,  SyncOperationType type,  String name,  String company,  String phone,  LeadStatus status,  String assignedTo,  int baseVersion,  DateTime enqueuedAt,  int retryCount)?  $default,) {final _that = this;
switch (_that) {
case _SyncOperation() when $default != null:
return $default(_that.leadId,_that.type,_that.name,_that.company,_that.phone,_that.status,_that.assignedTo,_that.baseVersion,_that.enqueuedAt,_that.retryCount);case _:
  return null;

}
}

}

/// @nodoc


class _SyncOperation implements SyncOperation {
  const _SyncOperation({required this.leadId, required this.type, required this.name, required this.company, required this.phone, required this.status, required this.assignedTo, required this.baseVersion, required this.enqueuedAt, this.retryCount = 0});
  

@override final  String leadId;
@override final  SyncOperationType type;
@override final  String name;
@override final  String company;
@override final  String phone;
@override final  LeadStatus status;
@override final  String assignedTo;
@override final  int baseVersion;
@override final  DateTime enqueuedAt;
@override@JsonKey() final  int retryCount;

/// Create a copy of SyncOperation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncOperationCopyWith<_SyncOperation> get copyWith => __$SyncOperationCopyWithImpl<_SyncOperation>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncOperation&&(identical(other.leadId, leadId) || other.leadId == leadId)&&(identical(other.type, type) || other.type == type)&&(identical(other.name, name) || other.name == name)&&(identical(other.company, company) || other.company == company)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.status, status) || other.status == status)&&(identical(other.assignedTo, assignedTo) || other.assignedTo == assignedTo)&&(identical(other.baseVersion, baseVersion) || other.baseVersion == baseVersion)&&(identical(other.enqueuedAt, enqueuedAt) || other.enqueuedAt == enqueuedAt)&&(identical(other.retryCount, retryCount) || other.retryCount == retryCount));
}


@override
int get hashCode => Object.hash(runtimeType,leadId,type,name,company,phone,status,assignedTo,baseVersion,enqueuedAt,retryCount);

@override
String toString() {
  return 'SyncOperation(leadId: $leadId, type: $type, name: $name, company: $company, phone: $phone, status: $status, assignedTo: $assignedTo, baseVersion: $baseVersion, enqueuedAt: $enqueuedAt, retryCount: $retryCount)';
}


}

/// @nodoc
abstract mixin class _$SyncOperationCopyWith<$Res> implements $SyncOperationCopyWith<$Res> {
  factory _$SyncOperationCopyWith(_SyncOperation value, $Res Function(_SyncOperation) _then) = __$SyncOperationCopyWithImpl;
@override @useResult
$Res call({
 String leadId, SyncOperationType type, String name, String company, String phone, LeadStatus status, String assignedTo, int baseVersion, DateTime enqueuedAt, int retryCount
});




}
/// @nodoc
class __$SyncOperationCopyWithImpl<$Res>
    implements _$SyncOperationCopyWith<$Res> {
  __$SyncOperationCopyWithImpl(this._self, this._then);

  final _SyncOperation _self;
  final $Res Function(_SyncOperation) _then;

/// Create a copy of SyncOperation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? leadId = null,Object? type = null,Object? name = null,Object? company = null,Object? phone = null,Object? status = null,Object? assignedTo = null,Object? baseVersion = null,Object? enqueuedAt = null,Object? retryCount = null,}) {
  return _then(_SyncOperation(
leadId: null == leadId ? _self.leadId : leadId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as SyncOperationType,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,company: null == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LeadStatus,assignedTo: null == assignedTo ? _self.assignedTo : assignedTo // ignore: cast_nullable_to_non_nullable
as String,baseVersion: null == baseVersion ? _self.baseVersion : baseVersion // ignore: cast_nullable_to_non_nullable
as int,enqueuedAt: null == enqueuedAt ? _self.enqueuedAt : enqueuedAt // ignore: cast_nullable_to_non_nullable
as DateTime,retryCount: null == retryCount ? _self.retryCount : retryCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
