// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'show_plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ShowPlan _$ShowPlanFromJson(Map<String, dynamic> json) => _ShowPlan(
  showId: json['showId'] as String,
  episodeCount: (json['episodeCount'] as num).toInt(),
  episodeIds:
      (json['episodeIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  mode:
      $enumDecodeNullable(_$ScheduleModeEnumMap, json['mode']) ??
      ScheduleMode.daily,
  startMinutes: (json['startMinutes'] as num?)?.toInt() ?? 0,
  endMinutes: (json['endMinutes'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$ShowPlanToJson(_ShowPlan instance) => <String, dynamic>{
  'showId': instance.showId,
  'episodeCount': instance.episodeCount,
  'episodeIds': instance.episodeIds,
  'mode': _$ScheduleModeEnumMap[instance.mode]!,
  'startMinutes': instance.startMinutes,
  'endMinutes': instance.endMinutes,
};

const _$ScheduleModeEnumMap = {
  ScheduleMode.strict: 'strict',
  ScheduleMode.daily: 'daily',
  ScheduleMode.hybrid: 'hybrid',
};
