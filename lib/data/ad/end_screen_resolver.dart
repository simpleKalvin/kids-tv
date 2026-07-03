import '../models/ad_break_type.dart';
import '../models/media_segment.dart';
import '../models/schedule_rule_set.dart';
import 'ad_repository.dart';

/// 片尾循环源解析。有 postroll 广告配置 → 用广告；否则内置花屏动画兜底。
///
/// 花屏兜底为 [assets/videos/snow_fallback.mp4]，循环播放（家长关闭才停）。
class EndScreenResolver {
  /// 构造。
  const EndScreenResolver({required this.adRepository});

  final AdRepository adRepository;

  /// 花屏兜底 asset 路径。
  static const String fallbackAsset = 'assets/videos/snow_fallback.mp4';

  /// 解析片尾循环源。
  ///
  /// - postroll enabled + collectionId 非空 + 集合有素材 → 返回广告片段列表
  /// - 否则 → 返回花屏兜底单片段（isLooping=true）
  List<MediaSegment> resolve(ScheduleRuleSet rule) {
    final r = rule.adRules[AdBreakType.postroll];
    if (r != null && r.enabled && r.collectionId != null) {
      final creatives = adRepository.getByCollection(r.collectionId!);
      if (creatives.isNotEmpty) {
        return creatives
            .map((c) => MediaSegment(
                  assetPath: c.assetPath,
                  kind: SegmentKind.ad,
                  adCreativeId: c.id,
                ))
            .toList();
      }
    }
    return const [
      MediaSegment(
        assetPath: fallbackAsset,
        kind: SegmentKind.endScreen,
        isLooping: true,
      ),
    ];
  }
}
