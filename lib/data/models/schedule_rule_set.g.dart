// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_rule_set.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ScheduleRuleSet _$ScheduleRuleSetFromJson(Map<String, dynamic> json) =>
    _ScheduleRuleSet(
      dateType: $enumDecode(_$DateTypeEnumMap, json['dateType']),
      dailyShowPlan:
          (json['dailyShowPlan'] as List<dynamic>?)
              ?.map((e) => ShowPlan.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ShowPlan>[],
      dailyLimitMinutes: (json['dailyLimitMinutes'] as num?)?.toInt() ?? 0,
      adRules:
          (json['adRules'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(
              $enumDecode(_$AdBreakTypeEnumMap, k),
              AdBreakRule.fromJson(e as Map<String, dynamic>),
            ),
          ) ??
          const <AdBreakType, AdBreakRule>{},
    );

Map<String, dynamic> _$ScheduleRuleSetToJson(_ScheduleRuleSet instance) =>
    <String, dynamic>{
      'dateType': _$DateTypeEnumMap[instance.dateType]!,
      'dailyShowPlan': instance.dailyShowPlan.map((e) => e.toJson()).toList(),
      'dailyLimitMinutes': instance.dailyLimitMinutes,
      'adRules': instance.adRules.map(
        (k, e) => MapEntry(_$AdBreakTypeEnumMap[k]!, e.toJson()),
      ),
    };

const _$DateTypeEnumMap = {
  DateType.weekday: 'weekday',
  DateType.weekend: 'weekend',
  DateType.summerHoliday: 'summerHoliday',
  DateType.winterHoliday: 'winterHoliday',
  DateType.publicHoliday: 'publicHoliday',
  DateType.customRange: 'customRange',
};

const _$AdBreakTypeEnumMap = {
  AdBreakType.preroll: 'preroll',
  AdBreakType.midroll: 'midroll',
  AdBreakType.interroll: 'interroll',
  AdBreakType.postroll: 'postroll',
};
