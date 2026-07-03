import 'dart:async';
import 'dart:collection';

import 'package:get/get.dart';

import '../../data/ad/ad_break_planner.dart';
import '../../data/ad/end_screen_resolver.dart';
import '../../data/content/content_repository.dart';
import '../../data/models/episode.dart';
import '../../data/models/media_segment.dart';
import '../../data/models/playback_context.dart';
import '../../data/models/schedule_rule_set.dart';
import '../../data/models/watch_progress.dart';
import '../../data/progress/progress_repository.dart';
import '../../data/schedule/date_type_classifier.dart';
import '../../data/schedule/schedule_repository.dart';
import 'media_player.dart';

/// 播放编排控制器：用待播队列 + 播放完成回调驱动状态机。
///
/// 消费 AdBreakPlanner/EndScreenResolver 产出的 MediaSegment，
/// 通过 MediaPlayer 播放；View 通过 Obx 读 phase/current 等响应式状态。
class PlaybackController extends GetxController {
  PlaybackController({
    required this.player,
    required this.adBreakPlanner,
    required this.endScreenResolver,
    required this.progressRepository,
  });

  final MediaPlayer player;
  final AdBreakPlanner adBreakPlanner;
  final EndScreenResolver endScreenResolver;
  final ProgressRepository progressRepository;

  // —— 响应式状态 ——
  final Rx<PlaybackPhase> phase = PlaybackPhase.preroll.obs;
  final Rx<MediaSegment?> current = Rx<MediaSegment?>(null);
  final RxInt todayWatchedSeconds = 0.obs;
  final RxInt currentEpisodeIndex = 0.obs;
  final RxInt plannedEpisodeCount = 0.obs;

  // —— 内部 ——
  ScheduleRuleSet? _rule;
  List<Episode> _episodes = const [];
  final Queue<MediaSegment> _pending = Queue<MediaSegment>();
  StreamSubscription<bool>? _completedSub;
  StreamSubscription<Duration>? _positionSub;
  Duration _currentDuration = Duration.zero;

  /// 跨集已播秒数累计（不含当前集进行中的部分）。
  /// 正片播完时累加当前集时长，使 todayWatchedSeconds 跨集递增而非被覆盖。
  int _accumulatedSeconds = 0;

  /// 已触发 midroll 的集 id。用 id 而非 bool：被插播广告后正片会重新入队续播，
  /// 比较 id 可确保同一集只触发一次，而下一集（不同 id）仍可触发。
  /// （修复：原 brief 中正片在 _playNext 里已 dequeue，midroll 插广告后正片丢失。）
  String? _midrollFiredEpisodeId;

  @override
  void onInit() {
    super.onInit();
    // 验收用：路由进入后自动组装今日播放并启动。
    // 此时 binding 已注册 ContentRepository/ScheduleRepository 等工厂，
    // _bootstrapToday 内的 Get.find 可正常解析。
    _bootstrapToday();
  }

  /// 验收用：自动组装今日规则集 + 集列表并启动。
  Future<void> _bootstrapToday() async {
    final scheduleRepo = Get.find<ScheduleRepository>();
    // 用今日 DateType 规则（若无则空规则集）。
    final config = scheduleRepo.getConfig();
    final classifier = DefaultDateTypeClassifier(
      customRanges: config.customRanges,
      holidayTemplates: config.holidayTemplates,
    );
    final type = classifier.classify(DateTime.now());
    final rule = config.ruleSets[type] ?? ScheduleRuleSet(dateType: type);
    final episodes = await collectEpisodesForRule(rule);
    if (episodes.isNotEmpty) {
      await startDay(rule, episodes);
    }
  }

