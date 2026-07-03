// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'playback_context.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PlaybackContext {

 String get currentEpisodeId; int get episodeIndex;// 今日计划的第几集
 int get plannedEpisodeCount;// 今日计划总集数
 Duration get positionInEpisode;// 当前集已播时长
 double get progressFraction;// 0.0-1.0
 PlaybackPhase get phase;
/// Create a copy of PlaybackContext
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaybackContextCopyWith<PlaybackContext> get copyWith => _$PlaybackContextCopyWithImpl<PlaybackContext>(this as PlaybackContext, _$identity);

  /// Serializes this PlaybackContext to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaybackContext&&(identical(other.currentEpisodeId, currentEpisodeId) || other.currentEpisodeId == currentEpisodeId)&&(identical(other.episodeIndex, episodeIndex) || other.episodeIndex == episodeIndex)&&(identical(other.plannedEpisodeCount, plannedEpisodeCount) || other.plannedEpisodeCount == plannedEpisodeCount)&&(identical(other.positionInEpisode, positionInEpisode) || other.positionInEpisode == positionInEpisode)&&(identical(other.progressFraction, progressFraction) || other.progressFraction == progressFraction)&&(identical(other.phase, phase) || other.phase == phase));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,currentEpisodeId,episodeIndex,plannedEpisodeCount,positionInEpisode,progressFraction,phase);

@override
String toString() {
  return 'PlaybackContext(currentEpisodeId: $currentEpisodeId, episodeIndex: $episodeIndex, plannedEpisodeCount: $plannedEpisodeCount, positionInEpisode: $positionInEpisode, progressFraction: $progressFraction, phase: $phase)';
}


}

/// @nodoc
abstract mixin class $PlaybackContextCopyWith<$Res>  {
  factory $PlaybackContextCopyWith(PlaybackContext value, $Res Function(PlaybackContext) _then) = _$PlaybackContextCopyWithImpl;
@useResult
$Res call({
 String currentEpisodeId, int episodeIndex, int plannedEpisodeCount, Duration positionInEpisode, double progressFraction, PlaybackPhase phase
});




}
/// @nodoc
class _$PlaybackContextCopyWithImpl<$Res>
    implements $PlaybackContextCopyWith<$Res> {
  _$PlaybackContextCopyWithImpl(this._self, this._then);

  final PlaybackContext _self;
  final $Res Function(PlaybackContext) _then;

/// Create a copy of PlaybackContext
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentEpisodeId = null,Object? episodeIndex = null,Object? plannedEpisodeCount = null,Object? positionInEpisode = null,Object? progressFraction = null,Object? phase = null,}) {
  return _then(_self.copyWith(
currentEpisodeId: null == currentEpisodeId ? _self.currentEpisodeId : currentEpisodeId // ignore: cast_nullable_to_non_nullable
as String,episodeIndex: null == episodeIndex ? _self.episodeIndex : episodeIndex // ignore: cast_nullable_to_non_nullable
as int,plannedEpisodeCount: null == plannedEpisodeCount ? _self.plannedEpisodeCount : plannedEpisodeCount // ignore: cast_nullable_to_non_nullable
as int,positionInEpisode: null == positionInEpisode ? _self.positionInEpisode : positionInEpisode // ignore: cast_nullable_to_non_nullable
as Duration,progressFraction: null == progressFraction ? _self.progressFraction : progressFraction // ignore: cast_nullable_to_non_nullable
as double,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as PlaybackPhase,
  ));
}

}


