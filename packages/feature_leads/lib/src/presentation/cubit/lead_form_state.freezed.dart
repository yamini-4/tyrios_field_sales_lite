// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lead_form_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LeadFormState {

 Lead? get initialLead; UserRole get userRole; String get currentUserEmail; String get name; String get company; String get phone; LeadStatus get status; String get assignedTo; bool get isSubmitting; bool get isSaved; String? get nameError; String? get companyError; String? get phoneError; String? get statusError; String? get submitErrorMessage; Lead? get savedLead;
/// Create a copy of LeadFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LeadFormStateCopyWith<LeadFormState> get copyWith => _$LeadFormStateCopyWithImpl<LeadFormState>(this as LeadFormState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LeadFormState&&(identical(other.initialLead, initialLead) || other.initialLead == initialLead)&&(identical(other.userRole, userRole) || other.userRole == userRole)&&(identical(other.currentUserEmail, currentUserEmail) || other.currentUserEmail == currentUserEmail)&&(identical(other.name, name) || other.name == name)&&(identical(other.company, company) || other.company == company)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.status, status) || other.status == status)&&(identical(other.assignedTo, assignedTo) || other.assignedTo == assignedTo)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.isSaved, isSaved) || other.isSaved == isSaved)&&(identical(other.nameError, nameError) || other.nameError == nameError)&&(identical(other.companyError, companyError) || other.companyError == companyError)&&(identical(other.phoneError, phoneError) || other.phoneError == phoneError)&&(identical(other.statusError, statusError) || other.statusError == statusError)&&(identical(other.submitErrorMessage, submitErrorMessage) || other.submitErrorMessage == submitErrorMessage)&&(identical(other.savedLead, savedLead) || other.savedLead == savedLead));
}


@override
int get hashCode => Object.hash(runtimeType,initialLead,userRole,currentUserEmail,name,company,phone,status,assignedTo,isSubmitting,isSaved,nameError,companyError,phoneError,statusError,submitErrorMessage,savedLead);

@override
String toString() {
  return 'LeadFormState(initialLead: $initialLead, userRole: $userRole, currentUserEmail: $currentUserEmail, name: $name, company: $company, phone: $phone, status: $status, assignedTo: $assignedTo, isSubmitting: $isSubmitting, isSaved: $isSaved, nameError: $nameError, companyError: $companyError, phoneError: $phoneError, statusError: $statusError, submitErrorMessage: $submitErrorMessage, savedLead: $savedLead)';
}


}

/// @nodoc
abstract mixin class $LeadFormStateCopyWith<$Res>  {
  factory $LeadFormStateCopyWith(LeadFormState value, $Res Function(LeadFormState) _then) = _$LeadFormStateCopyWithImpl;
@useResult
$Res call({
 Lead? initialLead, UserRole userRole, String currentUserEmail, String name, String company, String phone, LeadStatus status, String assignedTo, bool isSubmitting, bool isSaved, String? nameError, String? companyError, String? phoneError, String? statusError, String? submitErrorMessage, Lead? savedLead
});


$LeadCopyWith<$Res>? get initialLead;$LeadCopyWith<$Res>? get savedLead;

}
/// @nodoc
class _$LeadFormStateCopyWithImpl<$Res>
    implements $LeadFormStateCopyWith<$Res> {
  _$LeadFormStateCopyWithImpl(this._self, this._then);

  final LeadFormState _self;
  final $Res Function(LeadFormState) _then;

/// Create a copy of LeadFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? initialLead = freezed,Object? userRole = null,Object? currentUserEmail = null,Object? name = null,Object? company = null,Object? phone = null,Object? status = null,Object? assignedTo = null,Object? isSubmitting = null,Object? isSaved = null,Object? nameError = freezed,Object? companyError = freezed,Object? phoneError = freezed,Object? statusError = freezed,Object? submitErrorMessage = freezed,Object? savedLead = freezed,}) {
  return _then(_self.copyWith(
initialLead: freezed == initialLead ? _self.initialLead : initialLead // ignore: cast_nullable_to_non_nullable
as Lead?,userRole: null == userRole ? _self.userRole : userRole // ignore: cast_nullable_to_non_nullable
as UserRole,currentUserEmail: null == currentUserEmail ? _self.currentUserEmail : currentUserEmail // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,company: null == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LeadStatus,assignedTo: null == assignedTo ? _self.assignedTo : assignedTo // ignore: cast_nullable_to_non_nullable
as String,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,nameError: freezed == nameError ? _self.nameError : nameError // ignore: cast_nullable_to_non_nullable
as String?,companyError: freezed == companyError ? _self.companyError : companyError // ignore: cast_nullable_to_non_nullable
as String?,phoneError: freezed == phoneError ? _self.phoneError : phoneError // ignore: cast_nullable_to_non_nullable
as String?,statusError: freezed == statusError ? _self.statusError : statusError // ignore: cast_nullable_to_non_nullable
as String?,submitErrorMessage: freezed == submitErrorMessage ? _self.submitErrorMessage : submitErrorMessage // ignore: cast_nullable_to_non_nullable
as String?,savedLead: freezed == savedLead ? _self.savedLead : savedLead // ignore: cast_nullable_to_non_nullable
as Lead?,
  ));
}
/// Create a copy of LeadFormState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LeadCopyWith<$Res>? get initialLead {
    if (_self.initialLead == null) {
    return null;
  }

  return $LeadCopyWith<$Res>(_self.initialLead!, (value) {
    return _then(_self.copyWith(initialLead: value));
  });
}/// Create a copy of LeadFormState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LeadCopyWith<$Res>? get savedLead {
    if (_self.savedLead == null) {
    return null;
  }

  return $LeadCopyWith<$Res>(_self.savedLead!, (value) {
    return _then(_self.copyWith(savedLead: value));
  });
}
}


