// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ScheduleConfig _$ScheduleConfigFromJson(Map<String, dynamic> json) =>
    _ScheduleConfig(
      ruleSets:
          (json['ruleSets'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(
              $enumDecode(_$DateTypeEnumMap, k),
              ScheduleRuleSet.fromJson(e as Map<String, dynamic>),
            ),
          ) ??
          const <DateType, ScheduleRuleSet>{},
      holidayTemplates: json['holidayTemplates'] == null
          ? const HolidayTemplates()
          : HolidayTemplates.fromJson(
              json['holidayTemplates'] as Map<String, dynamic>,
            ),
      customRanges:
          (json['customRanges'] as List<dynamic>?)
              ?.map((e) => DateRange.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <DateRange>[],
    );

Map<String, dynamic> _$ScheduleConfigToJson(_ScheduleConfig instance) =>
    <String, dynamic>{
      'ruleSets': instance.ruleSets.map(
        (k, e) => MapEntry(_$DateTypeEnumMap[k]!, e.toJson()),
      ),
      'holidayTemplates': instance.holidayTemplates.toJson(),
      'customRanges': instance.customRanges.map((e) => e.toJson()).toList(),
    };

const _$DateTypeEnumMap = {
  DateType.weekday: 'weekday',
  DateType.weekend: 'weekend',
  DateType.summerHoliday: 'summerHoliday',
  DateType.winterHoliday: 'winterHoliday',
  DateType.publicHoliday: 'publicHoliday',
  DateType.customRange: 'customRange',
};
