// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'media_segment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MediaSegment {

 String get assetPath; SegmentKind get kind; String? get episodeId;// kind=episode 时
 String? get adCreativeId;// kind=ad 时
 bool get isLooping;
/// Create a copy of MediaSegment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaSegmentCopyWith<MediaSegment> get copyWith => _$MediaSegmentCopyWithImpl<MediaSegment>(this as MediaSegment, _$identity);

  /// Serializes this MediaSegment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaSegment&&(identical(other.assetPath, assetPath) || other.assetPath == assetPath)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.episodeId, episodeId) || other.episodeId == episodeId)&&(identical(other.adCreativeId, adCreativeId) || other.adCreativeId == adCreativeId)&&(identical(other.isLooping, isLooping) || other.isLooping == isLooping));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,assetPath,kind,episodeId,adCreativeId,isLooping);

@override
String toString() {
  return 'MediaSegment(assetPath: $assetPath, kind: $kind, episodeId: $episodeId, adCreativeId: $adCreativeId, isLooping: $isLooping)';
}


}

/// @nodoc
abstract mixin class $MediaSegmentCopyWith<$Res>  {
  factory $MediaSegmentCopyWith(MediaSegment value, $Res Function(MediaSegment) _then) = _$MediaSegmentCopyWithImpl;
@useResult
$Res call({
 String assetPath, SegmentKind kind, String? episodeId, String? adCreativeId, bool isLooping
});




}
/// @nodoc
class _$MediaSegmentCopyWithImpl<$Res>
    implements $MediaSegmentCopyWith<$Res> {
  _$MediaSegmentCopyWithImpl(this._self, this._then);

  final MediaSegment _self;
  final $Res Function(MediaSegment) _then;

/// Create a copy of MediaSegment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? assetPath = null,Object? kind = null,Object? episodeId = freezed,Object? adCreativeId = freezed,Object? isLooping = null,}) {
  return _then(_self.copyWith(
assetPath: null == assetPath ? _self.assetPath : assetPath // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SegmentKind,episodeId: freezed == episodeId ? _self.episodeId : episodeId // ignore: cast_nullable_to_non_nullable
as String?,adCreativeId: freezed == adCreativeId ? _self.adCreativeId : adCreativeId // ignore: cast_nullable_to_non_nullable
as String?,isLooping: null == isLooping ? _self.isLooping : isLooping // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MediaSegment].
extension MediaSegmentPatterns on MediaSegment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MediaSegment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MediaSegment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MediaSegment value)  $default,){
final _that = this;
switch (_that) {
case _MediaSegment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MediaSegment value)?  $default,){
final _that = this;
switch (_that) {
case _MediaSegment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String assetPath,  SegmentKind kind,  String? episodeId,  String? adCreativeId,  bool isLooping)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MediaSegment() when $default != null:
return $default(_that.assetPath,_that.kind,_that.episodeId,_that.adCreativeId,_that.isLooping);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String assetPath,  SegmentKind kind,  String? episodeId,  String? adCreativeId,  bool isLooping)  $default,) {final _that = this;
switch (_that) {
case _MediaSegment():
return $default(_that.assetPath,_that.kind,_that.episodeId,_that.adCreativeId,_that.isLooping);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String assetPath,  SegmentKind kind,  String? episodeId,  String? adCreativeId,  bool isLooping)?  $default,) {final _that = this;
switch (_that) {
case _MediaSegment() when $default != null:
return $default(_that.assetPath,_that.kind,_that.episodeId,_that.adCreativeId,_that.isLooping);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MediaSegment implements MediaSegment {
  const _MediaSegment({required this.assetPath, required this.kind, this.episodeId, this.adCreativeId, this.isLooping = false});
  factory _MediaSegment.fromJson(Map<String, dynamic> json) => _$MediaSegmentFromJson(json);

@override final  String assetPath;
@override final  SegmentKind kind;
@override final  String? episodeId;
// kind=episode 时
@override final  String? adCreativeId;
// kind=ad 时
@override@JsonKey() final  bool isLooping;

/// Create a copy of MediaSegment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MediaSegmentCopyWith<_MediaSegment> get copyWith => __$MediaSegmentCopyWithImpl<_MediaSegment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MediaSegmentToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MediaSegment&&(identical(other.assetPath, assetPath) || other.assetPath == assetPath)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.episodeId, episodeId) || other.episodeId == episodeId)&&(identical(other.adCreativeId, adCreativeId) || other.adCreativeId == adCreativeId)&&(identical(other.isLooping, isLooping) || other.isLooping == isLooping));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,assetPath,kind,episodeId,adCreativeId,isLooping);

@override
String toString() {
  return 'MediaSegment(assetPath: $assetPath, kind: $kind, episodeId: $episodeId, adCreativeId: $adCreativeId, isLooping: $isLooping)';
}


}

/// @nodoc
abstract mixin class _$MediaSegmentCopyWith<$Res> implements $MediaSegmentCopyWith<$Res> {
  factory _$MediaSegmentCopyWith(_MediaSegment value, $Res Function(_MediaSegment) _then) = __$MediaSegmentCopyWithImpl;
@override @useResult
$Res call({
 String assetPath, SegmentKind kind, String? episodeId, String? adCreativeId, bool isLooping
});




}
/// @nodoc
class __$MediaSegmentCopyWithImpl<$Res>
    implements _$MediaSegmentCopyWith<$Res> {
  __$MediaSegmentCopyWithImpl(this._self, this._then);

  final _MediaSegment _self;
  final $Res Function(_MediaSegment) _then;

/// Create a copy of MediaSegment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? assetPath = null,Object? kind = null,Object? episodeId = freezed,Object? adCreativeId = freezed,Object? isLooping = null,}) {
  return _then(_MediaSegment(
assetPath: null == assetPath ? _self.assetPath : assetPath // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SegmentKind,episodeId: freezed == episodeId ? _self.episodeId : episodeId // ignore: cast_nullable_to_non_nullable
as String?,adCreativeId: freezed == adCreativeId ? _self.adCreativeId : adCreativeId // ignore: cast_nullable_to_non_nullable
as String?,isLooping: null == isLooping ? _self.isLooping : isLooping // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