  /// 按 rule.dailyShowPlan 组装今日集列表；空计划回退到默认（show_babybus × 2）。
  ///
  /// 抽成独立方法以脱离 Get.find 便于单测：传入 rule 即可收集集列表。
  Future<List<Episode>> collectEpisodesForRule(ScheduleRuleSet rule) async {
    final contentRepo = Get.find<ContentRepository>();
    if (rule.dailyShowPlan.isEmpty) {
      return contentRepo.collectForPlan(
        showId: 'show_babybus',
        episodeCount: 2,
      );
    }
    final episodes = <Episode>[];
    for (final plan in rule.dailyShowPlan) {
      final eps = await contentRepo.collectForPlan(
        showId: plan.showId,
        episodeCount: plan.episodeCount,
        episodeIds: plan.episodeIds,
      );
      episodes.addAll(eps);
    }
    return episodes;
  }

  /// 启动今日播放。
  Future<void> startDay(ScheduleRuleSet rule, List<Episode> episodes) async {
    _rule = rule;
    _episodes = episodes;
    plannedEpisodeCount.value = episodes.length;
    currentEpisodeIndex.value = 0;
    phase.value = PlaybackPhase.preroll;
    _midrollFiredEpisodeId = null;
    _accumulatedSeconds = 0;

    // 监听播放完成（先取消上次的订阅，防止重复调用 startDay 时重复触发）
    _completedSub?.cancel();
    _positionSub?.cancel();
    _completedSub = player.completedStream.listen((_) => _handleSegmentEnd());
    _positionSub = player.positionStream.listen((p) => _onPosition(p));

    // 入队：片头广告 + 第一集正片
    _pending.addAll(adBreakPlanner.planPreroll(rule));
    if (episodes.isNotEmpty) {
      _pending.add(_episodeSegment(episodes.first));
    }
    await _playNext();
  }

  /// 跳过当前片段（家长用）。
  Future<void> skipCurrent() async => _handleSegmentEnd();

  // —— 内部：取下一段播放 ——
  Future<void> _playNext() async {
    if (_pending.isEmpty) {
      await _enterPostroll();
      return;
    }
    final seg = _pending.removeFirst();
    current.value = seg;
    // 根据片段类型更新 phase
    switch (seg.kind) {
      case SegmentKind.episode:
        phase.value = PlaybackPhase.inEpisode;
        _currentDuration = Duration.zero;
        // 续播：有进度则 seek
        final prog = progressRepository.get(seg.episodeId!);
        if (prog != null && prog.positionSeconds > 0 && !prog.completed) {
          await player.open(seg.assetPath);
          await player.seek(Duration(seconds: prog.positionSeconds));
          await player.play();
        } else {
          await player.open(seg.assetPath);
          await player.play();
        }
      case SegmentKind.ad:
        // 保留当前阶段：片头广告阶段保持 preroll；集间广告阶段保持 betweenEpisodes
        if (phase.value != PlaybackPhase.inEpisode &&
            phase.value != PlaybackPhase.betweenEpisodes) {
          phase.value = PlaybackPhase.preroll;
        }
        await player.open(seg.assetPath);
        await player.play();
      case SegmentKind.endScreen:
        phase.value = PlaybackPhase.postroll;
        await player.open(seg.assetPath);
        await player.play();
    }
  }

  /// 单段播完处理。
  Future<void> _handleSegmentEnd() async {
    final last = current.value;
    if (last == null) return;

    // 正片播完：记进度、可能进集间
    if (last.kind == SegmentKind.episode) {
      // 把当前集已播秒数并入跨集累计（在推进下一集之前累加，使下一集累加在基础上）。
      _accumulatedSeconds += player.position.inSeconds;
      progressRepository.save(_mkProgress(last.episodeId!, completed: true));
      await _enqueueInterroll();
      // 集间可能已进入片尾并起播了 endScreen；避免再次 _playNext 造成重入。
      if (phase.value == PlaybackPhase.postroll) return;
    }
    // 片尾花屏/endScreen：恒循环
    if (last.kind == SegmentKind.endScreen) {
      _pending.addLast(last);
    }

    if (_pending.isEmpty && phase.value != PlaybackPhase.postroll) {
      await _enterPostroll();
      return;
    }
    await _playNext();
  }

