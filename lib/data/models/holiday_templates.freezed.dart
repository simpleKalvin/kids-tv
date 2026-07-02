// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'holiday_templates.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HolidayTemplate {

 DateType get type; String get name; RecurrenceKind get kind; String? get start;// "MM-DD"（annualRange 用）
 String? get end;// "MM-DD"（annualRange 用）
 List<String> get dates;
/// Create a copy of HolidayTemplate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HolidayTemplateCopyWith<HolidayTemplate> get copyWith => _$HolidayTemplateCopyWithImpl<HolidayTemplate>(this as HolidayTemplate, _$identity);

  /// Serializes this HolidayTemplate to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HolidayTemplate&&(identical(other.type, type) || other.type == type)&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&const DeepCollectionEquality().equals(other.dates, dates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,name,kind,start,end,const DeepCollectionEquality().hash(dates));

@override
String toString() {
  return 'HolidayTemplate(type: $type, name: $name, kind: $kind, start: $start, end: $end, dates: $dates)';
}


}

/// @nodoc
abstract mixin class $HolidayTemplateCopyWith<$Res>  {
  factory $HolidayTemplateCopyWith(HolidayTemplate value, $Res Function(HolidayTemplate) _then) = _$HolidayTemplateCopyWithImpl;
@useResult
$Res call({
 DateType type, String name, RecurrenceKind kind, String? start, String? end, List<String> dates
});




}
/// @nodoc
class _$HolidayTemplateCopyWithImpl<$Res>
    implements $HolidayTemplateCopyWith<$Res> {
  _$HolidayTemplateCopyWithImpl(this._self, this._then);

  final HolidayTemplate _self;
  final $Res Function(HolidayTemplate) _then;

/// Create a copy of HolidayTemplate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? name = null,Object? kind = null,Object? start = freezed,Object? end = freezed,Object? dates = null,}) {
  return _then(_self.copyWith(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DateType,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RecurrenceKind,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String?,end: freezed == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String?,dates: null == dates ? _self.dates : dates // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [HolidayTemplate].
extension HolidayTemplatePatterns on HolidayTemplate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HolidayTemplate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HolidayTemplate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HolidayTemplate value)  $default,){
final _that = this;
switch (_that) {
case _HolidayTemplate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HolidayTemplate value)?  $default,){
final _that = this;
switch (_that) {
case _HolidayTemplate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateType type,  String name,  RecurrenceKind kind,  String? start,  String? end,  List<String> dates)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HolidayTemplate() when $default != null:
return $default(_that.type,_that.name,_that.kind,_that.start,_that.end,_that.dates);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateType type,  String name,  RecurrenceKind kind,  String? start,  String? end,  List<String> dates)  $default,) {final _that = this;
switch (_that) {
case _HolidayTemplate():
return $default(_that.type,_that.name,_that.kind,_that.start,_that.end,_that.dates);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateType type,  String name,  RecurrenceKind kind,  String? start,  String? end,  List<String> dates)?  $default,) {final _that = this;
switch (_that) {
case _HolidayTemplate() when $default != null:
return $default(_that.type,_that.name,_that.kind,_that.start,_that.end,_that.dates);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HolidayTemplate implements HolidayTemplate {
  const _HolidayTemplate({required this.type, required this.name, required this.kind, this.start, this.end, final  List<String> dates = const <String>[]}): _dates = dates;
  factory _HolidayTemplate.fromJson(Map<String, dynamic> json) => _$HolidayTemplateFromJson(json);

@override final  DateType type;
@override final  String name;
@override final  RecurrenceKind kind;
@override final  String? start;
// "MM-DD"（annualRange 用）
@override final  String? end;
// "MM-DD"（annualRange 用）
 final  List<String> _dates;
// "MM-DD"（annualRange 用）
@override@JsonKey() List<String> get dates {
  if (_dates is EqualUnmodifiableListView) return _dates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dates);
}


/// Create a copy of HolidayTemplate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HolidayTemplateCopyWith<_HolidayTemplate> get copyWith => __$HolidayTemplateCopyWithImpl<_HolidayTemplate>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HolidayTemplateToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HolidayTemplate&&(identical(other.type, type) || other.type == type)&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&const DeepCollectionEquality().equals(other._dates, _dates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,name,kind,start,end,const DeepCollectionEquality().hash(_dates));

@override
String toString() {
  return 'HolidayTemplate(type: $type, name: $name, kind: $kind, start: $start, end: $end, dates: $dates)';
}


}

/// @nodoc
abstract mixin class _$HolidayTemplateCopyWith<$Res> implements $HolidayTemplateCopyWith<$Res> {
  factory _$HolidayTemplateCopyWith(_HolidayTemplate value, $Res Function(_HolidayTemplate) _then) = __$HolidayTemplateCopyWithImpl;
@override @useResult
$Res call({
 DateType type, String name, RecurrenceKind kind, String? start, String? end, List<String> dates
});




}
/// @nodoc
class __$HolidayTemplateCopyWithImpl<$Res>
    implements _$HolidayTemplateCopyWith<$Res> {
  __$HolidayTemplateCopyWithImpl(this._self, this._then);

  final _HolidayTemplate _self;
  final $Res Function(_HolidayTemplate) _then;

/// Create a copy of HolidayTemplate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? name = null,Object? kind = null,Object? start = freezed,Object? end = freezed,Object? dates = null,}) {
  return _then(_HolidayTemplate(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DateType,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RecurrenceKind,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String?,end: freezed == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String?,dates: null == dates ? _self._dates : dates // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$HolidayTemplates {

 List<HolidayTemplate> get templates;
/// Create a copy of HolidayTemplates
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HolidayTemplatesCopyWith<HolidayTemplates> get copyWith => _$HolidayTemplatesCopyWithImpl<HolidayTemplates>(this as HolidayTemplates, _$identity);

  /// Serializes this HolidayTemplates to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HolidayTemplates&&const DeepCollectionEquality().equals(other.templates, templates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(templates));

@override
String toString() {
  return 'HolidayTemplates(templates: $templates)';
}


}

/// @nodoc
abstract mixin class $HolidayTemplatesCopyWith<$Res>  {
  factory $HolidayTemplatesCopyWith(HolidayTemplates value, $Res Function(HolidayTemplates) _then) = _$HolidayTemplatesCopyWithImpl;
@useResult
$Res call({
 List<HolidayTemplate> templates
});




}
/// @nodoc
class _$HolidayTemplatesCopyWithImpl<$Res>
    implements $HolidayTemplatesCopyWith<$Res> {
  _$HolidayTemplatesCopyWithImpl(this._self, this._then);

  final HolidayTemplates _self;
  final $Res Function(HolidayTemplates) _then;

/// Create a copy of HolidayTemplates
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? templates = null,}) {
  return _then(_self.copyWith(
templates: null == templates ? _self.templates : templates // ignore: cast_nullable_to_non_nullable
as List<HolidayTemplate>,
  ));
}

}


/// Adds pattern-matching-related methods to [HolidayTemplates].
extension HolidayTemplatesPatterns on HolidayTemplates {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HolidayTemplates value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HolidayTemplates() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HolidayTemplates value)  $default,){
final _that = this;
switch (_that) {
case _HolidayTemplates():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HolidayTemplates value)?  $default,){
final _that = this;
switch (_that) {
case _HolidayTemplates() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<HolidayTemplate> templates)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HolidayTemplates() when $default != null:
return $default(_that.templates);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<HolidayTemplate> templates)  $default,) {final _that = this;
switch (_that) {
case _HolidayTemplates():
return $default(_that.templates);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<HolidayTemplate> templates)?  $default,) {final _that = this;
switch (_that) {
case _HolidayTemplates() when $default != null:
return $default(_that.templates);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HolidayTemplates implements HolidayTemplates {
  const _HolidayTemplates({final  List<HolidayTemplate> templates = const <HolidayTemplate>[]}): _templates = templates;
  factory _HolidayTemplates.fromJson(Map<String, dynamic> json) => _$HolidayTemplatesFromJson(json);

 final  List<HolidayTemplate> _templates;
@override@JsonKey() List<HolidayTemplate> get templates {
  if (_templates is EqualUnmodifiableListView) return _templates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_templates);
}


/// Create a copy of HolidayTemplates
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HolidayTemplatesCopyWith<_HolidayTemplates> get copyWith => __$HolidayTemplatesCopyWithImpl<_HolidayTemplates>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HolidayTemplatesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HolidayTemplates&&const DeepCollectionEquality().equals(other._templates, _templates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_templates));

@override
String toString() {
  return 'HolidayTemplates(templates: $templates)';
}


}

/// @nodoc
abstract mixin class _$HolidayTemplatesCopyWith<$Res> implements $HolidayTemplatesCopyWith<$Res> {
  factory _$HolidayTemplatesCopyWith(_HolidayTemplates value, $Res Function(_HolidayTemplates) _then) = __$HolidayTemplatesCopyWithImpl;
@override @useResult
$Res call({
 List<HolidayTemplate> templates
});




}
/// @nodoc
class __$HolidayTemplatesCopyWithImpl<$Res>
    implements _$HolidayTemplatesCopyWith<$Res> {
  __$HolidayTemplatesCopyWithImpl(this._self, this._then);

  final _HolidayTemplates _self;
  final $Res Function(_HolidayTemplates) _then;

/// Create a copy of HolidayTemplates
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? templates = null,}) {
  return _then(_HolidayTemplates(
templates: null == templates ? _self._templates : templates // ignore: cast_nullable_to_non_nullable
as List<HolidayTemplate>,
  ));
}


}

// dart format on
