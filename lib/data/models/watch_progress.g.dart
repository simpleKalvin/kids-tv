// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'watch_progress.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WatchProgress _$WatchProgressFromJson(Map<String, dynamic> json) =>
    _WatchProgress(
      episodeId: json['episodeId'] as String,
      positionSeconds: (json['positionSeconds'] as num).toInt(),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      completed: json['completed'] as bool? ?? false,
    );

Map<String, dynamic> _$WatchProgressToJson(_WatchProgress instance) =>
    <String, dynamic>{
      'episodeId': instance.episodeId,
      'positionSeconds': instance.positionSeconds,
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'completed': instance.completed,
    };
