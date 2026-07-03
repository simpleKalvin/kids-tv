// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_segment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MediaSegment _$MediaSegmentFromJson(Map<String, dynamic> json) =>
    _MediaSegment(
      assetPath: json['assetPath'] as String,
      kind: $enumDecode(_$SegmentKindEnumMap, json['kind']),
      episodeId: json['episodeId'] as String?,
      adCreativeId: json['adCreativeId'] as String?,
      isLooping: json['isLooping'] as bool? ?? false,
    );

Map<String, dynamic> _$MediaSegmentToJson(_MediaSegment instance) =>
    <String, dynamic>{
      'assetPath': instance.assetPath,
      'kind': _$SegmentKindEnumMap[instance.kind]!,
      'episodeId': instance.episodeId,
      'adCreativeId': instance.adCreativeId,
      'isLooping': instance.isLooping,
    };

const _$SegmentKindEnumMap = {
  SegmentKind.episode: 'episode',
  SegmentKind.ad: 'ad',
  SegmentKind.endScreen: 'endScreen',
};