  /// 集间：塞下一集广告 + 下一集正片；无下一集则进片尾。
  Future<void> _enqueueInterroll() async {
    if (currentEpisodeIndex.value >= _episodes.length - 1) {
      // 最后一集播完：先标记 allCompleted（spec 状态机的一帧过渡），再进片尾。
      phase.value = PlaybackPhase.allCompleted;
      await _enterPostroll();
      return;
    }
    _pending.addAll(adBreakPlanner.planInterroll(_rule!));
    currentEpisodeIndex.value++;
    _pending.add(_episodeSegment(_episodes[currentEpisodeIndex.value]));
    phase.value = PlaybackPhase.betweenEpisodes;
  }

  /// 进入片尾循环。
  Future<void> _enterPostroll() async {
    phase.value = PlaybackPhase.postroll;
    _pending.clear();
    final segments = endScreenResolver.resolve(_rule!);
    _pending.addAll(segments);
    if (_pending.isNotEmpty) {
      await _playNext();
    }
  }

  /// 进度回调：统计正片时长 + 检查 midroll + 检查每日上限。
  Future<void> _onPosition(Duration pos) async {
    _currentDuration = pos;
    final epId = current.value?.episodeId;
    if (phase.value == PlaybackPhase.inEpisode &&
        epId != null &&
        epId != _midrollFiredEpisodeId) {
      final ads = adBreakPlanner.checkMidroll(_buildContext(pos), _rule!);
      if (ads.isNotEmpty) {
        _midrollFiredEpisodeId = epId;
        // 中途插广告：暂停正片。正片在 _playNext 里已被 dequeue，
        // 这里先把它重新入队到队首，再把广告逆序插到它前面，
        // 这样广告播完后正片能续播（续播点由已存的进度 seek 恢复）。
        player.pause();
        _pending.addFirst(current.value!);
        for (final ad in ads.reversed) {
          _pending.addFirst(ad);
        }
        _playNext();
        return;
      }
    }
    // 正片时长累计（广告不计入）：跨集累加，而非被当前集位置覆盖。
    if (current.value?.kind == SegmentKind.episode && epId != null) {
      todayWatchedSeconds.value = _accumulatedSeconds + pos.inSeconds;
      // 实时存进度
      progressRepository.save(_mkProgress(epId, positionSeconds: pos.inSeconds));
      // 每日总时长上限：达上限即进片尾，无论剩余集数。
      final limit = _rule?.dailyLimitMinutes ?? 0;
      if (limit > 0 && todayWatchedSeconds.value >= limit * 60) {
        await _enterPostroll();
        return;
      }
    }
  }

  /// 构造 PlaybackContext（midroll 检查用）。
  PlaybackContext _buildContext(Duration pos) {
    final fraction = _currentDuration.inSeconds > 0 && player.duration.inSeconds > 0
        ? pos.inSeconds / player.duration.inSeconds
        : 0.0;
    return PlaybackContext(
      currentEpisodeId: current.value?.episodeId ?? '',
      episodeIndex: currentEpisodeIndex.value,
      plannedEpisodeCount: plannedEpisodeCount.value,
      positionInEpisode: pos,
      progressFraction: fraction.clamp(0.0, 1.0),
      phase: phase.value,
    );
  }

  MediaSegment _episodeSegment(Episode ep) => MediaSegment(
        assetPath: ep.assetPath,
        kind: SegmentKind.episode,
        episodeId: ep.id,
      );

  WatchProgress _mkProgress(String episodeId, {int positionSeconds = 0, bool completed = false}) =>
      WatchProgress(
        episodeId: episodeId,
        positionSeconds: positionSeconds,
        updatedAt: DateTime.now(),
        completed: completed,
      );

  @override
  void onClose() {
    _completedSub?.cancel();
    _positionSub?.cancel();
    player.dispose();
    super.onClose();
  }
}