/// Adds pattern-matching-related methods to [LeadFormState].
extension LeadFormStatePatterns on LeadFormState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LeadFormState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LeadFormState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LeadFormState value)  $default,){
final _that = this;
switch (_that) {
case _LeadFormState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LeadFormState value)?  $default,){
final _that = this;
switch (_that) {
case _LeadFormState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Lead? initialLead,  UserRole userRole,  String currentUserEmail,  String name,  String company,  String phone,  LeadStatus status,  String assignedTo,  bool isSubmitting,  bool isSaved,  String? nameError,  String? companyError,  String? phoneError,  String? statusError,  String? submitErrorMessage,  Lead? savedLead)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LeadFormState() when $default != null:
return $default(_that.initialLead,_that.userRole,_that.currentUserEmail,_that.name,_that.company,_that.phone,_that.status,_that.assignedTo,_that.isSubmitting,_that.isSaved,_that.nameError,_that.companyError,_that.phoneError,_that.statusError,_that.submitErrorMessage,_that.savedLead);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Lead? initialLead,  UserRole userRole,  String currentUserEmail,  String name,  String company,  String phone,  LeadStatus status,  String assignedTo,  bool isSubmitting,  bool isSaved,  String? nameError,  String? companyError,  String? phoneError,  String? statusError,  String? submitErrorMessage,  Lead? savedLead)  $default,) {final _that = this;
switch (_that) {
case _LeadFormState():
return $default(_that.initialLead,_that.userRole,_that.currentUserEmail,_that.name,_that.company,_that.phone,_that.status,_that.assignedTo,_that.isSubmitting,_that.isSaved,_that.nameError,_that.companyError,_that.phoneError,_that.statusError,_that.submitErrorMessage,_that.savedLead);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Lead? initialLead,  UserRole userRole,  String currentUserEmail,  String name,  String company,  String phone,  LeadStatus status,  String assignedTo,  bool isSubmitting,  bool isSaved,  String? nameError,  String? companyError,  String? phoneError,  String? statusError,  String? submitErrorMessage,  Lead? savedLead)?  $default,) {final _that = this;
switch (_that) {
case _LeadFormState() when $default != null:
return $default(_that.initialLead,_that.userRole,_that.currentUserEmail,_that.name,_that.company,_that.phone,_that.status,_that.assignedTo,_that.isSubmitting,_that.isSaved,_that.nameError,_that.companyError,_that.phoneError,_that.statusError,_that.submitErrorMessage,_that.savedLead);case _:
  return null;

}
}

}

/// @nodoc


class _LeadFormState extends LeadFormState {
  const _LeadFormState({this.initialLead, required this.userRole, required this.currentUserEmail, this.name = '', this.company = '', this.phone = '', this.status = LeadStatus.newLead, this.assignedTo = '', this.isSubmitting = false, this.isSaved = false, this.nameError, this.companyError, this.phoneError, this.statusError, this.submitErrorMessage, this.savedLead}): super._();
  

@override final  Lead? initialLead;
@override final  UserRole userRole;
@override final  String currentUserEmail;
@override@JsonKey() final  String name;
@override@JsonKey() final  String company;
@override@JsonKey() final  String phone;
@override@JsonKey() final  LeadStatus status;
@override@JsonKey() final  String assignedTo;
@override@JsonKey() final  bool isSubmitting;
@override@JsonKey() final  bool isSaved;
@override final  String? nameError;
@override final  String? companyError;
@override final  String? phoneError;
@override final  String? statusError;
@override final  String? submitErrorMessage;
@override final  Lead? savedLead;

/// Create a copy of LeadFormState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LeadFormStateCopyWith<_LeadFormState> get copyWith => __$LeadFormStateCopyWithImpl<_LeadFormState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LeadFormState&&(identical(other.initialLead, initialLead) || other.initialLead == initialLead)&&(identical(other.userRole, userRole) || other.userRole == userRole)&&(identical(other.currentUserEmail, currentUserEmail) || other.currentUserEmail == currentUserEmail)&&(identical(other.name, name) || other.name == name)&&(identical(other.company, company) || other.company == company)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.status, status) || other.status == status)&&(identical(other.assignedTo, assignedTo) || other.assignedTo == assignedTo)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.isSaved, isSaved) || other.isSaved == isSaved)&&(identical(other.nameError, nameError) || other.nameError == nameError)&&(identical(other.companyError, companyError) || other.companyError == companyError)&&(identical(other.phoneError, phoneError) || other.phoneError == phoneError)&&(identical(other.statusError, statusError) || other.statusError == statusError)&&(identical(other.submitErrorMessage, submitErrorMessage) || other.submitErrorMessage == submitErrorMessage)&&(identical(other.savedLead, savedLead) || other.savedLead == savedLead));
}


