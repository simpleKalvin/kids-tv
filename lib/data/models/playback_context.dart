import 'package:freezed_annotation/freezed_annotation.dart';

part 'playback_context.freezed.dart';
part 'playback_context.g.dart';

/// 播放上下文（不可变快照），AdBreakPlanner.checkMidroll 的输入。
///
/// progressFraction 为 0.0-1.0；positionInEpisode 是当前集已播时长。
@freezed
abstract class PlaybackContext with _$PlaybackContext {
  const factory PlaybackContext({
    required String currentEpisodeId,
    required int episodeIndex, // 今日计划的第几集
    required int plannedEpisodeCount, // 今日计划总集数
    required Duration positionInEpisode, // 当前集已播时长
    required double progressFraction, // 0.0-1.0
    required PlaybackPhase phase,
  }) = _PlaybackContext;

  factory PlaybackContext.fromJson(Map<String, dynamic> json) =>
      _$PlaybackContextFromJson(json);
}

/// 播放阶段（与 Phase 3 状态机对应）。
enum PlaybackPhase {
  preroll, // 片头广告阶段
  inEpisode, // 正片播放中（可能触发 midroll）
  betweenEpisodes, // 集间（可能触发 interroll）
  allCompleted, // 计划集数全播完
  postroll, // 片尾循环阶段
}
