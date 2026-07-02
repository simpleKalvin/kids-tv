// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ad_break_type.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AdBreakRule {

 AdBreakType get type; bool get enabled; String? get collectionId;// enabled=true 时必填，引用 AdCollection（Phase 2）
 int get count;// 每轮插几条
 int get intervalMinutes;// 片中：每 N 分钟触发一次
 int get progressPercent;// 片中：到 X% 触发
 bool get loopEnabled;// 是否循环
 int get loopIntervalMinutes;
/// Create a copy of AdBreakRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdBreakRuleCopyWith<AdBreakRule> get copyWith => _$AdBreakRuleCopyWithImpl<AdBreakRule>(this as AdBreakRule, _$identity);

  /// Serializes this AdBreakRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdBreakRule&&(identical(other.type, type) || other.type == type)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.collectionId, collectionId) || other.collectionId == collectionId)&&(identical(other.count, count) || other.count == count)&&(identical(other.intervalMinutes, intervalMinutes) || other.intervalMinutes == intervalMinutes)&&(identical(other.progressPercent, progressPercent) || other.progressPercent == progressPercent)&&(identical(other.loopEnabled, loopEnabled) || other.loopEnabled == loopEnabled)&&(identical(other.loopIntervalMinutes, loopIntervalMinutes) || other.loopIntervalMinutes == loopIntervalMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,enabled,collectionId,count,intervalMinutes,progressPercent,loopEnabled,loopIntervalMinutes);

@override
String toString() {
  return 'AdBreakRule(type: $type, enabled: $enabled, collectionId: $collectionId, count: $count, intervalMinutes: $intervalMinutes, progressPercent: $progressPercent, loopEnabled: $loopEnabled, loopIntervalMinutes: $loopIntervalMinutes)';
}


}

