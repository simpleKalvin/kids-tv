// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playback_context.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PlaybackContext _$PlaybackContextFromJson(Map<String, dynamic> json) =>
    _PlaybackContext(
      currentEpisodeId: json['currentEpisodeId'] as String,
      episodeIndex: (json['episodeIndex'] as num).toInt(),
      plannedEpisodeCount: (json['plannedEpisodeCount'] as num).toInt(),
      positionInEpisode: Duration(
        microseconds: (json['positionInEpisode'] as num).toInt(),
      ),
      progressFraction: (json['progressFraction'] as num).toDouble(),
      phase: $enumDecode(_$PlaybackPhaseEnumMap, json['phase']),
    );

Map<String, dynamic> _$PlaybackContextToJson(_PlaybackContext instance) =>
    <String, dynamic>{
      'currentEpisodeId': instance.currentEpisodeId,
      'episodeIndex': instance.episodeIndex,
      'plannedEpisodeCount': instance.plannedEpisodeCount,
      'positionInEpisode': instance.positionInEpisode.inMicroseconds,
      'progressFraction': instance.progressFraction,
      'phase': _$PlaybackPhaseEnumMap[instance.phase]!,
    };

const _$PlaybackPhaseEnumMap = {
  PlaybackPhase.preroll: 'preroll',
  PlaybackPhase.inEpisode: 'inEpisode',
  PlaybackPhase.betweenEpisodes: 'betweenEpisodes',
  PlaybackPhase.allCompleted: 'allCompleted',
  PlaybackPhase.postroll: 'postroll',
};
