import 'package:freezed_annotation/freezed_annotation.dart';

part 'ad_creative.freezed.dart';
part 'ad_creative.g.dart';

/// 一条广告素材（本地 mp4）。纯数据，无逻辑。
///
/// assetPath 指向 assets/ads/xxx.mp4；durationSeconds 仅为信息字段，
/// 编排不依赖（实际播放时长由播放器返回）。
@freezed
abstract class AdCreative with _$AdCreative {
  const factory AdCreative({
    required String id,
    required String title,
    required String assetPath,
    @Default(0) int durationSeconds,
    @Default(true) bool enabled, // 家长可禁用单条
  }) = _AdCreative;

  factory AdCreative.fromJson(Map<String, dynamic> json) =>
      _$AdCreativeFromJson(json);
}