/// @nodoc
abstract mixin class $AdBreakRuleCopyWith<$Res>  {
  factory $AdBreakRuleCopyWith(AdBreakRule value, $Res Function(AdBreakRule) _then) = _$AdBreakRuleCopyWithImpl;
@useResult
$Res call({
 AdBreakType type, bool enabled, String? collectionId, int count, int intervalMinutes, int progressPercent, bool loopEnabled, int loopIntervalMinutes
});




}
/// @nodoc
class _$AdBreakRuleCopyWithImpl<$Res>
    implements $AdBreakRuleCopyWith<$Res> {
  _$AdBreakRuleCopyWithImpl(this._self, this._then);

  final AdBreakRule _self;
  final $Res Function(AdBreakRule) _then;

/// Create a copy of AdBreakRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? enabled = null,Object? collectionId = freezed,Object? count = null,Object? intervalMinutes = null,Object? progressPercent = null,Object? loopEnabled = null,Object? loopIntervalMinutes = null,}) {
  return _then(_self.copyWith(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AdBreakType,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,collectionId: freezed == collectionId ? _self.collectionId : collectionId // ignore: cast_nullable_to_non_nullable
as String?,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,intervalMinutes: null == intervalMinutes ? _self.intervalMinutes : intervalMinutes // ignore: cast_nullable_to_non_nullable
as int,progressPercent: null == progressPercent ? _self.progressPercent : progressPercent // ignore: cast_nullable_to_non_nullable
as int,loopEnabled: null == loopEnabled ? _self.loopEnabled : loopEnabled // ignore: cast_nullable_to_non_nullable
as bool,loopIntervalMinutes: null == loopIntervalMinutes ? _self.loopIntervalMinutes : loopIntervalMinutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AdBreakRule].
extension AdBreakRulePatterns on AdBreakRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdBreakRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdBreakRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdBreakRule value)  $default,){
final _that = this;
switch (_that) {
case _AdBreakRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdBreakRule value)?  $default,){
final _that = this;
switch (_that) {
case _AdBreakRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AdBreakType type,  bool enabled,  String? collectionId,  int count,  int intervalMinutes,  int progressPercent,  bool loopEnabled,  int loopIntervalMinutes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdBreakRule() when $default != null:
return $default(_that.type,_that.enabled,_that.collectionId,_that.count,_that.intervalMinutes,_that.progressPercent,_that.loopEnabled,_that.loopIntervalMinutes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AdBreakType type,  bool enabled,  String? collectionId,  int count,  int intervalMinutes,  int progressPercent,  bool loopEnabled,  int loopIntervalMinutes)  $default,) {final _that = this;
switch (_that) {
case _AdBreakRule():
return $default(_that.type,_that.enabled,_that.collectionId,_that.count,_that.intervalMinutes,_that.progressPercent,_that.loopEnabled,_that.loopIntervalMinutes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AdBreakType type,  bool enabled,  String? collectionId,  int count,  int intervalMinutes,  int progressPercent,  bool loopEnabled,  int loopIntervalMinutes)?  $default,) {final _that = this;
switch (_that) {
case _AdBreakRule() when $default != null:
return $default(_that.type,_that.enabled,_that.collectionId,_that.count,_that.intervalMinutes,_that.progressPercent,_that.loopEnabled,_that.loopIntervalMinutes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdBreakRule implements AdBreakRule {
  const _AdBreakRule({required this.type, this.enabled = false, this.collectionId, this.count = 1, this.intervalMinutes = 0, this.progressPercent = 0, this.loopEnabled = false, this.loopIntervalMinutes = 0});
  factory _AdBreakRule.fromJson(Map<String, dynamic> json) => _$AdBreakRuleFromJson(json);

@override final  AdBreakType type;
@override@JsonKey() final  bool enabled;
@override final  String? collectionId;
// enabled=true 时必填，引用 AdCollection（Phase 2）
@override@JsonKey() final  int count;
// 每轮插几条
@override@JsonKey() final  int intervalMinutes;
// 片中：每 N 分钟触发一次
@override@JsonKey() final  int progressPercent;
// 片中：到 X% 触发
@override@JsonKey() final  bool loopEnabled;
// 是否循环
@override@JsonKey() final  int loopIntervalMinutes;

/// Create a copy of AdBreakRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdBreakRuleCopyWith<_AdBreakRule> get copyWith => __$AdBreakRuleCopyWithImpl<_AdBreakRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdBreakRuleToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdBreakRule&&(identical(other.type, type) || other.type == type)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.collectionId, collectionId) || other.collectionId == collectionId)&&(identical(other.count, count) || other.count == count)&&(identical(other.intervalMinutes, intervalMinutes) || other.intervalMinutes == intervalMinutes)&&(identical(other.progressPercent, progressPercent) || other.progressPercent == progressPercent)&&(identical(other.loopEnabled, loopEnabled) || other.loopEnabled == loopEnabled)&&(identical(other.loopIntervalMinutes, loopIntervalMinutes) || other.loopIntervalMinutes == loopIntervalMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,enabled,collectionId,count,intervalMinutes,progressPercent,loopEnabled,loopIntervalMinutes);

@override
String toString() {
  return 'AdBreakRule(type: $type, enabled: $enabled, collectionId: $collectionId, count: $count, intervalMinutes: $intervalMinutes, progressPercent: $progressPercent, loopEnabled: $loopEnabled, loopIntervalMinutes: $loopIntervalMinutes)';
}


}

/// @nodoc
abstract mixin class _$AdBreakRuleCopyWith<$Res> implements $AdBreakRuleCopyWith<$Res> {
  factory _$AdBreakRuleCopyWith(_AdBreakRule value, $Res Function(_AdBreakRule) _then) = __$AdBreakRuleCopyWithImpl;
@override @useResult
$Res call({
 AdBreakType type, bool enabled, String? collectionId, int count, int intervalMinutes, int progressPercent, bool loopEnabled, int loopIntervalMinutes
});




}
/// @nodoc
class __$AdBreakRuleCopyWithImpl<$Res>
    implements _$AdBreakRuleCopyWith<$Res> {
  __$AdBreakRuleCopyWithImpl(this._self, this._then);

  final _AdBreakRule _self;
  final $Res Function(_AdBreakRule) _then;

/// Create a copy of AdBreakRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? enabled = null,Object? collectionId = freezed,Object? count = null,Object? intervalMinutes = null,Object? progressPercent = null,Object? loopEnabled = null,Object? loopIntervalMinutes = null,}) {
  return _then(_AdBreakRule(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AdBreakType,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,collectionId: freezed == collectionId ? _self.collectionId : collectionId // ignore: cast_nullable_to_non_nullable
as String?,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,intervalMinutes: null == intervalMinutes ? _self.intervalMinutes : intervalMinutes // ignore: cast_nullable_to_non_nullable
as int,progressPercent: null == progressPercent ? _self.progressPercent : progressPercent // ignore: cast_nullable_to_non_nullable
as int,loopEnabled: null == loopEnabled ? _self.loopEnabled : loopEnabled // ignore: cast_nullable_to_non_nullable
as bool,loopIntervalMinutes: null == loopIntervalMinutes ? _self.loopIntervalMinutes : loopIntervalMinutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
