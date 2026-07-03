// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ad_creative.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AdCreative {

 String get id; String get title; String get assetPath; int get durationSeconds; bool get enabled;
/// Create a copy of AdCreative
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdCreativeCopyWith<AdCreative> get copyWith => _$AdCreativeCopyWithImpl<AdCreative>(this as AdCreative, _$identity);

  /// Serializes this AdCreative to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdCreative&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.assetPath, assetPath) || other.assetPath == assetPath)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.enabled, enabled) || other.enabled == enabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,assetPath,durationSeconds,enabled);

@override
String toString() {
  return 'AdCreative(id: $id, title: $title, assetPath: $assetPath, durationSeconds: $durationSeconds, enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class $AdCreativeCopyWith<$Res>  {
  factory $AdCreativeCopyWith(AdCreative value, $Res Function(AdCreative) _then) = _$AdCreativeCopyWithImpl;
@useResult
$Res call({
 String id, String title, String assetPath, int durationSeconds, bool enabled
});




}
/// @nodoc
class _$AdCreativeCopyWithImpl<$Res>
    implements $AdCreativeCopyWith<$Res> {
  _$AdCreativeCopyWithImpl(this._self, this._then);

  final AdCreative _self;
  final $Res Function(AdCreative) _then;

/// Create a copy of AdCreative
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? assetPath = null,Object? durationSeconds = null,Object? enabled = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,assetPath: null == assetPath ? _self.assetPath : assetPath // ignore: cast_nullable_to_non_nullable
as String,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AdCreative].
extension AdCreativePatterns on AdCreative {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdCreative value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdCreative() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdCreative value)  $default,){
final _that = this;
switch (_that) {
case _AdCreative():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdCreative value)?  $default,){
final _that = this;
switch (_that) {
case _AdCreative() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String assetPath,  int durationSeconds,  bool enabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdCreative() when $default != null:
return $default(_that.id,_that.title,_that.assetPath,_that.durationSeconds,_that.enabled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String assetPath,  int durationSeconds,  bool enabled)  $default,) {final _that = this;
switch (_that) {
case _AdCreative():
return $default(_that.id,_that.title,_that.assetPath,_that.durationSeconds,_that.enabled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String assetPath,  int durationSeconds,  bool enabled)?  $default,) {final _that = this;
switch (_that) {
case _AdCreative() when $default != null:
return $default(_that.id,_that.title,_that.assetPath,_that.durationSeconds,_that.enabled);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdCreative implements AdCreative {
  const _AdCreative({required this.id, required this.title, required this.assetPath, this.durationSeconds = 0, this.enabled = true});
  factory _AdCreative.fromJson(Map<String, dynamic> json) => _$AdCreativeFromJson(json);

@override final  String id;
@override final  String title;
@override final  String assetPath;
@override@JsonKey() final  int durationSeconds;
@override@JsonKey() final  bool enabled;

/// Create a copy of AdCreative
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdCreativeCopyWith<_AdCreative> get copyWith => __$AdCreativeCopyWithImpl<_AdCreative>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdCreativeToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdCreative&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.assetPath, assetPath) || other.assetPath == assetPath)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.enabled, enabled) || other.enabled == enabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,assetPath,durationSeconds,enabled);

@override
String toString() {
  return 'AdCreative(id: $id, title: $title, assetPath: $assetPath, durationSeconds: $durationSeconds, enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class _$AdCreativeCopyWith<$Res> implements $AdCreativeCopyWith<$Res> {
  factory _$AdCreativeCopyWith(_AdCreative value, $Res Function(_AdCreative) _then) = __$AdCreativeCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String assetPath, int durationSeconds, bool enabled
});




}
/// @nodoc
class __$AdCreativeCopyWithImpl<$Res>
    implements _$AdCreativeCopyWith<$Res> {
  __$AdCreativeCopyWithImpl(this._self, this._then);

  final _AdCreative _self;
  final $Res Function(_AdCreative) _then;

/// Create a copy of AdCreative
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? assetPath = null,Object? durationSeconds = null,Object? enabled = null,}) {
  return _then(_AdCreative(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,assetPath: null == assetPath ? _self.assetPath : assetPath // ignore: cast_nullable_to_non_nullable
as String,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
