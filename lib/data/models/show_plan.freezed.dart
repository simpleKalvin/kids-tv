// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'show_plan.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ShowPlan {

 String get showId; int get episodeCount;// 今天播几集
 List<String> get episodeIds;// 可选：指定具体集；空=按顺序取
 ScheduleMode get mode;// 该节目的排播模式
 int get startMinutes;// strict/hybrid 用：当天 0 点起的分钟数（1080=18:00）
 int get endMinutes;
/// Create a copy of ShowPlan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShowPlanCopyWith<ShowPlan> get copyWith => _$ShowPlanCopyWithImpl<ShowPlan>(this as ShowPlan, _$identity);

  /// Serializes this ShowPlan to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShowPlan&&(identical(other.showId, showId) || other.showId == showId)&&(identical(other.episodeCount, episodeCount) || other.episodeCount == episodeCount)&&const DeepCollectionEquality().equals(other.episodeIds, episodeIds)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.startMinutes, startMinutes) || other.startMinutes == startMinutes)&&(identical(other.endMinutes, endMinutes) || other.endMinutes == endMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,showId,episodeCount,const DeepCollectionEquality().hash(episodeIds),mode,startMinutes,endMinutes);

@override
String toString() {
  return 'ShowPlan(showId: $showId, episodeCount: $episodeCount, episodeIds: $episodeIds, mode: $mode, startMinutes: $startMinutes, endMinutes: $endMinutes)';
}


}

/// @nodoc
abstract mixin class $ShowPlanCopyWith<$Res>  {
  factory $ShowPlanCopyWith(ShowPlan value, $Res Function(ShowPlan) _then) = _$ShowPlanCopyWithImpl;
@useResult
$Res call({
 String showId, int episodeCount, List<String> episodeIds, ScheduleMode mode, int startMinutes, int endMinutes
});




}
/// @nodoc
class _$ShowPlanCopyWithImpl<$Res>
    implements $ShowPlanCopyWith<$Res> {
  _$ShowPlanCopyWithImpl(this._self, this._then);

  final ShowPlan _self;
  final $Res Function(ShowPlan) _then;

/// Create a copy of ShowPlan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? showId = null,Object? episodeCount = null,Object? episodeIds = null,Object? mode = null,Object? startMinutes = null,Object? endMinutes = null,}) {
  return _then(_self.copyWith(
showId: null == showId ? _self.showId : showId // ignore: cast_nullable_to_non_nullable
as String,episodeCount: null == episodeCount ? _self.episodeCount : episodeCount // ignore: cast_nullable_to_non_nullable
as int,episodeIds: null == episodeIds ? _self.episodeIds : episodeIds // ignore: cast_nullable_to_non_nullable
as List<String>,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as ScheduleMode,startMinutes: null == startMinutes ? _self.startMinutes : startMinutes // ignore: cast_nullable_to_non_nullable
as int,endMinutes: null == endMinutes ? _self.endMinutes : endMinutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ShowPlan].
extension ShowPlanPatterns on ShowPlan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShowPlan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShowPlan() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShowPlan value)  $default,){
final _that = this;
switch (_that) {
case _ShowPlan():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShowPlan value)?  $default,){
final _that = this;
switch (_that) {
case _ShowPlan() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String showId,  int episodeCount,  List<String> episodeIds,  ScheduleMode mode,  int startMinutes,  int endMinutes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShowPlan() when $default != null:
return $default(_that.showId,_that.episodeCount,_that.episodeIds,_that.mode,_that.startMinutes,_that.endMinutes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String showId,  int episodeCount,  List<String> episodeIds,  ScheduleMode mode,  int startMinutes,  int endMinutes)  $default,) {final _that = this;
switch (_that) {
case _ShowPlan():
return $default(_that.showId,_that.episodeCount,_that.episodeIds,_that.mode,_that.startMinutes,_that.endMinutes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String showId,  int episodeCount,  List<String> episodeIds,  ScheduleMode mode,  int startMinutes,  int endMinutes)?  $default,) {final _that = this;
switch (_that) {
case _ShowPlan() when $default != null:
return $default(_that.showId,_that.episodeCount,_that.episodeIds,_that.mode,_that.startMinutes,_that.endMinutes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShowPlan implements ShowPlan {
  const _ShowPlan({required this.showId, required this.episodeCount, final  List<String> episodeIds = const <String>[], this.mode = ScheduleMode.daily, this.startMinutes = 0, this.endMinutes = 0}): _episodeIds = episodeIds;
  factory _ShowPlan.fromJson(Map<String, dynamic> json) => _$ShowPlanFromJson(json);

@override final  String showId;
@override final  int episodeCount;
// 今天播几集
 final  List<String> _episodeIds;
// 今天播几集
@override@JsonKey() List<String> get episodeIds {
  if (_episodeIds is EqualUnmodifiableListView) return _episodeIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_episodeIds);
}

// 可选：指定具体集；空=按顺序取
@override@JsonKey() final  ScheduleMode mode;
// 该节目的排播模式
@override@JsonKey() final  int startMinutes;
// strict/hybrid 用：当天 0 点起的分钟数（1080=18:00）
@override@JsonKey() final  int endMinutes;

/// Create a copy of ShowPlan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShowPlanCopyWith<_ShowPlan> get copyWith => __$ShowPlanCopyWithImpl<_ShowPlan>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShowPlanToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShowPlan&&(identical(other.showId, showId) || other.showId == showId)&&(identical(other.episodeCount, episodeCount) || other.episodeCount == episodeCount)&&const DeepCollectionEquality().equals(other._episodeIds, _episodeIds)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.startMinutes, startMinutes) || other.startMinutes == startMinutes)&&(identical(other.endMinutes, endMinutes) || other.endMinutes == endMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,showId,episodeCount,const DeepCollectionEquality().hash(_episodeIds),mode,startMinutes,endMinutes);

@override
String toString() {
  return 'ShowPlan(showId: $showId, episodeCount: $episodeCount, episodeIds: $episodeIds, mode: $mode, startMinutes: $startMinutes, endMinutes: $endMinutes)';
}


}

/// @nodoc
abstract mixin class _$ShowPlanCopyWith<$Res> implements $ShowPlanCopyWith<$Res> {
  factory _$ShowPlanCopyWith(_ShowPlan value, $Res Function(_ShowPlan) _then) = __$ShowPlanCopyWithImpl;
@override @useResult
$Res call({
 String showId, int episodeCount, List<String> episodeIds, ScheduleMode mode, int startMinutes, int endMinutes
});




}
/// @nodoc
class __$ShowPlanCopyWithImpl<$Res>
    implements _$ShowPlanCopyWith<$Res> {
  __$ShowPlanCopyWithImpl(this._self, this._then);

  final _ShowPlan _self;
  final $Res Function(_ShowPlan) _then;

/// Create a copy of ShowPlan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? showId = null,Object? episodeCount = null,Object? episodeIds = null,Object? mode = null,Object? startMinutes = null,Object? endMinutes = null,}) {
  return _then(_ShowPlan(
showId: null == showId ? _self.showId : showId // ignore: cast_nullable_to_non_nullable
as String,episodeCount: null == episodeCount ? _self.episodeCount : episodeCount // ignore: cast_nullable_to_non_nullable
as int,episodeIds: null == episodeIds ? _self._episodeIds : episodeIds // ignore: cast_nullable_to_non_nullable
as List<String>,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as ScheduleMode,startMinutes: null == startMinutes ? _self.startMinutes : startMinutes // ignore: cast_nullable_to_non_nullable
as int,endMinutes: null == endMinutes ? _self.endMinutes : endMinutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
