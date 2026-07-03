import 'package:freezed_annotation/freezed_annotation.dart';

part 'episode.freezed.dart';
part 'episode.g.dart';

/// 单集视频。
@freezed
abstract class Episode with _$Episode {
  const factory Episode({
    required String id,
    required String showId,
    required int index,
    required String title,
    required String assetPath,
    @Default(0) int durationSeconds,
  }) = _Episode;

  factory Episode.fromJson(Map<String, dynamic> json) =>
      _$EpisodeFromJson(json);
}
