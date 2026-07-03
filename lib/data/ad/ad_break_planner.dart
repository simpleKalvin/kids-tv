import '../models/ad_break_type.dart';
import '../models/ad_creative.dart';
import '../models/media_segment.dart';
import '../models/playback_context.dart';
import '../models/schedule_rule_set.dart';
import 'ad_repository.dart';

/// 广告编排策略。纯函数，输入规则+上下文，输出 [MediaSegment] 列表。
///
/// 4 个插入点对应方法；新增插入点 = 加方法（OCP）。
/// postroll 由 [EndScreenResolver] 处理，不在本接口。
abstract class AdBreakPlanner {
  /// 片头：开播前插入的广告序列。
  List<MediaSegment> planPreroll(ScheduleRuleSet rule);

  /// 片中：根据播放上下文判断是否触发，返回要插入的广告序列。
  List<MediaSegment> checkMidroll(PlaybackContext ctx, ScheduleRuleSet rule);

  /// 集间：两集之间插入的广告序列。
  List<MediaSegment> planInterroll(ScheduleRuleSet rule);
}

/// 默认实现：通过 [AdRepository] 取素材，按 [AdBreakRule] 配置产出片段。
class DefaultAdBreakPlanner implements AdBreakPlanner {
  /// 构造。
  const DefaultAdBreakPlanner({required this.adRepository});

  final AdRepository adRepository;

  @override
  List<MediaSegment> planPreroll(ScheduleRuleSet rule) {
    final r = rule.adRules[AdBreakType.preroll];
    return _planAdBreak(r);
  }

  @override
  List<MediaSegment> planInterroll(ScheduleRuleSet rule) {
    final r = rule.adRules[AdBreakType.interroll];
    return _planAdBreak(r);
  }

  @override
  List<MediaSegment> checkMidroll(PlaybackContext ctx, ScheduleRuleSet rule) {
    // 仅正片阶段触发
    if (ctx.phase != PlaybackPhase.inEpisode) return <MediaSegment>[];
    final r = rule.adRules[AdBreakType.midroll];
    if (r == null || !r.enabled) return <MediaSegment>[];
    if (!_shouldTriggerMidroll(ctx, r)) return <MediaSegment>[];

    // 触发后按 count 取素材（loop 同 preroll 语义）
    final creatives = adRepository.pick(r.collectionId ?? '', r.count, r.loopEnabled);
    return creatives.map(_toAdSegment).toList();
  }

  /// 公共：按规则取素材并转片段（preroll/interroll 共用）。
  List<MediaSegment> _planAdBreak(AdBreakRule? r) {
    if (r == null || !r.enabled) return <MediaSegment>[];
    final creatives = adRepository.pick(r.collectionId ?? '', r.count, r.loopEnabled);
    return creatives.map(_toAdSegment).toList();
  }

  /// 判断 midroll 是否该触发（百分比优先于周期）。
  bool _shouldTriggerMidroll(PlaybackContext ctx, AdBreakRule r) {
    // 百分比优先
    if (r.progressPercent > 0) {
      return ctx.progressFraction >= (r.progressPercent / 100);
    }
    // 其次周期
    if (r.intervalMinutes > 0) {
      return ctx.positionInEpisode.inMinutes >= r.intervalMinutes &&
          ctx.positionInEpisode.inMinutes % r.intervalMinutes == 0;
    }
    return false;
  }

  /// 素材转广告片段。
  static MediaSegment _toAdSegment(AdCreative creative) => MediaSegment(
        assetPath: creative.assetPath,
        kind: SegmentKind.ad,
        adCreativeId: creative.id,
      );
}
