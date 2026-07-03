import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/ad/ad_break_planner.dart';
import 'package:kids_tv/data/ad/ad_repository.dart';
import 'package:kids_tv/data/ad/end_screen_resolver.dart';
import 'package:kids_tv/data/models/ad_break_type.dart';
import 'package:kids_tv/data/models/ad_collection.dart';
import 'package:kids_tv/data/models/ad_creative.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/media_segment.dart';
import 'package:kids_tv/data/models/playback_context.dart';
import 'package:kids_tv/data/models/schedule_rule_set.dart';

void main() {
  group('编排层集成', () {
    /// 构造完整仓库：3 条素材 + 2 个集合（preroll/interroll 共用 col_main，postroll 用 col_end）。
    InMemoryAdRepository buildRepo() => InMemoryAdRepository(
          creatives: const [
            AdCreative(id: 'm1', title: 'M1', assetPath: 'ad/m1.mp4'),
            AdCreative(id: 'm2', title: 'M2', assetPath: 'ad/m2.mp4'),
            AdCreative(id: 'e1', title: 'E1', assetPath: 'ad/e1.mp4'),
          ],
          collections: const [
            AdCollection(id: 'col_main', name: '主广告', creativeIds: ['m1', 'm2']),
            AdCollection(id: 'col_end', name: '片尾', creativeIds: ['e1']),
          ],
        );

    test('完整规则集：preroll + midroll + interroll + postroll 协同', () {
      final repo = buildRepo();
      final planner = DefaultAdBreakPlanner(adRepository: repo);
      final resolver = EndScreenResolver(adRepository: repo);

      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.preroll: AdBreakRule(
            type: AdBreakType.preroll,
            enabled: true,
            collectionId: 'col_main',
            count: 2,
          ),
          AdBreakType.midroll: AdBreakRule(
            type: AdBreakType.midroll,
            enabled: true,
            collectionId: 'col_main',
            count: 1,
            progressPercent: 50,
          ),
          AdBreakType.interroll: AdBreakRule(
            type: AdBreakType.interroll,
            enabled: true,
            collectionId: 'col_main',
            count: 1,
          ),
          AdBreakType.postroll: AdBreakRule(
            type: AdBreakType.postroll,
            enabled: true,
            collectionId: 'col_end',
          ),
        },
      );

      // 片头：2 条
      expect(planner.planPreroll(rule).length, 2);
      // 片中：到 50% 触发 1 条
      const midCtx = PlaybackContext(
        currentEpisodeId: 'ep1',
        episodeIndex: 0,
        plannedEpisodeCount: 3,
        positionInEpisode: Duration(minutes: 5),
        progressFraction: 0.5,
        phase: PlaybackPhase.inEpisode,
      );
      expect(planner.checkMidroll(midCtx, rule).length, 1);
      // 集间：1 条
      expect(planner.planInterroll(rule).length, 1);
      // 片尾：用 col_end 广告（1 条）
      final endSegs = resolver.resolve(rule);
      expect(endSegs.length, 1);
      expect(endSegs.single.kind, SegmentKind.ad);
      expect(endSegs.single.adCreativeId, 'e1');
    });

    test('postroll 无配置 → 花屏兜底（与 planner 协同）', () {
      final repo = buildRepo();
      final resolver = EndScreenResolver(adRepository: repo);
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.preroll: AdBreakRule(
            type: AdBreakType.preroll,
            enabled: true,
            collectionId: 'col_main',
            count: 1,
          ),
          // 无 postroll
        },
      );
      // 片头正常返回广告
      expect(
        DefaultAdBreakPlanner(adRepository: repo).planPreroll(rule).single.kind,
        SegmentKind.ad,
      );
      // 片尾花屏
      final endSegs = resolver.resolve(rule);
      expect(endSegs.single.kind, SegmentKind.endScreen);
      expect(endSegs.single.isLooping, true);
    });

    test('空规则集：所有插入点返回空，片尾花屏', () {
      final repo = buildRepo();
      final planner = DefaultAdBreakPlanner(adRepository: repo);
      final resolver = EndScreenResolver(adRepository: repo);
      const rule = ScheduleRuleSet(dateType: DateType.weekday);

      expect(planner.planPreroll(rule), isEmpty);
      expect(planner.planInterroll(rule), isEmpty);
      const ctx = PlaybackContext(
        currentEpisodeId: 'ep1',
        episodeIndex: 0,
        plannedEpisodeCount: 1,
        positionInEpisode: Duration.zero,
        progressFraction: 0.5,
        phase: PlaybackPhase.inEpisode,
      );
      expect(planner.checkMidroll(ctx, rule), isEmpty);
      expect(resolver.resolve(rule).single.kind, SegmentKind.endScreen);
    });
  });
}
