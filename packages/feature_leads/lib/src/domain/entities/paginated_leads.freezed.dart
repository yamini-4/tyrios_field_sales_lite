// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'paginated_leads.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaginatedLeads {

 List<Lead> get items; int get page; int get pageSize; int get totalCount; bool get hasMore; bool get isFromCache;
/// Create a copy of PaginatedLeads
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaginatedLeadsCopyWith<PaginatedLeads> get copyWith => _$PaginatedLeadsCopyWithImpl<PaginatedLeads>(this as PaginatedLeads, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaginatedLeads&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.page, page) || other.page == page)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.isFromCache, isFromCache) || other.isFromCache == isFromCache));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),page,pageSize,totalCount,hasMore,isFromCache);

@override
String toString() {
  return 'PaginatedLeads(items: $items, page: $page, pageSize: $pageSize, totalCount: $totalCount, hasMore: $hasMore, isFromCache: $isFromCache)';
}


}

/// @nodoc
abstract mixin class $PaginatedLeadsCopyWith<$Res>  {
  factory $PaginatedLeadsCopyWith(PaginatedLeads value, $Res Function(PaginatedLeads) _then) = _$PaginatedLeadsCopyWithImpl;
@useResult
$Res call({
 List<Lead> items, int page, int pageSize, int totalCount, bool hasMore, bool isFromCache
});




}
/// @nodoc
class _$PaginatedLeadsCopyWithImpl<$Res>
    implements $PaginatedLeadsCopyWith<$Res> {
  _$PaginatedLeadsCopyWithImpl(this._self, this._then);

  final PaginatedLeads _self;
  final $Res Function(PaginatedLeads) _then;

/// Create a copy of PaginatedLeads
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? page = null,Object? pageSize = null,Object? totalCount = null,Object? hasMore = null,Object? isFromCache = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<Lead>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,pageSize: null == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,isFromCache: null == isFromCache ? _self.isFromCache : isFromCache // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PaginatedLeads].
extension PaginatedLeadsPatterns on PaginatedLeads {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaginatedLeads value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaginatedLeads() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaginatedLeads value)  $default,){
final _that = this;
switch (_that) {
case _PaginatedLeads():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaginatedLeads value)?  $default,){
final _that = this;
switch (_that) {
case _PaginatedLeads() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Lead> items,  int page,  int pageSize,  int totalCount,  bool hasMore,  bool isFromCache)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaginatedLeads() when $default != null:
return $default(_that.items,_that.page,_that.pageSize,_that.totalCount,_that.hasMore,_that.isFromCache);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Lead> items,  int page,  int pageSize,  int totalCount,  bool hasMore,  bool isFromCache)  $default,) {final _that = this;
switch (_that) {
case _PaginatedLeads():
return $default(_that.items,_that.page,_that.pageSize,_that.totalCount,_that.hasMore,_that.isFromCache);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Lead> items,  int page,  int pageSize,  int totalCount,  bool hasMore,  bool isFromCache)?  $default,) {final _that = this;
switch (_that) {
case _PaginatedLeads() when $default != null:
return $default(_that.items,_that.page,_that.pageSize,_that.totalCount,_that.hasMore,_that.isFromCache);case _:
  return null;

}
}

}

/// @nodoc


class _PaginatedLeads implements PaginatedLeads {
  const _PaginatedLeads({required final  List<Lead> items, required this.page, required this.pageSize, required this.totalCount, required this.hasMore, this.isFromCache = false}): _items = items;
  

 final  List<Lead> _items;
@override List<Lead> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int page;
@override final  int pageSize;
@override final  int totalCount;
@override final  bool hasMore;
@override@JsonKey() final  bool isFromCache;

/// Create a copy of PaginatedLeads
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaginatedLeadsCopyWith<_PaginatedLeads> get copyWith => __$PaginatedLeadsCopyWithImpl<_PaginatedLeads>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaginatedLeads&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.page, page) || other.page == page)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.isFromCache, isFromCache) || other.isFromCache == isFromCache));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),page,pageSize,totalCount,hasMore,isFromCache);

@override
String toString() {
  return 'PaginatedLeads(items: $items, page: $page, pageSize: $pageSize, totalCount: $totalCount, hasMore: $hasMore, isFromCache: $isFromCache)';
}


}

/// @nodoc
abstract mixin class _$PaginatedLeadsCopyWith<$Res> implements $PaginatedLeadsCopyWith<$Res> {
  factory _$PaginatedLeadsCopyWith(_PaginatedLeads value, $Res Function(_PaginatedLeads) _then) = __$PaginatedLeadsCopyWithImpl;
@override @useResult
$Res call({
 List<Lead> items, int page, int pageSize, int totalCount, bool hasMore, bool isFromCache
});




}
/// @nodoc
class __$PaginatedLeadsCopyWithImpl<$Res>
    implements _$PaginatedLeadsCopyWith<$Res> {
  __$PaginatedLeadsCopyWithImpl(this._self, this._then);

  final _PaginatedLeads _self;
  final $Res Function(_PaginatedLeads) _then;

/// Create a copy of PaginatedLeads
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? page = null,Object? pageSize = null,Object? totalCount = null,Object? hasMore = null,Object? isFromCache = null,}) {
  return _then(_PaginatedLeads(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<Lead>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,pageSize: null == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,isFromCache: null == isFromCache ? _self.isFromCache : isFromCache // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
