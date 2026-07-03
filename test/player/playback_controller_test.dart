import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/ad/ad_break_planner.dart';
import 'package:kids_tv/data/ad/ad_repository.dart';
import 'package:kids_tv/data/ad/end_screen_resolver.dart';
import 'package:kids_tv/data/models/ad_break_type.dart';
import 'package:kids_tv/data/models/ad_collection.dart';
import 'package:kids_tv/data/models/ad_creative.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/episode.dart';
import 'package:kids_tv/data/models/media_segment.dart';
import 'package:kids_tv/data/models/playback_context.dart';
import 'package:kids_tv/data/models/schedule_rule_set.dart';
import 'package:kids_tv/data/models/watch_progress.dart';
import 'package:kids_tv/data/progress/progress_repository.dart';
import 'package:kids_tv/features/player/media_player.dart';
import 'package:kids_tv/features/player/playback_controller.dart';

void main() {
  /// 构造测试用 controller：fake player + 内存广告仓储 + preroll/interroll 规则。
  (PlaybackController, FakePlayer) buildController({
    Map<AdBreakType, AdBreakRule> adRules = const {},
  }) {
    final repo = InMemoryAdRepository(
      creatives: const [
        AdCreative(id: 'a1', title: 'A1', assetPath: 'ad/a1.mp4'),
        AdCreative(id: 'a2', title: 'A2', assetPath: 'ad/a2.mp4'),
      ],
      collections: const [AdCollection(id: 'col', name: 'C', creativeIds: ['a1', 'a2'])],
    );
    final fakePlayer = FakePlayer();
    final progressRepo = _NoopProgressRepository();
    final controller = PlaybackController(
      player: fakePlayer,
      adBreakPlanner: DefaultAdBreakPlanner(adRepository: repo),
      endScreenResolver: EndScreenResolver(adRepository: repo),
      progressRepository: progressRepo,
    );
    return (controller, fakePlayer);
  }

  /// 3 集占位正片。
  List<Episode> buildEpisodes() => [
        const Episode(id: 'ep1', showId: 's', index: 1, title: 'e1', assetPath: 'videos/sample.mp4'),
        const Episode(id: 'ep2', showId: 's', index: 2, title: 'e2', assetPath: 'videos/sample.mp4'),
        const Episode(id: 'ep3', showId: 's', index: 3, title: 'e3', assetPath: 'videos/sample.mp4'),
      ];

  group('PlaybackController 状态机', () {
    test('startDay 后进入 preroll（若有片头广告）', () async {
      final (controller, player) = buildController(adRules: {
        AdBreakType.preroll: const AdBreakRule(type: AdBreakType.preroll, enabled: true, collectionId: 'col', count: 2),
      });
      const rule = ScheduleRuleSet(dateType: DateType.weekday, adRules: {
        AdBreakType.preroll: AdBreakRule(type: AdBreakType.preroll, enabled: true, collectionId: 'col', count: 2),
      });
      await controller.startDay(rule, buildEpisodes());

      // 第一段应为广告 a1
      expect(controller.current.value?.kind, SegmentKind.ad);
      expect(controller.current.value?.adCreativeId, 'a1');
      expect(player.currentAsset, 'ad/a1.mp4');
    });

    test('片头广告播完 → 下一条广告 → 再播完 → 正片', () async {
      final (controller, player) = buildController();
      const rule = ScheduleRuleSet(dateType: DateType.weekday, adRules: {
        AdBreakType.preroll: AdBreakRule(type: AdBreakType.preroll, enabled: true, collectionId: 'col', count: 2),
      });
      await controller.startDay(rule, buildEpisodes());

      // 第一条广告播完
      expect(controller.current.value?.adCreativeId, 'a1');
      player.emitCompleted();
      await Future<void>.delayed(Duration.zero);
      expect(controller.current.value?.adCreativeId, 'a2');
      // 第二条广告播完 → 正片
      player.emitCompleted();
      await Future<void>.delayed(Duration.zero);
      expect(controller.current.value?.kind, SegmentKind.episode);
      expect(controller.current.value?.episodeId, 'ep1');
    });

    test('无片头广告 → 直接正片', () async {
      final (controller, _) = buildController();
      const rule = ScheduleRuleSet(dateType: DateType.weekday);
      await controller.startDay(rule, buildEpisodes());
      expect(controller.current.value?.kind, SegmentKind.episode);
      expect(controller.current.value?.episodeId, 'ep1');
    });

    test('正片播完 → interroll 广告 → 下一集', () async {
      final (controller, player) = buildController();
      const rule = ScheduleRuleSet(dateType: DateType.weekday, adRules: {
        AdBreakType.interroll: AdBreakRule(type: AdBreakType.interroll, enabled: true, collectionId: 'col', count: 1),
      });
      await controller.startDay(rule, buildEpisodes());
      // 正片 ep1
      expect(controller.current.value?.episodeId, 'ep1');
      // 播完 → interroll 广告
      player.emitCompleted();
      await Future<void>.delayed(Duration.zero);
      expect(controller.current.value?.kind, SegmentKind.ad);
      // 集间广告阶段必须保持 betweenEpisodes（不被 clobber 成 preroll）
      expect(controller.phase.value, PlaybackPhase.betweenEpisodes);
      // 广告播完 → ep2
      player.emitCompleted();
      await Future<void>.delayed(Duration.zero);
      expect(controller.current.value?.episodeId, 'ep2');
      expect(controller.currentEpisodeIndex.value, 1);
    });

    test('所有集播完 → 进入 postroll（花屏兜底）', () async {
      final (controller, player) = buildController();
      const rule = ScheduleRuleSet(dateType: DateType.weekday);
      final eps = [const Episode(id: 'only', showId: 's', index: 1, title: 'e', assetPath: 'p')];
      await controller.startDay(rule, eps);
      expect(controller.current.value?.episodeId, 'only');
      // 播完唯一一集 → postroll 花屏
      player.emitCompleted();
      await Future<void>.delayed(Duration.zero);
      expect(controller.phase.value, PlaybackPhase.postroll);
      expect(controller.current.value?.kind, SegmentKind.endScreen);
    });

    test('plannedEpisodeCount 正确', () async {
      final (controller, _) = buildController();
      const rule = ScheduleRuleSet(dateType: DateType.weekday);
      await controller.startDay(rule, buildEpisodes());
      expect(controller.plannedEpisodeCount.value, 3);
    });

    test('skipCurrent 跳过当前片段到下一段', () async {
      final (controller, player) = buildController();
      const rule = ScheduleRuleSet(dateType: DateType.weekday, adRules: {
        AdBreakType.preroll: AdBreakRule(type: AdBreakType.preroll, enabled: true, collectionId: 'col', count: 2),
      });
      await controller.startDay(rule, buildEpisodes());
      expect(controller.current.value?.adCreativeId, 'a1');
      await controller.skipCurrent();
      expect(controller.current.value?.adCreativeId, 'a2');
    });

    // 回归：midroll 触发后正片必须能续播（不能丢失）。
    // 该路径未在 brief Step 1 覆盖，但 midroll 是最易出错的逻辑，
    // 加测以锁定"广告播完后正片续播"的修复。
    test('midroll 触发 → 插广告 → 广告播完 → 正片续播', () async {
      final (controller, player) = buildController();
      const rule = ScheduleRuleSet(dateType: DateType.weekday, adRules: {
        AdBreakType.midroll: AdBreakRule(
          type: AdBreakType.midroll,
          enabled: true,
          collectionId: 'col',
          count: 1,
          progressPercent: 50,
        ),
      });
      await controller.startDay(rule, buildEpisodes());
      // 正片 ep1
      expect(controller.current.value?.episodeId, 'ep1');
      // 先推进到一个较早位置，使进度被持久化（供续播 seek 恢复）
      player.emitPosition(const Duration(seconds: 3));
      await Future<void>.delayed(Duration.zero);
      // 推进进度到 50% 触发 midroll（fake player duration=10s）
      player.emitPosition(const Duration(seconds: 5));
      await Future<void>.delayed(Duration.zero);
      // 第一段应为广告（被插到队首）
      expect(controller.current.value?.kind, SegmentKind.ad);
      expect(controller.current.value?.adCreativeId, 'a1');
      // 广告播完 → 正片 ep1 续播（修复点：不能丢失）
      player.emitCompleted();
      await Future<void>.delayed(Duration.zero);
      expect(controller.current.value?.kind, SegmentKind.episode);
      expect(controller.current.value?.episodeId, 'ep1');
      // 续播必须 seek 到已存进度（修复点：证明 seek-resume，而非仅片段恢复）
      expect(player.seeks, isNotEmpty);
    });
  });

  group('Phase 3 backlog 修复', () {
    // 回归：todayWatchedSeconds 必须跨集累计，而非被当前集位置覆盖。
    test('播完两集后 todayWatchedSeconds 大于单集时长', () async {
      final (controller, player) = buildController();
      const rule = ScheduleRuleSet(dateType: DateType.weekday);
      await controller.startDay(rule, buildEpisodes());
      // ep1
      expect(controller.current.value?.episodeId, 'ep1');
      // ep1 推进到 7s
      player.emitPosition(const Duration(seconds: 7));
      await Future<void>.delayed(Duration.zero);
      expect(controller.todayWatchedSeconds.value, 7);
      // ep1 播完 → ep2（无集间广告）
      player.emitCompleted();
      await Future<void>.delayed(Duration.zero);
      expect(controller.current.value?.episodeId, 'ep2');
      // ep2 推进到 7s
      player.emitPosition(const Duration(seconds: 7));
      await Future<void>.delayed(Duration.zero);
      // 累计：ep1 的 7s + ep2 的 7s = 14s（大于单集 7s，证明跨集累计而非覆盖）
      expect(controller.todayWatchedSeconds.value, greaterThan(7));
      expect(controller.todayWatchedSeconds.value, 14);
    });

    // 回归：dailyLimitMinutes 达上限必须进 postroll，无论剩余集数。
    test('dailyLimitMinutes 达上限进 postroll', () async {
      final (controller, player) = buildController();
      const rule = ScheduleRuleSet(dateType: DateType.weekday, dailyLimitMinutes: 1);
      await controller.startDay(rule, buildEpisodes());
      expect(controller.current.value?.episodeId, 'ep1');
      // 推进到 60s = dailyLimit 1 分钟上限
      player.emitPosition(const Duration(seconds: 60));
      await Future<void>.delayed(Duration.zero);
      expect(controller.todayWatchedSeconds.value, 60);
      expect(controller.phase.value, PlaybackPhase.postroll);
    });
  });
}

/// 不落盘的进度仓储（测试用，避免 GetStorage 初始化）。
/// ProgressRepository 在 Step 3 抽成接口后，这里 implements 它提供空实现。
class _NoopProgressRepository implements ProgressRepository {
  final Map<String, WatchProgress> _store = {};

  @override
  WatchProgress? get(String episodeId) => _store[episodeId];

  @override
  Future<void> save(WatchProgress p) async => _store[p.episodeId] = p;

  @override
  Future<void> clear(String episodeId) async => _store.remove(episodeId);
}
