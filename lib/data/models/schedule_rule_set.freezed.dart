// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'schedule_rule_set.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ScheduleRuleSet {

 DateType get dateType; List<ShowPlan> get dailyShowPlan; int get dailyLimitMinutes;// 0=不限
 Map<AdBreakType, AdBreakRule> get adRules;
/// Create a copy of ScheduleRuleSet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleRuleSetCopyWith<ScheduleRuleSet> get copyWith => _$ScheduleRuleSetCopyWithImpl<ScheduleRuleSet>(this as ScheduleRuleSet, _$identity);

  /// Serializes this ScheduleRuleSet to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleRuleSet&&(identical(other.dateType, dateType) || other.dateType == dateType)&&const DeepCollectionEquality().equals(other.dailyShowPlan, dailyShowPlan)&&(identical(other.dailyLimitMinutes, dailyLimitMinutes) || other.dailyLimitMinutes == dailyLimitMinutes)&&const DeepCollectionEquality().equals(other.adRules, adRules));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,dateType,const DeepCollectionEquality().hash(dailyShowPlan),dailyLimitMinutes,const DeepCollectionEquality().hash(adRules));

@override
String toString() {
  return 'ScheduleRuleSet(dateType: $dateType, dailyShowPlan: $dailyShowPlan, dailyLimitMinutes: $dailyLimitMinutes, adRules: $adRules)';
}


}

/// @nodoc
abstract mixin class $ScheduleRuleSetCopyWith<$Res>  {
  factory $ScheduleRuleSetCopyWith(ScheduleRuleSet value, $Res Function(ScheduleRuleSet) _then) = _$ScheduleRuleSetCopyWithImpl;
@useResult
$Res call({
 DateType dateType, List<ShowPlan> dailyShowPlan, int dailyLimitMinutes, Map<AdBreakType, AdBreakRule> adRules
});




}
/// @nodoc
class _$ScheduleRuleSetCopyWithImpl<$Res>
    implements $ScheduleRuleSetCopyWith<$Res> {
  _$ScheduleRuleSetCopyWithImpl(this._self, this._then);

  final ScheduleRuleSet _self;
  final $Res Function(ScheduleRuleSet) _then;

/// Create a copy of ScheduleRuleSet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dateType = null,Object? dailyShowPlan = null,Object? dailyLimitMinutes = null,Object? adRules = null,}) {
  return _then(_self.copyWith(
dateType: null == dateType ? _self.dateType : dateType // ignore: cast_nullable_to_non_nullable
as DateType,dailyShowPlan: null == dailyShowPlan ? _self.dailyShowPlan : dailyShowPlan // ignore: cast_nullable_to_non_nullable
as List<ShowPlan>,dailyLimitMinutes: null == dailyLimitMinutes ? _self.dailyLimitMinutes : dailyLimitMinutes // ignore: cast_nullable_to_non_nullable
as int,adRules: null == adRules ? _self.adRules : adRules // ignore: cast_nullable_to_non_nullable
as Map<AdBreakType, AdBreakRule>,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduleRuleSet].
extension ScheduleRuleSetPatterns on ScheduleRuleSet {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleRuleSet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleRuleSet() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleRuleSet value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleRuleSet():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleRuleSet value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleRuleSet() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateType dateType,  List<ShowPlan> dailyShowPlan,  int dailyLimitMinutes,  Map<AdBreakType, AdBreakRule> adRules)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleRuleSet() when $default != null:
return $default(_that.dateType,_that.dailyShowPlan,_that.dailyLimitMinutes,_that.adRules);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateType dateType,  List<ShowPlan> dailyShowPlan,  int dailyLimitMinutes,  Map<AdBreakType, AdBreakRule> adRules)  $default,) {final _that = this;
switch (_that) {
case _ScheduleRuleSet():
return $default(_that.dateType,_that.dailyShowPlan,_that.dailyLimitMinutes,_that.adRules);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateType dateType,  List<ShowPlan> dailyShowPlan,  int dailyLimitMinutes,  Map<AdBreakType, AdBreakRule> adRules)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleRuleSet() when $default != null:
return $default(_that.dateType,_that.dailyShowPlan,_that.dailyLimitMinutes,_that.adRules);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScheduleRuleSet implements ScheduleRuleSet {
  const _ScheduleRuleSet({required this.dateType, final  List<ShowPlan> dailyShowPlan = const <ShowPlan>[], this.dailyLimitMinutes = 0, final  Map<AdBreakType, AdBreakRule> adRules = const <AdBreakType, AdBreakRule>{}}): _dailyShowPlan = dailyShowPlan,_adRules = adRules;
  factory _ScheduleRuleSet.fromJson(Map<String, dynamic> json) => _$ScheduleRuleSetFromJson(json);

@override final  DateType dateType;
 final  List<ShowPlan> _dailyShowPlan;
@override@JsonKey() List<ShowPlan> get dailyShowPlan {
  if (_dailyShowPlan is EqualUnmodifiableListView) return _dailyShowPlan;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dailyShowPlan);
}

@override@JsonKey() final  int dailyLimitMinutes;
// 0=不限
 final  Map<AdBreakType, AdBreakRule> _adRules;
// 0=不限
@override@JsonKey() Map<AdBreakType, AdBreakRule> get adRules {
  if (_adRules is EqualUnmodifiableMapView) return _adRules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_adRules);
}


