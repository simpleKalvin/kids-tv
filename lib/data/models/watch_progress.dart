import 'package:freezed_annotation/freezed_annotation.dart';

part 'watch_progress.freezed.dart';
part 'watch_progress.g.dart';

/// 单集观看进度。
@freezed
abstract class WatchProgress with _$WatchProgress {
  const factory WatchProgress({
    required String episodeId,
    required int positionSeconds,
    DateTime? updatedAt,
    @Default(false) bool completed,
  }) = _WatchProgress;

  factory WatchProgress.fromJson(Map<String, dynamic> json) =>
      _$WatchProgressFromJson(json);
}
