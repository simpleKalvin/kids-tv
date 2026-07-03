// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'show.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ShowAttributes {

 bool get skippableIntro; bool get adsEnabled;
/// Create a copy of ShowAttributes
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShowAttributesCopyWith<ShowAttributes> get copyWith => _$ShowAttributesCopyWithImpl<ShowAttributes>(this as ShowAttributes, _$identity);

  /// Serializes this ShowAttributes to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShowAttributes&&(identical(other.skippableIntro, skippableIntro) || other.skippableIntro == skippableIntro)&&(identical(other.adsEnabled, adsEnabled) || other.adsEnabled == adsEnabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,skippableIntro,adsEnabled);

@override
String toString() {
  return 'ShowAttributes(skippableIntro: $skippableIntro, adsEnabled: $adsEnabled)';
}


}

/// @nodoc
abstract mixin class $ShowAttributesCopyWith<$Res>  {
  factory $ShowAttributesCopyWith(ShowAttributes value, $Res Function(ShowAttributes) _then) = _$ShowAttributesCopyWithImpl;
@useResult
$Res call({
 bool skippableIntro, bool adsEnabled
});




}
/// @nodoc
class _$ShowAttributesCopyWithImpl<$Res>
    implements $ShowAttributesCopyWith<$Res> {
  _$ShowAttributesCopyWithImpl(this._self, this._then);

  final ShowAttributes _self;
  final $Res Function(ShowAttributes) _then;

/// Create a copy of ShowAttributes
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? skippableIntro = null,Object? adsEnabled = null,}) {
  return _then(_self.copyWith(
skippableIntro: null == skippableIntro ? _self.skippableIntro : skippableIntro // ignore: cast_nullable_to_non_nullable
as bool,adsEnabled: null == adsEnabled ? _self.adsEnabled : adsEnabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ShowAttributes].
extension ShowAttributesPatterns on ShowAttributes {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShowAttributes value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShowAttributes() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShowAttributes value)  $default,){
final _that = this;
switch (_that) {
case _ShowAttributes():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShowAttributes value)?  $default,){
final _that = this;
switch (_that) {
case _ShowAttributes() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool skippableIntro,  bool adsEnabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShowAttributes() when $default != null:
return $default(_that.skippableIntro,_that.adsEnabled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool skippableIntro,  bool adsEnabled)  $default,) {final _that = this;
switch (_that) {
case _ShowAttributes():
return $default(_that.skippableIntro,_that.adsEnabled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool skippableIntro,  bool adsEnabled)?  $default,) {final _that = this;
switch (_that) {
case _ShowAttributes() when $default != null:
return $default(_that.skippableIntro,_that.adsEnabled);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShowAttributes implements ShowAttributes {
  const _ShowAttributes({this.skippableIntro = true, this.adsEnabled = false});
  factory _ShowAttributes.fromJson(Map<String, dynamic> json) => _$ShowAttributesFromJson(json);

@override@JsonKey() final  bool skippableIntro;
@override@JsonKey() final  bool adsEnabled;

/// Create a copy of ShowAttributes
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShowAttributesCopyWith<_ShowAttributes> get copyWith => __$ShowAttributesCopyWithImpl<_ShowAttributes>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShowAttributesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShowAttributes&&(identical(other.skippableIntro, skippableIntro) || other.skippableIntro == skippableIntro)&&(identical(other.adsEnabled, adsEnabled) || other.adsEnabled == adsEnabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,skippableIntro,adsEnabled);

@override
String toString() {
  return 'ShowAttributes(skippableIntro: $skippableIntro, adsEnabled: $adsEnabled)';
}


}

/// @nodoc
abstract mixin class _$ShowAttributesCopyWith<$Res> implements $ShowAttributesCopyWith<$Res> {
  factory _$ShowAttributesCopyWith(_ShowAttributes value, $Res Function(_ShowAttributes) _then) = __$ShowAttributesCopyWithImpl;
@override @useResult
$Res call({
 bool skippableIntro, bool adsEnabled
});




}
/// @nodoc
class __$ShowAttributesCopyWithImpl<$Res>
    implements _$ShowAttributesCopyWith<$Res> {
  __$ShowAttributesCopyWithImpl(this._self, this._then);

  final _ShowAttributes _self;
  final $Res Function(_ShowAttributes) _then;

/// Create a copy of ShowAttributes
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? skippableIntro = null,Object? adsEnabled = null,}) {
  return _then(_ShowAttributes(
skippableIntro: null == skippableIntro ? _self.skippableIntro : skippableIntro // ignore: cast_nullable_to_non_nullable
as bool,adsEnabled: null == adsEnabled ? _self.adsEnabled : adsEnabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$Show {

 String get id; String get title; String get cover; String get ageRange; ShowAttributes get attributes; List<Episode> get episodes;
/// Create a copy of Show
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShowCopyWith<Show> get copyWith => _$ShowCopyWithImpl<Show>(this as Show, _$identity);

  /// Serializes this Show to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Show&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.cover, cover) || other.cover == cover)&&(identical(other.ageRange, ageRange) || other.ageRange == ageRange)&&(identical(other.attributes, attributes) || other.attributes == attributes)&&const DeepCollectionEquality().equals(other.episodes, episodes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,cover,ageRange,attributes,const DeepCollectionEquality().hash(episodes));

@override
String toString() {
  return 'Show(id: $id, title: $title, cover: $cover, ageRange: $ageRange, attributes: $attributes, episodes: $episodes)';
}


}

/// @nodoc
abstract mixin class $ShowCopyWith<$Res>  {
  factory $ShowCopyWith(Show value, $Res Function(Show) _then) = _$ShowCopyWithImpl;
@useResult
$Res call({
 String id, String title, String cover, String ageRange, ShowAttributes attributes, List<Episode> episodes
});


$ShowAttributesCopyWith<$Res> get attributes;

}
/// @nodoc
class _$ShowCopyWithImpl<$Res>
    implements $ShowCopyWith<$Res> {
  _$ShowCopyWithImpl(this._self, this._then);

  final Show _self;
  final $Res Function(Show) _then;

/// Create a copy of Show
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? cover = null,Object? ageRange = null,Object? attributes = null,Object? episodes = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,cover: null == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as String,ageRange: null == ageRange ? _self.ageRange : ageRange // ignore: cast_nullable_to_non_nullable
as String,attributes: null == attributes ? _self.attributes : attributes // ignore: cast_nullable_to_non_nullable
as ShowAttributes,episodes: null == episodes ? _self.episodes : episodes // ignore: cast_nullable_to_non_nullable
as List<Episode>,
  ));
}
/// Create a copy of Show
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShowAttributesCopyWith<$Res> get attributes {
  
  return $ShowAttributesCopyWith<$Res>(_self.attributes, (value) {
    return _then(_self.copyWith(attributes: value));
  });
}
}


/// Adds pattern-matching-related methods to [Show].
extension ShowPatterns on Show {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Show value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Show() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Show value)  $default,){
final _that = this;
switch (_that) {
case _Show():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Show value)?  $default,){
final _that = this;
switch (_that) {
case _Show() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String cover,  String ageRange,  ShowAttributes attributes,  List<Episode> episodes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Show() when $default != null:
return $default(_that.id,_that.title,_that.cover,_that.ageRange,_that.attributes,_that.episodes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String cover,  String ageRange,  ShowAttributes attributes,  List<Episode> episodes)  $default,) {final _that = this;
switch (_that) {
case _Show():
return $default(_that.id,_that.title,_that.cover,_that.ageRange,_that.attributes,_that.episodes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String cover,  String ageRange,  ShowAttributes attributes,  List<Episode> episodes)?  $default,) {final _that = this;
switch (_that) {
case _Show() when $default != null:
return $default(_that.id,_that.title,_that.cover,_that.ageRange,_that.attributes,_that.episodes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Show implements Show {
  const _Show({required this.id, required this.title, required this.cover, required this.ageRange, this.attributes = const ShowAttributes(), final  List<Episode> episodes = const <Episode>[]}): _episodes = episodes;
  factory _Show.fromJson(Map<String, dynamic> json) => _$ShowFromJson(json);

@override final  String id;
@override final  String title;
@override final  String cover;
@override final  String ageRange;
@override@JsonKey() final  ShowAttributes attributes;
 final  List<Episode> _episodes;
@override@JsonKey() List<Episode> get episodes {
  if (_episodes is EqualUnmodifiableListView) return _episodes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_episodes);
}


/// Create a copy of Show
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShowCopyWith<_Show> get copyWith => __$ShowCopyWithImpl<_Show>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShowToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Show&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.cover, cover) || other.cover == cover)&&(identical(other.ageRange, ageRange) || other.ageRange == ageRange)&&(identical(other.attributes, attributes) || other.attributes == attributes)&&const DeepCollectionEquality().equals(other._episodes, _episodes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,cover,ageRange,attributes,const DeepCollectionEquality().hash(_episodes));

@override
String toString() {
  return 'Show(id: $id, title: $title, cover: $cover, ageRange: $ageRange, attributes: $attributes, episodes: $episodes)';
}


}

/// @nodoc
abstract mixin class _$ShowCopyWith<$Res> implements $ShowCopyWith<$Res> {
  factory _$ShowCopyWith(_Show value, $Res Function(_Show) _then) = __$ShowCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String cover, String ageRange, ShowAttributes attributes, List<Episode> episodes
});


@override $ShowAttributesCopyWith<$Res> get attributes;

}
/// @nodoc
class __$ShowCopyWithImpl<$Res>
    implements _$ShowCopyWith<$Res> {
  __$ShowCopyWithImpl(this._self, this._then);

  final _Show _self;
  final $Res Function(_Show) _then;

/// Create a copy of Show
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? cover = null,Object? ageRange = null,Object? attributes = null,Object? episodes = null,}) {
  return _then(_Show(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,cover: null == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as String,ageRange: null == ageRange ? _self.ageRange : ageRange // ignore: cast_nullable_to_non_nullable
as String,attributes: null == attributes ? _self.attributes : attributes // ignore: cast_nullable_to_non_nullable
as ShowAttributes,episodes: null == episodes ? _self._episodes : episodes // ignore: cast_nullable_to_non_nullable
as List<Episode>,
  ));
}

/// Create a copy of Show
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShowAttributesCopyWith<$Res> get attributes {
  
  return $ShowAttributesCopyWith<$Res>(_self.attributes, (value) {
    return _then(_self.copyWith(attributes: value));
  });
}
}

// dart format on
