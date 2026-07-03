// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ad_creative.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AdCreative _$AdCreativeFromJson(Map<String, dynamic> json) => _AdCreative(
  id: json['id'] as String,
  title: json['title'] as String,
  assetPath: json['assetPath'] as String,
  durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
  enabled: json['enabled'] as bool? ?? true,
);

Map<String, dynamic> _$AdCreativeToJson(_AdCreative instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'assetPath': instance.assetPath,
      'durationSeconds': instance.durationSeconds,
      'enabled': instance.enabled,
    };
