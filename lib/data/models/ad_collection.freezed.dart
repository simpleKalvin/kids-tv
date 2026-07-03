// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ad_collection.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AdCollection {

 String get id; String get name; List<String> get creativeIds; int get maxDurationMinutes;
/// Create a copy of AdCollection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdCollectionCopyWith<AdCollection> get copyWith => _$AdCollectionCopyWithImpl<AdCollection>(this as AdCollection, _$identity);

  /// Serializes this AdCollection to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdCollection&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.creativeIds, creativeIds)&&(identical(other.maxDurationMinutes, maxDurationMinutes) || other.maxDurationMinutes == maxDurationMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,const DeepCollectionEquality().hash(creativeIds),maxDurationMinutes);

@override
String toString() {
  return 'AdCollection(id: $id, name: $name, creativeIds: $creativeIds, maxDurationMinutes: $maxDurationMinutes)';
}


}

/// @nodoc
abstract mixin class $AdCollectionCopyWith<$Res>  {
  factory $AdCollectionCopyWith(AdCollection value, $Res Function(AdCollection) _then) = _$AdCollectionCopyWithImpl;
@useResult
$Res call({
 String id, String name, List<String> creativeIds, int maxDurationMinutes
});




}
/// @nodoc
class _$AdCollectionCopyWithImpl<$Res>
    implements $AdCollectionCopyWith<$Res> {
  _$AdCollectionCopyWithImpl(this._self, this._then);

  final AdCollection _self;
  final $Res Function(AdCollection) _then;

/// Create a copy of AdCollection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? creativeIds = null,Object? maxDurationMinutes = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,creativeIds: null == creativeIds ? _self.creativeIds : creativeIds // ignore: cast_nullable_to_non_nullable
as List<String>,maxDurationMinutes: null == maxDurationMinutes ? _self.maxDurationMinutes : maxDurationMinutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AdCollection].
extension AdCollectionPatterns on AdCollection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdCollection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdCollection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdCollection value)  $default,){
final _that = this;
switch (_that) {
case _AdCollection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdCollection value)?  $default,){
final _that = this;
switch (_that) {
case _AdCollection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  List<String> creativeIds,  int maxDurationMinutes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdCollection() when $default != null:
return $default(_that.id,_that.name,_that.creativeIds,_that.maxDurationMinutes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  List<String> creativeIds,  int maxDurationMinutes)  $default,) {final _that = this;
switch (_that) {
case _AdCollection():
return $default(_that.id,_that.name,_that.creativeIds,_that.maxDurationMinutes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  List<String> creativeIds,  int maxDurationMinutes)?  $default,) {final _that = this;
switch (_that) {
case _AdCollection() when $default != null:
return $default(_that.id,_that.name,_that.creativeIds,_that.maxDurationMinutes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdCollection implements AdCollection {
  const _AdCollection({required this.id, required this.name, final  List<String> creativeIds = const <String>[], this.maxDurationMinutes = 0}): _creativeIds = creativeIds;
  factory _AdCollection.fromJson(Map<String, dynamic> json) => _$AdCollectionFromJson(json);

@override final  String id;
@override final  String name;
 final  List<String> _creativeIds;
@override@JsonKey() List<String> get creativeIds {
  if (_creativeIds is EqualUnmodifiableListView) return _creativeIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_creativeIds);
}

@override@JsonKey() final  int maxDurationMinutes;

/// Create a copy of AdCollection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdCollectionCopyWith<_AdCollection> get copyWith => __$AdCollectionCopyWithImpl<_AdCollection>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdCollectionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdCollection&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other._creativeIds, _creativeIds)&&(identical(other.maxDurationMinutes, maxDurationMinutes) || other.maxDurationMinutes == maxDurationMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,const DeepCollectionEquality().hash(_creativeIds),maxDurationMinutes);

@override
String toString() {
  return 'AdCollection(id: $id, name: $name, creativeIds: $creativeIds, maxDurationMinutes: $maxDurationMinutes)';
}


}

/// @nodoc
abstract mixin class _$AdCollectionCopyWith<$Res> implements $AdCollectionCopyWith<$Res> {
  factory _$AdCollectionCopyWith(_AdCollection value, $Res Function(_AdCollection) _then) = __$AdCollectionCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, List<String> creativeIds, int maxDurationMinutes
});




}
/// @nodoc
class __$AdCollectionCopyWithImpl<$Res>
    implements _$AdCollectionCopyWith<$Res> {
  __$AdCollectionCopyWithImpl(this._self, this._then);

  final _AdCollection _self;
  final $Res Function(_AdCollection) _then;

/// Create a copy of AdCollection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? creativeIds = null,Object? maxDurationMinutes = null,}) {
  return _then(_AdCollection(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,creativeIds: null == creativeIds ? _self._creativeIds : creativeIds // ignore: cast_nullable_to_non_nullable
as List<String>,maxDurationMinutes: null == maxDurationMinutes ? _self.maxDurationMinutes : maxDurationMinutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
