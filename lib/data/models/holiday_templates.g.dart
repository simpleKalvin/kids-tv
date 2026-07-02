// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_templates.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HolidayTemplate _$HolidayTemplateFromJson(Map<String, dynamic> json) =>
    _HolidayTemplate(
      type: $enumDecode(_$DateTypeEnumMap, json['type']),
      name: json['name'] as String,
      kind: $enumDecode(_$RecurrenceKindEnumMap, json['kind']),
      start: json['start'] as String?,
      end: json['end'] as String?,
      dates:
          (json['dates'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const <String>[],
    );

Map<String, dynamic> _$HolidayTemplateToJson(_HolidayTemplate instance) =>
    <String, dynamic>{
      'type': _$DateTypeEnumMap[instance.type]!,
      'name': instance.name,
      'kind': _$RecurrenceKindEnumMap[instance.kind]!,
      'start': instance.start,
      'end': instance.end,
      'dates': instance.dates,
    };

const _$DateTypeEnumMap = {
  DateType.weekday: 'weekday',
  DateType.weekend: 'weekend',
  DateType.summerHoliday: 'summerHoliday',
  DateType.winterHoliday: 'winterHoliday',
  DateType.publicHoliday: 'publicHoliday',
  DateType.customRange: 'customRange',
};

const _$RecurrenceKindEnumMap = {
  RecurrenceKind.weekdayRule: 'weekdayRule',
  RecurrenceKind.annualRange: 'annualRange',
  RecurrenceKind.fixedDates: 'fixedDates',
  RecurrenceKind.fixedRange: 'fixedRange',
};

_HolidayTemplates _$HolidayTemplatesFromJson(Map<String, dynamic> json) =>
    _HolidayTemplates(
      templates:
          (json['templates'] as List<dynamic>?)
              ?.map((e) => HolidayTemplate.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <HolidayTemplate>[],
    );

Map<String, dynamic> _$HolidayTemplatesToJson(_HolidayTemplates instance) =>
    <String, dynamic>{
      'templates': instance.templates.map((e) => e.toJson()).toList(),
    };