/// Create a copy of ScheduleRuleSet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleRuleSetCopyWith<_ScheduleRuleSet> get copyWith => __$ScheduleRuleSetCopyWithImpl<_ScheduleRuleSet>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScheduleRuleSetToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleRuleSet&&(identical(other.dateType, dateType) || other.dateType == dateType)&&const DeepCollectionEquality().equals(other._dailyShowPlan, _dailyShowPlan)&&(identical(other.dailyLimitMinutes, dailyLimitMinutes) || other.dailyLimitMinutes == dailyLimitMinutes)&&const DeepCollectionEquality().equals(other._adRules, _adRules));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,dateType,const DeepCollectionEquality().hash(_dailyShowPlan),dailyLimitMinutes,const DeepCollectionEquality().hash(_adRules));

@override
String toString() {
  return 'ScheduleRuleSet(dateType: $dateType, dailyShowPlan: $dailyShowPlan, dailyLimitMinutes: $dailyLimitMinutes, adRules: $adRules)';
}


}

/// @nodoc
abstract mixin class _$ScheduleRuleSetCopyWith<$Res> implements $ScheduleRuleSetCopyWith<$Res> {
  factory _$ScheduleRuleSetCopyWith(_ScheduleRuleSet value, $Res Function(_ScheduleRuleSet) _then) = __$ScheduleRuleSetCopyWithImpl;
@override @useResult
$Res call({
 DateType dateType, List<ShowPlan> dailyShowPlan, int dailyLimitMinutes, Map<AdBreakType, AdBreakRule> adRules
});




}
/// @nodoc
class __$ScheduleRuleSetCopyWithImpl<$Res>
    implements _$ScheduleRuleSetCopyWith<$Res> {
  __$ScheduleRuleSetCopyWithImpl(this._self, this._then);

  final _ScheduleRuleSet _self;
  final $Res Function(_ScheduleRuleSet) _then;

/// Create a copy of ScheduleRuleSet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dateType = null,Object? dailyShowPlan = null,Object? dailyLimitMinutes = null,Object? adRules = null,}) {
  return _then(_ScheduleRuleSet(
dateType: null == dateType ? _self.dateType : dateType // ignore: cast_nullable_to_non_nullable
as DateType,dailyShowPlan: null == dailyShowPlan ? _self._dailyShowPlan : dailyShowPlan // ignore: cast_nullable_to_non_nullable
as List<ShowPlan>,dailyLimitMinutes: null == dailyLimitMinutes ? _self.dailyLimitMinutes : dailyLimitMinutes // ignore: cast_nullable_to_non_nullable
as int,adRules: null == adRules ? _self._adRules : adRules // ignore: cast_nullable_to_non_nullable
as Map<AdBreakType, AdBreakRule>,
  ));
}


}

// dart format on