/// Adds pattern-matching-related methods to [PlaybackContext].
extension PlaybackContextPatterns on PlaybackContext {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaybackContext value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaybackContext() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaybackContext value)  $default,){
final _that = this;
switch (_that) {
case _PlaybackContext():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaybackContext value)?  $default,){
final _that = this;
switch (_that) {
case _PlaybackContext() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String currentEpisodeId,  int episodeIndex,  int plannedEpisodeCount,  Duration positionInEpisode,  double progressFraction,  PlaybackPhase phase)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaybackContext() when $default != null:
return $default(_that.currentEpisodeId,_that.episodeIndex,_that.plannedEpisodeCount,_that.positionInEpisode,_that.progressFraction,_that.phase);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String currentEpisodeId,  int episodeIndex,  int plannedEpisodeCount,  Duration positionInEpisode,  double progressFraction,  PlaybackPhase phase)  $default,) {final _that = this;
switch (_that) {
case _PlaybackContext():
return $default(_that.currentEpisodeId,_that.episodeIndex,_that.plannedEpisodeCount,_that.positionInEpisode,_that.progressFraction,_that.phase);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String currentEpisodeId,  int episodeIndex,  int plannedEpisodeCount,  Duration positionInEpisode,  double progressFraction,  PlaybackPhase phase)?  $default,) {final _that = this;
switch (_that) {
case _PlaybackContext() when $default != null:
return $default(_that.currentEpisodeId,_that.episodeIndex,_that.plannedEpisodeCount,_that.positionInEpisode,_that.progressFraction,_that.phase);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlaybackContext implements PlaybackContext {
  const _PlaybackContext({required this.currentEpisodeId, required this.episodeIndex, required this.plannedEpisodeCount, required this.positionInEpisode, required this.progressFraction, required this.phase});
  factory _PlaybackContext.fromJson(Map<String, dynamic> json) => _$PlaybackContextFromJson(json);

@override final  String currentEpisodeId;
@override final  int episodeIndex;
// 今日计划的第几集
@override final  int plannedEpisodeCount;
// 今日计划总集数
@override final  Duration positionInEpisode;
// 当前集已播时长
@override final  double progressFraction;
// 0.0-1.0
@override final  PlaybackPhase phase;

/// Create a copy of PlaybackContext
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaybackContextCopyWith<_PlaybackContext> get copyWith => __$PlaybackContextCopyWithImpl<_PlaybackContext>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlaybackContextToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaybackContext&&(identical(other.currentEpisodeId, currentEpisodeId) || other.currentEpisodeId == currentEpisodeId)&&(identical(other.episodeIndex, episodeIndex) || other.episodeIndex == episodeIndex)&&(identical(other.plannedEpisodeCount, plannedEpisodeCount) || other.plannedEpisodeCount == plannedEpisodeCount)&&(identical(other.positionInEpisode, positionInEpisode) || other.positionInEpisode == positionInEpisode)&&(identical(other.progressFraction, progressFraction) || other.progressFraction == progressFraction)&&(identical(other.phase, phase) || other.phase == phase));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,currentEpisodeId,episodeIndex,plannedEpisodeCount,positionInEpisode,progressFraction,phase);

@override
String toString() {
  return 'PlaybackContext(currentEpisodeId: $currentEpisodeId, episodeIndex: $episodeIndex, plannedEpisodeCount: $plannedEpisodeCount, positionInEpisode: $positionInEpisode, progressFraction: $progressFraction, phase: $phase)';
}


}

/// @nodoc
abstract mixin class _$PlaybackContextCopyWith<$Res> implements $PlaybackContextCopyWith<$Res> {
  factory _$PlaybackContextCopyWith(_PlaybackContext value, $Res Function(_PlaybackContext) _then) = __$PlaybackContextCopyWithImpl;
@override @useResult
$Res call({
 String currentEpisodeId, int episodeIndex, int plannedEpisodeCount, Duration positionInEpisode, double progressFraction, PlaybackPhase phase
});




}
/// @nodoc
class __$PlaybackContextCopyWithImpl<$Res>
    implements _$PlaybackContextCopyWith<$Res> {
  __$PlaybackContextCopyWithImpl(this._self, this._then);

  final _PlaybackContext _self;
  final $Res Function(_PlaybackContext) _then;

/// Create a copy of PlaybackContext
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentEpisodeId = null,Object? episodeIndex = null,Object? plannedEpisodeCount = null,Object? positionInEpisode = null,Object? progressFraction = null,Object? phase = null,}) {
  return _then(_PlaybackContext(
currentEpisodeId: null == currentEpisodeId ? _self.currentEpisodeId : currentEpisodeId // ignore: cast_nullable_to_non_nullable
as String,episodeIndex: null == episodeIndex ? _self.episodeIndex : episodeIndex // ignore: cast_nullable_to_non_nullable
as int,plannedEpisodeCount: null == plannedEpisodeCount ? _self.plannedEpisodeCount : plannedEpisodeCount // ignore: cast_nullable_to_non_nullable
as int,positionInEpisode: null == positionInEpisode ? _self.positionInEpisode : positionInEpisode // ignore: cast_nullable_to_non_nullable
as Duration,progressFraction: null == progressFraction ? _self.progressFraction : progressFraction // ignore: cast_nullable_to_non_nullable
as double,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as PlaybackPhase,
  ));
}


}

// dart format on
