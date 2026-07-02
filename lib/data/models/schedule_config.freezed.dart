// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'schedule_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ScheduleConfig {

 Map<DateType, ScheduleRuleSet> get ruleSets;// 按 DateType 索引
 HolidayTemplates get holidayTemplates; List<DateRange> get customRanges;
/// Create a copy of ScheduleConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleConfigCopyWith<ScheduleConfig> get copyWith => _$ScheduleConfigCopyWithImpl<ScheduleConfig>(this as ScheduleConfig, _$identity);

  /// Serializes this ScheduleConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleConfig&&const DeepCollectionEquality().equals(other.ruleSets, ruleSets)&&(identical(other.holidayTemplates, holidayTemplates) || other.holidayTemplates == holidayTemplates)&&const DeepCollectionEquality().equals(other.customRanges, customRanges));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(ruleSets),holidayTemplates,const DeepCollectionEquality().hash(customRanges));

@override
String toString() {
  return 'ScheduleConfig(ruleSets: $ruleSets, holidayTemplates: $holidayTemplates, customRanges: $customRanges)';
}


}

/// @nodoc
abstract mixin class $ScheduleConfigCopyWith<$Res>  {
  factory $ScheduleConfigCopyWith(ScheduleConfig value, $Res Function(ScheduleConfig) _then) = _$ScheduleConfigCopyWithImpl;
@useResult
$Res call({
 Map<DateType, ScheduleRuleSet> ruleSets, HolidayTemplates holidayTemplates, List<DateRange> customRanges
});


$HolidayTemplatesCopyWith<$Res> get holidayTemplates;

}
/// @nodoc
class _$ScheduleConfigCopyWithImpl<$Res>
    implements $ScheduleConfigCopyWith<$Res> {
  _$ScheduleConfigCopyWithImpl(this._self, this._then);

  final ScheduleConfig _self;
  final $Res Function(ScheduleConfig) _then;

/// Create a copy of ScheduleConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ruleSets = null,Object? holidayTemplates = null,Object? customRanges = null,}) {
  return _then(_self.copyWith(
ruleSets: null == ruleSets ? _self.ruleSets : ruleSets // ignore: cast_nullable_to_non_nullable
as Map<DateType, ScheduleRuleSet>,holidayTemplates: null == holidayTemplates ? _self.holidayTemplates : holidayTemplates // ignore: cast_nullable_to_non_nullable
as HolidayTemplates,customRanges: null == customRanges ? _self.customRanges : customRanges // ignore: cast_nullable_to_non_nullable
as List<DateRange>,
  ));
}
/// Create a copy of ScheduleConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HolidayTemplatesCopyWith<$Res> get holidayTemplates {
  
  return $HolidayTemplatesCopyWith<$Res>(_self.holidayTemplates, (value) {
    return _then(_self.copyWith(holidayTemplates: value));
  });
}
}


/// Adds pattern-matching-related methods to [ScheduleConfig].
extension ScheduleConfigPatterns on ScheduleConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleConfig value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleConfig value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<DateType, ScheduleRuleSet> ruleSets,  HolidayTemplates holidayTemplates,  List<DateRange> customRanges)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleConfig() when $default != null:
return $default(_that.ruleSets,_that.holidayTemplates,_that.customRanges);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<DateType, ScheduleRuleSet> ruleSets,  HolidayTemplates holidayTemplates,  List<DateRange> customRanges)  $default,) {final _that = this;
switch (_that) {
case _ScheduleConfig():
return $default(_that.ruleSets,_that.holidayTemplates,_that.customRanges);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<DateType, ScheduleRuleSet> ruleSets,  HolidayTemplates holidayTemplates,  List<DateRange> customRanges)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleConfig() when $default != null:
return $default(_that.ruleSets,_that.holidayTemplates,_that.customRanges);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScheduleConfig implements ScheduleConfig {
  const _ScheduleConfig({final  Map<DateType, ScheduleRuleSet> ruleSets = const <DateType, ScheduleRuleSet>{}, this.holidayTemplates = const HolidayTemplates(), final  List<DateRange> customRanges = const <DateRange>[]}): _ruleSets = ruleSets,_customRanges = customRanges;
  factory _ScheduleConfig.fromJson(Map<String, dynamic> json) => _$ScheduleConfigFromJson(json);

 final  Map<DateType, ScheduleRuleSet> _ruleSets;
@override@JsonKey() Map<DateType, ScheduleRuleSet> get ruleSets {
  if (_ruleSets is EqualUnmodifiableMapView) return _ruleSets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_ruleSets);
}

// 按 DateType 索引
@override@JsonKey() final  HolidayTemplates holidayTemplates;
 final  List<DateRange> _customRanges;
@override@JsonKey() List<DateRange> get customRanges {
  if (_customRanges is EqualUnmodifiableListView) return _customRanges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_customRanges);
}


/// Create a copy of ScheduleConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleConfigCopyWith<_ScheduleConfig> get copyWith => __$ScheduleConfigCopyWithImpl<_ScheduleConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScheduleConfigToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleConfig&&const DeepCollectionEquality().equals(other._ruleSets, _ruleSets)&&(identical(other.holidayTemplates, holidayTemplates) || other.holidayTemplates == holidayTemplates)&&const DeepCollectionEquality().equals(other._customRanges, _customRanges));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_ruleSets),holidayTemplates,const DeepCollectionEquality().hash(_customRanges));

@override
String toString() {
  return 'ScheduleConfig(ruleSets: $ruleSets, holidayTemplates: $holidayTemplates, customRanges: $customRanges)';
}


}

/// @nodoc
abstract mixin class _$ScheduleConfigCopyWith<$Res> implements $ScheduleConfigCopyWith<$Res> {
  factory _$ScheduleConfigCopyWith(_ScheduleConfig value, $Res Function(_ScheduleConfig) _then) = __$ScheduleConfigCopyWithImpl;
@override @useResult
$Res call({
 Map<DateType, ScheduleRuleSet> ruleSets, HolidayTemplates holidayTemplates, List<DateRange> customRanges
});


@override $HolidayTemplatesCopyWith<$Res> get holidayTemplates;

}
/// @nodoc
class __$ScheduleConfigCopyWithImpl<$Res>
    implements _$ScheduleConfigCopyWith<$Res> {
  __$ScheduleConfigCopyWithImpl(this._self, this._then);

  final _ScheduleConfig _self;
  final $Res Function(_ScheduleConfig) _then;

/// Create a copy of ScheduleConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ruleSets = null,Object? holidayTemplates = null,Object? customRanges = null,}) {
  return _then(_ScheduleConfig(
ruleSets: null == ruleSets ? _self._ruleSets : ruleSets // ignore: cast_nullable_to_non_nullable
as Map<DateType, ScheduleRuleSet>,holidayTemplates: null == holidayTemplates ? _self.holidayTemplates : holidayTemplates // ignore: cast_nullable_to_non_nullable
as HolidayTemplates,customRanges: null == customRanges ? _self._customRanges : customRanges // ignore: cast_nullable_to_non_nullable
as List<DateRange>,
  ));
}

/// Create a copy of ScheduleConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HolidayTemplatesCopyWith<$Res> get holidayTemplates {
  
  return $HolidayTemplatesCopyWith<$Res>(_self.holidayTemplates, (value) {
    return _then(_self.copyWith(holidayTemplates: value));
  });
}
}

// dart format on
