// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ad_break_type.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AdBreakRule _$AdBreakRuleFromJson(Map<String, dynamic> json) => _AdBreakRule(
  type: $enumDecode(_$AdBreakTypeEnumMap, json['type']),
  enabled: json['enabled'] as bool? ?? false,
  collectionId: json['collectionId'] as String?,
  count: (json['count'] as num?)?.toInt() ?? 1,
  intervalMinutes: (json['intervalMinutes'] as num?)?.toInt() ?? 0,
  progressPercent: (json['progressPercent'] as num?)?.toInt() ?? 0,
  loopEnabled: json['loopEnabled'] as bool? ?? false,
  loopIntervalMinutes: (json['loopIntervalMinutes'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$AdBreakRuleToJson(_AdBreakRule instance) =>
    <String, dynamic>{
      'type': _$AdBreakTypeEnumMap[instance.type]!,
      'enabled': instance.enabled,
      'collectionId': instance.collectionId,
      'count': instance.count,
      'intervalMinutes': instance.intervalMinutes,
      'progressPercent': instance.progressPercent,
      'loopEnabled': instance.loopEnabled,
      'loopIntervalMinutes': instance.loopIntervalMinutes,
    };

const _$AdBreakTypeEnumMap = {
  AdBreakType.preroll: 'preroll',
  AdBreakType.midroll: 'midroll',
  AdBreakType.interroll: 'interroll',
  AdBreakType.postroll: 'postroll',
};
