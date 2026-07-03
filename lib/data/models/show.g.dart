// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'show.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ShowAttributes _$ShowAttributesFromJson(Map<String, dynamic> json) =>
    _ShowAttributes(
      skippableIntro: json['skippableIntro'] as bool? ?? true,
      adsEnabled: json['adsEnabled'] as bool? ?? false,
    );

Map<String, dynamic> _$ShowAttributesToJson(_ShowAttributes instance) =>
    <String, dynamic>{
      'skippableIntro': instance.skippableIntro,
      'adsEnabled': instance.adsEnabled,
    };

_Show _$ShowFromJson(Map<String, dynamic> json) => _Show(
  id: json['id'] as String,
  title: json['title'] as String,
  cover: json['cover'] as String,
  ageRange: json['ageRange'] as String,
  attributes: json['attributes'] == null
      ? const ShowAttributes()
      : ShowAttributes.fromJson(json['attributes'] as Map<String, dynamic>),
  episodes:
      (json['episodes'] as List<dynamic>?)
          ?.map((e) => Episode.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Episode>[],
);

Map<String, dynamic> _$ShowToJson(_Show instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'cover': instance.cover,
  'ageRange': instance.ageRange,
  'attributes': instance.attributes.toJson(),
  'episodes': instance.episodes.map((e) => e.toJson()).toList(),
};
