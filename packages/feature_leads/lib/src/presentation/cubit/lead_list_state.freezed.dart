// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lead_list_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LeadListState {

 List<Lead> get leads; bool get isInitialLoading; bool get isLoadingMore; bool get isRefreshing; int get currentPage; int get totalCount; bool get hasMore; bool get isFromOfflineCache; String get searchQuery; Failure? get initialFailure; Failure? get actionFailure;
/// Create a copy of LeadListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LeadListStateCopyWith<LeadListState> get copyWith => _$LeadListStateCopyWithImpl<LeadListState>(this as LeadListState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LeadListState&&const DeepCollectionEquality().equals(other.leads, leads)&&(identical(other.isInitialLoading, isInitialLoading) || other.isInitialLoading == isInitialLoading)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.isFromOfflineCache, isFromOfflineCache) || other.isFromOfflineCache == isFromOfflineCache)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.initialFailure, initialFailure) || other.initialFailure == initialFailure)&&(identical(other.actionFailure, actionFailure) || other.actionFailure == actionFailure));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(leads),isInitialLoading,isLoadingMore,isRefreshing,currentPage,totalCount,hasMore,isFromOfflineCache,searchQuery,initialFailure,actionFailure);

@override
String toString() {
  return 'LeadListState(leads: $leads, isInitialLoading: $isInitialLoading, isLoadingMore: $isLoadingMore, isRefreshing: $isRefreshing, currentPage: $currentPage, totalCount: $totalCount, hasMore: $hasMore, isFromOfflineCache: $isFromOfflineCache, searchQuery: $searchQuery, initialFailure: $initialFailure, actionFailure: $actionFailure)';
}


}

/// @nodoc
abstract mixin class $LeadListStateCopyWith<$Res>  {
  factory $LeadListStateCopyWith(LeadListState value, $Res Function(LeadListState) _then) = _$LeadListStateCopyWithImpl;
@useResult
$Res call({
 List<Lead> leads, bool isInitialLoading, bool isLoadingMore, bool isRefreshing, int currentPage, int totalCount, bool hasMore, bool isFromOfflineCache, String searchQuery, Failure? initialFailure, Failure? actionFailure
});


$FailureCopyWith<$Res>? get initialFailure;$FailureCopyWith<$Res>? get actionFailure;

}
/// @nodoc
class _$LeadListStateCopyWithImpl<$Res>
    implements $LeadListStateCopyWith<$Res> {
  _$LeadListStateCopyWithImpl(this._self, this._then);

  final LeadListState _self;
  final $Res Function(LeadListState) _then;

/// Create a copy of LeadListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? leads = null,Object? isInitialLoading = null,Object? isLoadingMore = null,Object? isRefreshing = null,Object? currentPage = null,Object? totalCount = null,Object? hasMore = null,Object? isFromOfflineCache = null,Object? searchQuery = null,Object? initialFailure = freezed,Object? actionFailure = freezed,}) {
  return _then(_self.copyWith(
leads: null == leads ? _self.leads : leads // ignore: cast_nullable_to_non_nullable
as List<Lead>,isInitialLoading: null == isInitialLoading ? _self.isInitialLoading : isInitialLoading // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,currentPage: null == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,isFromOfflineCache: null == isFromOfflineCache ? _self.isFromOfflineCache : isFromOfflineCache // ignore: cast_nullable_to_non_nullable
as bool,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,initialFailure: freezed == initialFailure ? _self.initialFailure : initialFailure // ignore: cast_nullable_to_non_nullable
as Failure?,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of LeadListState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get initialFailure {
    if (_self.initialFailure == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.initialFailure!, (value) {
    return _then(_self.copyWith(initialFailure: value));
  });
}/// Create a copy of LeadListState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get actionFailure {
    if (_self.actionFailure == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.actionFailure!, (value) {
    return _then(_self.copyWith(actionFailure: value));
  });
}
}


/// Adds pattern-matching-related methods to [LeadListState].
extension LeadListStatePatterns on LeadListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LeadListState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LeadListState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LeadListState value)  $default,){
final _that = this;
switch (_that) {
case _LeadListState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LeadListState value)?  $default,){
final _that = this;
switch (_that) {
case _LeadListState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Lead> leads,  bool isInitialLoading,  bool isLoadingMore,  bool isRefreshing,  int currentPage,  int totalCount,  bool hasMore,  bool isFromOfflineCache,  String searchQuery,  Failure? initialFailure,  Failure? actionFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LeadListState() when $default != null:
return $default(_that.leads,_that.isInitialLoading,_that.isLoadingMore,_that.isRefreshing,_that.currentPage,_that.totalCount,_that.hasMore,_that.isFromOfflineCache,_that.searchQuery,_that.initialFailure,_that.actionFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Lead> leads,  bool isInitialLoading,  bool isLoadingMore,  bool isRefreshing,  int currentPage,  int totalCount,  bool hasMore,  bool isFromOfflineCache,  String searchQuery,  Failure? initialFailure,  Failure? actionFailure)  $default,) {final _that = this;
switch (_that) {
case _LeadListState():
return $default(_that.leads,_that.isInitialLoading,_that.isLoadingMore,_that.isRefreshing,_that.currentPage,_that.totalCount,_that.hasMore,_that.isFromOfflineCache,_that.searchQuery,_that.initialFailure,_that.actionFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Lead> leads,  bool isInitialLoading,  bool isLoadingMore,  bool isRefreshing,  int currentPage,  int totalCount,  bool hasMore,  bool isFromOfflineCache,  String searchQuery,  Failure? initialFailure,  Failure? actionFailure)?  $default,) {final _that = this;
switch (_that) {
case _LeadListState() when $default != null:
return $default(_that.leads,_that.isInitialLoading,_that.isLoadingMore,_that.isRefreshing,_that.currentPage,_that.totalCount,_that.hasMore,_that.isFromOfflineCache,_that.searchQuery,_that.initialFailure,_that.actionFailure);case _:
  return null;

}
}

}

/// @nodoc


class _LeadListState implements LeadListState {
  const _LeadListState({final  List<Lead> leads = const <Lead>[], this.isInitialLoading = false, this.isLoadingMore = false, this.isRefreshing = false, this.currentPage = 1, this.totalCount = 0, this.hasMore = false, this.isFromOfflineCache = false, this.searchQuery = '', this.initialFailure, this.actionFailure}): _leads = leads;
  

 final  List<Lead> _leads;
@override@JsonKey() List<Lead> get leads {
  if (_leads is EqualUnmodifiableListView) return _leads;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_leads);
}

@override@JsonKey() final  bool isInitialLoading;
@override@JsonKey() final  bool isLoadingMore;
@override@JsonKey() final  bool isRefreshing;
@override@JsonKey() final  int currentPage;
@override@JsonKey() final  int totalCount;
@override@JsonKey() final  bool hasMore;
@override@JsonKey() final  bool isFromOfflineCache;
@override@JsonKey() final  String searchQuery;
@override final  Failure? initialFailure;
@override final  Failure? actionFailure;

/// Create a copy of LeadListState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LeadListStateCopyWith<_LeadListState> get copyWith => __$LeadListStateCopyWithImpl<_LeadListState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LeadListState&&const DeepCollectionEquality().equals(other._leads, _leads)&&(identical(other.isInitialLoading, isInitialLoading) || other.isInitialLoading == isInitialLoading)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.isFromOfflineCache, isFromOfflineCache) || other.isFromOfflineCache == isFromOfflineCache)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.initialFailure, initialFailure) || other.initialFailure == initialFailure)&&(identical(other.actionFailure, actionFailure) || other.actionFailure == actionFailure));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_leads),isInitialLoading,isLoadingMore,isRefreshing,currentPage,totalCount,hasMore,isFromOfflineCache,searchQuery,initialFailure,actionFailure);

@override
String toString() {
  return 'LeadListState(leads: $leads, isInitialLoading: $isInitialLoading, isLoadingMore: $isLoadingMore, isRefreshing: $isRefreshing, currentPage: $currentPage, totalCount: $totalCount, hasMore: $hasMore, isFromOfflineCache: $isFromOfflineCache, searchQuery: $searchQuery, initialFailure: $initialFailure, actionFailure: $actionFailure)';
}


}

