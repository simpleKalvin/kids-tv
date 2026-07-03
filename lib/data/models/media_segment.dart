import 'package:freezed_annotation/freezed_annotation.dart';

part 'media_segment.freezed.dart';
part 'media_segment.g.dart';

/// 播放器编排的最小单元。Controller 只消费此类型，不关心它是广告还是正片。
///
/// AdBreakPlanner/EndScreenResolver 产出此类型；PlaybackController（Phase 3）消费它。
@freezed
abstract class MediaSegment with _$MediaSegment {
  const factory MediaSegment({
    required String assetPath,
    required SegmentKind kind,
    String? episodeId, // kind=episode 时
    String? adCreativeId, // kind=ad 时
    @Default(false) bool isLooping, // kind=endScreen 时循环
  }) = _MediaSegment;

  factory MediaSegment.fromJson(Map<String, dynamic> json) =>
      _$MediaSegmentFromJson(json);
}

/// 片段类型。
enum SegmentKind { episode, ad, endScreen }