@override
int get hashCode => Object.hash(runtimeType,initialLead,userRole,currentUserEmail,name,company,phone,status,assignedTo,isSubmitting,isSaved,nameError,companyError,phoneError,statusError,submitErrorMessage,savedLead);

@override
String toString() {
  return 'LeadFormState(initialLead: $initialLead, userRole: $userRole, currentUserEmail: $currentUserEmail, name: $name, company: $company, phone: $phone, status: $status, assignedTo: $assignedTo, isSubmitting: $isSubmitting, isSaved: $isSaved, nameError: $nameError, companyError: $companyError, phoneError: $phoneError, statusError: $statusError, submitErrorMessage: $submitErrorMessage, savedLead: $savedLead)';
}


}

/// @nodoc
abstract mixin class _$LeadFormStateCopyWith<$Res> implements $LeadFormStateCopyWith<$Res> {
  factory _$LeadFormStateCopyWith(_LeadFormState value, $Res Function(_LeadFormState) _then) = __$LeadFormStateCopyWithImpl;
@override @useResult
$Res call({
 Lead? initialLead, UserRole userRole, String currentUserEmail, String name, String company, String phone, LeadStatus status, String assignedTo, bool isSubmitting, bool isSaved, String? nameError, String? companyError, String? phoneError, String? statusError, String? submitErrorMessage, Lead? savedLead
});


@override $LeadCopyWith<$Res>? get initialLead;@override $LeadCopyWith<$Res>? get savedLead;

}
/// @nodoc
class __$LeadFormStateCopyWithImpl<$Res>
    implements _$LeadFormStateCopyWith<$Res> {
  __$LeadFormStateCopyWithImpl(this._self, this._then);

  final _LeadFormState _self;
  final $Res Function(_LeadFormState) _then;

/// Create a copy of LeadFormState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? initialLead = freezed,Object? userRole = null,Object? currentUserEmail = null,Object? name = null,Object? company = null,Object? phone = null,Object? status = null,Object? assignedTo = null,Object? isSubmitting = null,Object? isSaved = null,Object? nameError = freezed,Object? companyError = freezed,Object? phoneError = freezed,Object? statusError = freezed,Object? submitErrorMessage = freezed,Object? savedLead = freezed,}) {
  return _then(_LeadFormState(
initialLead: freezed == initialLead ? _self.initialLead : initialLead // ignore: cast_nullable_to_non_nullable
as Lead?,userRole: null == userRole ? _self.userRole : userRole // ignore: cast_nullable_to_non_nullable
as UserRole,currentUserEmail: null == currentUserEmail ? _self.currentUserEmail : currentUserEmail // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,company: null == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LeadStatus,assignedTo: null == assignedTo ? _self.assignedTo : assignedTo // ignore: cast_nullable_to_non_nullable
as String,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,nameError: freezed == nameError ? _self.nameError : nameError // ignore: cast_nullable_to_non_nullable
as String?,companyError: freezed == companyError ? _self.companyError : companyError // ignore: cast_nullable_to_non_nullable
as String?,phoneError: freezed == phoneError ? _self.phoneError : phoneError // ignore: cast_nullable_to_non_nullable
as String?,statusError: freezed == statusError ? _self.statusError : statusError // ignore: cast_nullable_to_non_nullable
as String?,submitErrorMessage: freezed == submitErrorMessage ? _self.submitErrorMessage : submitErrorMessage // ignore: cast_nullable_to_non_nullable
as String?,savedLead: freezed == savedLead ? _self.savedLead : savedLead // ignore: cast_nullable_to_non_nullable
as Lead?,
  ));
}

/// Create a copy of LeadFormState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LeadCopyWith<$Res>? get initialLead {
    if (_self.initialLead == null) {
    return null;
  }

  return $LeadCopyWith<$Res>(_self.initialLead!, (value) {
    return _then(_self.copyWith(initialLead: value));
  });
}/// Create a copy of LeadFormState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LeadCopyWith<$Res>? get savedLead {
    if (_self.savedLead == null) {
    return null;
  }

  return $LeadCopyWith<$Res>(_self.savedLead!, (value) {
    return _then(_self.copyWith(savedLead: value));
  });
}
}

// dart format on