/// @nodoc
abstract mixin class _$LeadListStateCopyWith<$Res> implements $LeadListStateCopyWith<$Res> {
  factory _$LeadListStateCopyWith(_LeadListState value, $Res Function(_LeadListState) _then) = __$LeadListStateCopyWithImpl;
@override @useResult
$Res call({
 List<Lead> leads, bool isInitialLoading, bool isLoadingMore, bool isRefreshing, int currentPage, int totalCount, bool hasMore, bool isFromOfflineCache, String searchQuery, Failure? initialFailure, Failure? actionFailure
});


@override $FailureCopyWith<$Res>? get initialFailure;@override $FailureCopyWith<$Res>? get actionFailure;

}
/// @nodoc
class __$LeadListStateCopyWithImpl<$Res>
    implements _$LeadListStateCopyWith<$Res> {
  __$LeadListStateCopyWithImpl(this._self, this._then);

  final _LeadListState _self;
  final $Res Function(_LeadListState) _then;

/// Create a copy of LeadListState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? leads = null,Object? isInitialLoading = null,Object? isLoadingMore = null,Object? isRefreshing = null,Object? currentPage = null,Object? totalCount = null,Object? hasMore = null,Object? isFromOfflineCache = null,Object? searchQuery = null,Object? initialFailure = freezed,Object? actionFailure = freezed,}) {
  return _then(_LeadListState(
leads: null == leads ? _self._leads : leads // ignore: cast_nullable_to_non_nullable
as List<Lead>,isInitialLoading: null == isInitialLoading ? _self.isInitialLoading : isInitialLoading // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,currentPage: null == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,isFromOfflineCache: null == isFromOfflineCache ? _self.isFromOfflineCache : isFromOfflineCache // ignore: cast_nullable_to_non_nullable
as bool,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,initialFailure: freezed == initialFailure ? _self.initialFailure : initialFailure // ignore: cast_nullable_to_non_nullable
as Failure?,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of LeadListState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get initialFailure {
    if (_self.initialFailure == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.initialFailure!, (value) {
    return _then(_self.copyWith(initialFailure: value));
  });
}/// Create a copy of LeadListState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get actionFailure {
    if (_self.actionFailure == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.actionFailure!, (value) {
    return _then(_self.copyWith(actionFailure: value));
  });
}
}

// dart format on
