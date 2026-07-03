import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/ad/ad_break_planner.dart';
import 'package:kids_tv/data/ad/ad_repository.dart';
import 'package:kids_tv/data/models/ad_break_type.dart';
import 'package:kids_tv/data/models/ad_collection.dart';
import 'package:kids_tv/data/models/ad_creative.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/media_segment.dart';
import 'package:kids_tv/data/models/playback_context.dart';
import 'package:kids_tv/data/models/schedule_rule_set.dart';

void main() {
  /// 构造含 3 条启用素材的集合 col_preroll 的 planner。
  DefaultAdBreakPlanner buildPlanner() {
    final repo = InMemoryAdRepository(
      creatives: const [
        AdCreative(id: 'p1', title: 'P1', assetPath: 'ad/p1.mp4'),
        AdCreative(id: 'p2', title: 'P2', assetPath: 'ad/p2.mp4'),
        AdCreative(id: 'p3', title: 'P3', assetPath: 'ad/p3.mp4'),
      ],
      collections: const [
        AdCollection(id: 'col_preroll', name: '片头', creativeIds: ['p1', 'p2', 'p3']),
      ],
    );
    return DefaultAdBreakPlanner(adRepository: repo);
  }

  group('planPreroll', () {
    test('enabled + count=2 返回 2 条广告片段', () {
      final planner = buildPlanner();
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.preroll: AdBreakRule(
            type: AdBreakType.preroll,
            enabled: true,
            collectionId: 'col_preroll',
            count: 2,
          ),
        },
      );
      final segs = planner.planPreroll(rule);
      expect(segs.length, 2);
      expect(segs.every((s) => s.kind == SegmentKind.ad), true);
      expect(segs.map((s) => s.adCreativeId), ['p1', 'p2']);
    });

    test('disabled 返回空', () {
      final planner = buildPlanner();
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.preroll: AdBreakRule(
            type: AdBreakType.preroll,
            enabled: false,
            collectionId: 'col_preroll',
            count: 2,
          ),
        },
      );
      expect(planner.planPreroll(rule), isEmpty);
    });

    test('无 preroll 规则返回空', () {
      final planner = buildPlanner();
      const rule = ScheduleRuleSet(dateType: DateType.weekday);
      expect(planner.planPreroll(rule), isEmpty);
    });

    test('loopEnabled=true 时循环取满 count', () {
      final planner = buildPlanner();
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.preroll: AdBreakRule(
            type: AdBreakType.preroll,
            enabled: true,
            collectionId: 'col_preroll',
            count: 5,
            loopEnabled: true,
          ),
        },
      );
      final segs = planner.planPreroll(rule);
      // 集合 3 条，要 5 条 loop=true → [p1,p2,p3,p1,p2]
      expect(segs.length, 5);
      expect(segs.map((s) => s.adCreativeId), ['p1', 'p2', 'p3', 'p1', 'p2']);
    });

    test('loopEnabled=false 不足时只返回已有的', () {
      final planner = buildPlanner();
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.preroll: AdBreakRule(
            type: AdBreakType.preroll,
            enabled: true,
            collectionId: 'col_preroll',
            count: 10,
            loopEnabled: false,
          ),
        },
      );
      expect(planner.planPreroll(rule).length, 3);
    });
  });

  group('planInterroll', () {
    test('enabled + count=3 返回 3 条', () {
      final planner = buildPlanner();
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.interroll: AdBreakRule(
            type: AdBreakType.interroll,
            enabled: true,
            collectionId: 'col_preroll',
            count: 3,
          ),
        },
      );
      final segs = planner.planInterroll(rule);
      expect(segs.length, 3);
      expect(segs.every((s) => s.kind == SegmentKind.ad), true);
    });

    test('disabled 返回空', () {
      final planner = buildPlanner();
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.interroll: AdBreakRule(
            type: AdBreakType.interroll,
            enabled: false,
            collectionId: 'col_preroll',
            count: 2,
          ),
        },
      );
      expect(planner.planInterroll(rule), isEmpty);
    });
  });

  group('checkMidroll', () {
    test('progressPercent=50 到 50% 触发，count=1 返回 1 条', () {
      final planner = buildPlanner();
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.midroll: AdBreakRule(
            type: AdBreakType.midroll,
            enabled: true,
            collectionId: 'col_preroll',
            count: 1,
            progressPercent: 50,
          ),
        },
      );
      const ctx = PlaybackContext(
        currentEpisodeId: 'ep1',
        episodeIndex: 0,
        plannedEpisodeCount: 2,
        positionInEpisode: Duration(minutes: 5),
        progressFraction: 0.5,
        phase: PlaybackPhase.inEpisode,
      );
      expect(planner.checkMidroll(ctx, rule).length, 1);
    });

    test('progressPercent=50 但未到阈值（40%）返回空', () {
      final planner = buildPlanner();
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.midroll: AdBreakRule(
            type: AdBreakType.midroll,
            enabled: true,
            collectionId: 'col_preroll',
            count: 1,
            progressPercent: 50,
          ),
        },
      );
      const ctx = PlaybackContext(
        currentEpisodeId: 'ep1',
        episodeIndex: 0,
        plannedEpisodeCount: 2,
        positionInEpisode: Duration(minutes: 4),
        progressFraction: 0.4,
        phase: PlaybackPhase.inEpisode,
      );
      expect(planner.checkMidroll(ctx, rule), isEmpty);
    });

    test('intervalMinutes=5 与 progressPercent=50 同时配置时以百分比优先', () {
      final planner = buildPlanner();
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.midroll: AdBreakRule(
            type: AdBreakType.midroll,
            enabled: true,
            collectionId: 'col_preroll',
            count: 1,
            intervalMinutes: 5,
            progressPercent: 80, // 百分比优先
          ),
        },
      );
      // 进度 50%，按 intervalMinutes(5分钟) 应触发，但百分比 80% 未到 → 不触发
      const ctx = PlaybackContext(
        currentEpisodeId: 'ep1',
        episodeIndex: 0,
        plannedEpisodeCount: 2,
        positionInEpisode: Duration(minutes: 5),
        progressFraction: 0.5,
        phase: PlaybackPhase.inEpisode,
      );
      expect(planner.checkMidroll(ctx, rule), isEmpty);
    });

    test('仅 intervalMinutes=10，到 10 分钟触发', () {
      final planner = buildPlanner();
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.midroll: AdBreakRule(
            type: AdBreakType.midroll,
            enabled: true,
            collectionId: 'col_preroll',
            count: 2,
            intervalMinutes: 10,
          ),
        },
      );
      const ctx = PlaybackContext(
        currentEpisodeId: 'ep1',
        episodeIndex: 0,
        plannedEpisodeCount: 2,
        positionInEpisode: Duration(minutes: 10),
        progressFraction: 0.5,
        phase: PlaybackPhase.inEpisode,
      );
      expect(planner.checkMidroll(ctx, rule).length, 2);
    });

    test('仅 intervalMinutes=10，未到（5 分钟）不触发', () {
      final planner = buildPlanner();
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.midroll: AdBreakRule(
            type: AdBreakType.midroll,
            enabled: true,
            collectionId: 'col_preroll',
            count: 2,
            intervalMinutes: 10,
          ),
        },
      );
      const ctx = PlaybackContext(
        currentEpisodeId: 'ep1',
        episodeIndex: 0,
        plannedEpisodeCount: 2,
        positionInEpisode: Duration(minutes: 5),
        progressFraction: 0.25,
        phase: PlaybackPhase.inEpisode,
      );
      expect(planner.checkMidroll(ctx, rule), isEmpty);
    });

    test('两者都为 0 不触发', () {
      final planner = buildPlanner();
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.midroll: AdBreakRule(
            type: AdBreakType.midroll,
            enabled: true,
            collectionId: 'col_preroll',
            count: 1,
          ),
        },
      );
      const ctx = PlaybackContext(
        currentEpisodeId: 'ep1',
        episodeIndex: 0,
        plannedEpisodeCount: 2,
        positionInEpisode: Duration(minutes: 30),
        progressFraction: 0.99,
        phase: PlaybackPhase.inEpisode,
      );
      expect(planner.checkMidroll(ctx, rule), isEmpty);
    });

    test('非 inEpisode 阶段不触发', () {
      final planner = buildPlanner();
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.midroll: AdBreakRule(
            type: AdBreakType.midroll,
            enabled: true,
            collectionId: 'col_preroll',
            count: 1,
            progressPercent: 50,
          ),
        },
      );
      const ctx = PlaybackContext(
        currentEpisodeId: 'ep1',
        episodeIndex: 0,
        plannedEpisodeCount: 2,
        positionInEpisode: Duration(minutes: 5),
        progressFraction: 0.5,
        phase: PlaybackPhase.preroll, // 非正片阶段
      );
      expect(planner.checkMidroll(ctx, rule), isEmpty);
    });
  });
}
