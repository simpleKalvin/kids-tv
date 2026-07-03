// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'episode.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Episode _$EpisodeFromJson(Map<String, dynamic> json) => _Episode(
  id: json['id'] as String,
  showId: json['showId'] as String,
  index: (json['index'] as num).toInt(),
  title: json['title'] as String,
  assetPath: json['assetPath'] as String,
  durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$EpisodeToJson(_Episode instance) => <String, dynamic>{
  'id': instance.id,
  'showId': instance.showId,
  'index': instance.index,
  'title': instance.title,
  'assetPath': instance.assetPath,
  'durationSeconds': instance.durationSeconds,
};
