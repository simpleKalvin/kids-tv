# Kids TV — 广告编排层 Phase 2 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 从零建立广告编排层：跑通"规则集 + 播放上下文 → 该插哪些广告片段"的纯逻辑链路，含 4 插入点策略（片头/集间/片中/片尾）、片尾花屏兜底、广告素材/集合仓储，全部 TDD。

**Architecture:** Feature-first 分层。新增模型落 `lib/data/models`（`AdCreative`/`AdCollection`/`MediaSegment`/`PlaybackContext`），纯逻辑落 `lib/data/ad`（`AdBreakPlanner`/`EndScreenResolver`），仓储落 `lib/data/ad/ad_repository.dart`（GetStorage）。本期是纯逻辑 + 仓储，不接 media_kit 播放器（Phase 3）、不做 UI（Phase 4）。复用 Phase 1 的 `ScheduleRuleSet.adRules`/`AdBreakRule`/`AdBreakType`。

**Tech Stack:** Flutter 3.44.4 (Dart 3.12.2), freezed 3.2.5 + freezed_annotation 3.1.0, json_serializable 6.14.0 + json_annotation 4.12.0, build_runner 2.15.0, get 4.7.3, get_storage 2.1.1, ffmpeg 8.0.1（生成花屏 asset）。

## Global Constraints

- **目标平台**：macOS（本期只需 macOS 能编译 + 测试通过）。
- **状态管理 / DI**：统一 `get`；禁止 provider/riverpod/bloc。
- **本地存储**：`get_storage`，容器名固定 `kids_tv`（见 `lib/app/core/app_constants.dart`），禁止新建容器；测试用独立容器。
- **freezed 3.x 语法强制**（Phase 1 Task 1 发现）：所有 `@freezed` 类必须用 `abstract class X with _$X`（加 `abstract`），`= _X` 重定向，`_$XFromJson`。**不要照抄 spec/旧 plan 的 2.x 片段。**
- **数据模型**：`freezed` + `json_serializable`；生成文件（`*.g.dart`/`*.freezed.dart`）不手改，已在 `analysis_options.yaml` 排除。
- **目录结构**：`lib/data/models`（共享模型）、`lib/data/ad`（广告编排逻辑 + 仓储）。
- **TDD 强制**（AGENTS.md）：每个逻辑类先写失败测试，再写实现。
- **删除需授权**（AGENTS.md）：任何删除操作必须先征得用户同意。
- **lint**：`prefer_const_constructors`、`prefer_const_literals_to_create_immutables`、`avoid_print` 开启；禁止 `print()`，用 `debugPrint`；能 `const` 一律加。
- **注释**：公开 API/模型/复杂方法必须有中文 `///` 文档注释。
- **Git 提交**：每个 task 结束提交一次，`feat:`/`test:`/`chore:` 前缀 + 中文描述。**stage 时只 `git add` 本 task 文件**，不要 `git add -A`（避免混入无关文件，Phase 1 教训）。
- **零网络依赖**：全部本地化。

## Scope Note（Phase 2 边界）

本计划覆盖 spec §9 的 **Phase 2（广告编排层）**。

- **本期产出**：广告素材/集合模型、`MediaSegment`/`PlaybackContext`、`AdBreakPlanner`（4 插入点策略）、`EndScreenResolver`（花屏兜底）、`AdRepository`（GetStorage + pick/getByCollection）、花屏 asset。
- **依赖 Phase 1**：`ScheduleRuleSet.adRules`（`Map<AdBreakType, AdBreakRule>`）、`AdBreakRule`、`AdBreakType`（已落地）。
- **不在本期**：`PlaybackController` 状态机 + media_kit 接线（Phase 3）、家长区 CRUD UI（Phase 4）。
- **已有模型**（Phase 1，不改）：`ad_break_type.dart`（含 `AdBreakType` enum + `AdBreakRule` freezed）。

## File Structure

```
kids-tv/
├── assets/videos/
│   └── snow_fallback.mp4                          # Task 2（花屏兜底 asset，ffmpeg 生成）
├── test/
│   └── ad_engine/
│       ├── ad_break_planner_test.dart             # Task 5
│       ├── end_screen_resolver_test.dart          # Task 6
│       └── ad_repository_test.dart                # Task 7
└── lib/
    ├── data/
    │   ├── models/
    │   │   ├── ad_creative.dart                   # Task 3（freezed）
    │   │   ├── ad_collection.dart                 # Task 3（freezed）
    │   │   ├── media_segment.dart                 # Task 3（含 SegmentKind enum + freezed）
    │   │   └── playback_context.dart              # Task 3（含 PlaybackPhase enum + freezed）
    │   └── ad/
    │       ├── ad_break_planner.dart              # Task 5（策略接口 + 默认实现）
    │       ├── end_screen_resolver.dart           # Task 6（花屏兜底）
    │       └── ad_repository.dart                 # Task 7（GetStorage 持久化）
```

**职责边界：**
- `lib/data/models`：纯数据，freezed 生成，无业务逻辑、无 Flutter 依赖。
- `lib/data/ad`：广告编排逻辑。`ad_break_planner`/`end_screen_resolver` 纯 Dart；`ad_repository` 依赖 GetStorage。

---

### Task 1: 验证 Phase 1 基线绿色

**Files:** 无新增（只读验证）

**Interfaces:**
- Consumes: Phase 1 已合并到 main 的全部代码。
- Produces: 确认基线 `flutter test` + `flutter analyze` 绿，后续 task 可放心在此基础上加。

- [ ] **Step 1: 确认在 main 且工作树干净**

```bash
cd /Users/eskyfun/develop/private_project/kids-tv
git branch --show-current   # 期望 main
git status -s | grep -vE "ios/|macos/|AGENTS.md" || echo "(无相关改动)"
```

> 若有 Phase 1 遗留的未提交平台配置改动（ios/macos），不影响本期；本期只关注 lib/ 与 test/。

- [ ] **Step 2: 跑全量测试 + 分析**

```bash
flutter test
flutter analyze
```

Expected: 测试全 PASS（Phase 1 的 35 个），分析 `No issues found!`。若基线红，先修复再开始本期（不属本 task 范围则暂停上报）。

- [ ] **Step 3: 切出 feature 分支**

```bash
git checkout -b feat/ad-engine-phase2
```

- [ ] **Step 4: 记录基线 commit（供后续 diff 用）**

```bash
git rev-parse HEAD
```

记下此 hash 作为 Task 3+ 的 review BASE。无提交（本 task 只是验证 + 切分支）。

---

### Task 2: 花屏兜底 asset（snow_fallback.mp4）

**Files:**
- Create: `assets/videos/snow_fallback.mp4`

**Interfaces:**
- Consumes: ffmpeg（系统已装，8.0.1）。
- Produces: 一个几秒的带噪点花屏循环 mp4，供 Task 6 `EndScreenResolver` 兜底引用（`assets/videos/snow_fallback.mp4`）。

- [ ] **Step 1: 用 ffmpeg 生成花屏 mp4**

```bash
cd /Users/eskyfun/develop/private_project/kids-tv
# 5 秒、320x240、模拟电视雪花（noise filter + 轻微抖动），libx264 + yuv420p 保证全平台可播
ffmpeg -f lavfi -i "nullsrc=s=320x240:d=5:r=30" \
  -vf "geq=random(1)*255:128:128,setsar=1" \
  -c:v libx264 -pix_fmt yuv420p -profile:v baseline -movflags +faststart \
  assets/videos/snow_fallback.mp4 -y -loglevel error
```

> 说明：`nullsrc` 生成空源，`geq=random(1)*255` 把每个像素填成随机灰度（雪花效果），30fps 5 秒。`yuv420p + baseline` 保证 media_kit 全平台解码兼容。

- [ ] **Step 2: 验证文件生成且非空**

```bash
ls -la assets/videos/snow_fallback.mp4
ffprobe -v error -show_entries format=duration assets/videos/snow_fallback.mp4
```

Expected: 文件存在、大小 > 0、`duration=5.0`。若失败检查 ffmpeg 命令拼写。

- [ ] **Step 3: 确认 pubspec 已声明 assets/videos/**

```bash
grep -A4 "^  assets:" pubspec.yaml | grep "assets/videos/"
```

Expected: 输出 `- assets/videos/`（Phase 1 已声明）。若无，补到 pubspec 的 `flutter.assets` 下再 `flutter pub get`。

- [ ] **Step 4: 提交**

```bash
git add assets/videos/snow_fallback.mp4
git commit -m "chore: 添加花屏兜底 asset（snow_fallback.mp4，ffmpeg 生成）"
```

---

### Task 3: 广告编排数据模型（freezed）

**Files:**
- Create: `lib/data/models/ad_creative.dart`
- Create: `lib/data/models/ad_collection.dart`
- Create: `lib/data/models/media_segment.dart`
- Create: `lib/data/models/playback_context.dart`
- Test: `test/data/models/ad_models_test.dart`

**Interfaces:**
- Consumes: 无（最底层新模型）。
- Produces: 4 个新模型 + `fromJson`/`toJson`。Task 5/6/7 依赖这些模型。
- **类型契约（后续 task 必须严格匹配）：**
  - `AdCreative({required String id, required String title, required String assetPath, int durationSeconds, bool enabled})`
  - `AdCollection({required String id, required String name, required List<String> creativeIds, int maxDurationMinutes})`
  - `SegmentKind` enum：`episode | ad | endScreen`
  - `MediaSegment({required String assetPath, required SegmentKind kind, String? episodeId, String? adCreativeId, bool isLooping})`
  - `PlaybackPhase` enum：`preroll | inEpisode | betweenEpisodes | allCompleted | postroll`
  - `PlaybackContext({required String currentEpisodeId, required int episodeIndex, required int plannedEpisodeCount, required Duration positionInEpisode, required double progressFraction, required PlaybackPhase phase})`

- [ ] **Step 1: 写 ad_creative.dart（freezed 3.x）**

`lib/data/models/ad_creative.dart`：

```dart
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
```

- [ ] **Step 2: 写 ad_collection.dart（freezed 3.x）**

`lib/data/models/ad_collection.dart`：

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'ad_collection.freezed.dart';
part 'ad_collection.g.dart';

/// 广告集合：一组命名的广告素材（如"教育广告""健康提示"）。
///
/// 家长先建集合，再被 ScheduleRuleSet.adRules 引用；多个 DateType 规则集可复用同一集合。
/// creativeIds 引用 AdCreative.id；maxDurationMinutes=0 表示不限单轮总时长。
@freezed
abstract class AdCollection with _$AdCollection {
  const factory AdCollection({
    required String id,
    required String name,
    @Default(<String>[]) List<String> creativeIds,
    @Default(0) int maxDurationMinutes,
  }) = _AdCollection;

  factory AdCollection.fromJson(Map<String, dynamic> json) =>
      _$AdCollectionFromJson(json);
}
```

- [ ] **Step 3: 写 media_segment.dart（freezed 3.x + enum）**

`lib/data/models/media_segment.dart`：

```dart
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
```

- [ ] **Step 4: 写 playback_context.dart（freezed 3.x + enum）**

`lib/data/models/playback_context.dart`：

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'playback_context.freezed.dart';
part 'playback_context.g.dart';

/// 播放上下文（不可变快照），AdBreakPlanner.checkMidroll 的输入。
///
/// progressFraction 为 0.0-1.0；positionInEpisode 是当前集已播时长。
@freezed
abstract class PlaybackContext with _$PlaybackContext {
  const factory PlaybackContext({
    required String currentEpisodeId,
    required int episodeIndex, // 今日计划的第几集
    required int plannedEpisodeCount, // 今日计划总集数
    required Duration positionInEpisode, // 当前集已播时长
    required double progressFraction, // 0.0-1.0
    required PlaybackPhase phase,
  }) = _PlaybackContext;

  factory PlaybackContext.fromJson(Map<String, dynamic> json) =>
      _$PlaybackContextFromJson(json);
}

/// 播放阶段（与 Phase 3 状态机对应）。
enum PlaybackPhase {
  preroll, // 片头广告阶段
  inEpisode, // 正片播放中（可能触发 midroll）
  betweenEpisodes, // 集间（可能触发 interroll）
  allCompleted, // 计划集数全播完
  postroll, // 片尾循环阶段
}
```

- [ ] **Step 5: 运行 build_runner 生成代码**

```bash
dart run build_runner build --delete-conflicting-outputs
```

Expected: `Succeeded after ...s with N outputs`。检查 `lib/data/models/` 下 4 个新模型各生成 `.freezed.dart` + `.g.dart`。

- [ ] **Step 6: 静态分析**

```bash
flutter analyze lib/data/models/
```

Expected: `No issues found!`

- [ ] **Step 7: 写模型往返测试**

`test/data/models/ad_models_test.dart`：

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/models/ad_collection.dart';
import 'package:kids_tv/data/models/ad_creative.dart';
import 'package:kids_tv/data/models/media_segment.dart';
import 'package:kids_tv/data/models/playback_context.dart';

void main() {
  group('AdCreative', () {
    test('fromJson 解析正确', () {
      final c = AdCreative.fromJson(const {
        'id': 'ad_1',
        'title': '教育广告',
        'assetPath': 'assets/ads/edu.mp4',
        'durationSeconds': 15,
        'enabled': true,
      });
      expect(c.id, 'ad_1');
      expect(c.durationSeconds, 15);
      expect(c.enabled, true);
    });

    test('默认值：durationSeconds=0 enabled=true', () {
      const c = AdCreative(id: 'ad_2', title: 't', assetPath: 'p');
      expect(c.durationSeconds, 0);
      expect(c.enabled, true);
    });

    test('toJson 往返一致', () {
      const c = AdCreative(
        id: 'ad_3',
        title: '健康提示',
        assetPath: 'p',
        durationSeconds: 10,
      );
      expect(AdCreative.fromJson(c.toJson()), c);
    });
  });

  group('AdCollection', () {
    test('往返一致', () {
      const c = AdCollection(
        id: 'col_1',
        name: '教育广告',
        creativeIds: ['ad_1', 'ad_2'],
        maxDurationMinutes: 5,
      );
      expect(AdCollection.fromJson(c.toJson()), c);
    });

    test('默认空 creativeIds', () {
      const c = AdCollection(id: 'col_2', name: 'n');
      expect(c.creativeIds, isEmpty);
      expect(c.maxDurationMinutes, 0);
    });
  });

  group('MediaSegment', () {
    test('广告片段往返一致', () {
      const s = MediaSegment(
        assetPath: 'assets/ads/x.mp4',
        kind: SegmentKind.ad,
        adCreativeId: 'ad_1',
      );
      final rt = MediaSegment.fromJson(s.toJson());
      expect(rt, s);
      expect(rt.kind, SegmentKind.ad);
      expect(rt.adCreativeId, 'ad_1');
      expect(rt.isLooping, false);
    });

    test('花屏兜底片段 isLooping=true', () {
      const s = MediaSegment(
        assetPath: 'assets/videos/snow_fallback.mp4',
        kind: SegmentKind.endScreen,
        isLooping: true,
      );
      expect(s.isLooping, true);
      expect(s.kind, SegmentKind.endScreen);
    });
  });

  group('PlaybackContext', () {
    test('往返一致', () {
      final ctx = PlaybackContext(
        currentEpisodeId: 'ep_1',
        episodeIndex: 0,
        plannedEpisodeCount: 3,
        positionInEpisode: const Duration(minutes: 5),
        progressFraction: 0.5,
        phase: PlaybackPhase.inEpisode,
      );
      final rt = PlaybackContext.fromJson(ctx.toJson());
      expect(rt, ctx);
      expect(rt.phase, PlaybackPhase.inEpisode);
      expect(rt.progressFraction, 0.5);
    });
  });
}
```

- [ ] **Step 8: 运行测试**

```bash
flutter test test/data/models/ad_models_test.dart
```

Expected: 全部 PASS（4 组）。注意：`Duration` 序列化默认为微秒整数（json_annotation 行为），往返一致即可。

- [ ] **Step 9: 提交**

```bash
git add lib/data/models/ad_creative.dart lib/data/models/ad_creative.freezed.dart lib/data/models/ad_creative.g.dart \
  lib/data/models/ad_collection.dart lib/data/models/ad_collection.freezed.dart lib/data/models/ad_collection.g.dart \
  lib/data/models/media_segment.dart lib/data/models/media_segment.freezed.dart lib/data/models/media_segment.g.dart \
  lib/data/models/playback_context.dart lib/data/models/playback_context.freezed.dart lib/data/models/playback_context.g.dart \
  test/data/models/ad_models_test.dart
git commit -m "feat: 添加广告编排数据模型（AdCreative/AdCollection/MediaSegment/PlaybackContext）与测试"
```

---

### Task 4: 建立 AdRepository 接口约定（先于 Planner，供 Planner 测试 mock）

**Files:**
- Create: `lib/data/ad/ad_repository.dart`（仅抽象接口 + 内存 fake 实现，GetStorage 实现放 Task 7）

**Interfaces:**
- Consumes: `AdCreative`、`AdCollection`（Task 3）。
- Produces: `AdRepository` 抽象接口 + `InMemoryAdRepository`（测试用 fake）。签名：
  - `List<AdCreative> getCreatives()`
  - `List<AdCollection> getCollections()`
  - `List<AdCreative> pick(String collectionId, int count, bool loop)` —— 编排层调用；loop=true 不足则从头再来，loop=false 播完即止
  - `List<AdCreative> getByCollection(String collectionId)` —— EndScreenResolver 调用
- Task 5（AdBreakPlanner）/ Task 6（EndScreenResolver）/ Task 7（GetStorage 实现）依赖此接口。

- [ ] **Step 1: 写 AdRepository 抽象 + InMemoryAdRepository**

`lib/data/ad/ad_repository.dart`：

```dart
import '../models/ad_collection.dart';
import '../models/ad_creative.dart';

/// 广告数据仓储：管理素材 + 集合。家长区 CRUD（Phase 4）的后端。
///
/// 编排层（AdBreakPlanner/EndScreenResolver）通过此接口取素材，
/// 不直接依赖 GetStorage，便于单测注入 fake。
abstract class AdRepository {
  /// 全部素材。
  List<AdCreative> getCreatives();

  /// 全部集合。
  List<AdCollection> getCollections();

  /// 按集合 id 取 count 条已启用素材。
  ///
  /// - loop=true：不足 count 则从头再来（循环取满）；
  /// - loop=false：不足 count 时只返回已有的（播完即止）。
  /// 集合不存在或无素材返回空列表。
  List<AdCreative> pick(String collectionId, int count, bool loop);

  /// 按集合 id 取该集合全部已启用素材（EndScreenResolver 用）。
  List<AdCreative> getByCollection(String collectionId);
}

/// 内存 fake 实现，供编排层单测注入。
///
/// 构造时传入预置的素材/集合；pick/getByCollection 按 collectionId 索引。
class InMemoryAdRepository implements AdRepository {
  InMemoryAdRepository({
    required this.creatives,
    required this.collections,
  });

  final List<AdCreative> creatives;
  final List<AdCollection> collections;

  @override
  List<AdCreative> getCreatives() => creatives;

  @override
  List<AdCollection> getCollections() => collections;

  @override
  List<AdCreative> pick(String collectionId, int count, bool loop) {
    final all = _enabledByCollection(collectionId);
    if (all.isEmpty || count <= 0) return <AdCreative>[];
    if (!loop) {
      return all.take(count).toList();
    }
    // loop：循环取满 count
    final result = <AdCreative>[];
    var i = 0;
    while (result.length < count) {
      result.add(all[i % all.length]);
      i++;
    }
    return result;
  }

  @override
  List<AdCreative> getByCollection(String collectionId) =>
      _enabledByCollection(collectionId);

  /// 取某集合下全部已启用素材，按集合 creativeIds 顺序。
  List<AdCreative> _enabledByCollection(String collectionId) {
    final col = collections.where((c) => c.id == collectionId).firstOrNull;
    if (col == null) return <AdCreative>[];
    final byId = {for (final c in creatives) c.id: c};
    return col.creativeIds
        .where((id) => byId[id]?.enabled ?? false)
        .map((id) => byId[id]!)
        .toList();
  }
}
```

> 说明：`firstOrNull` 来自 dart:core（Dart 3.0+，项目用 3.12）。`InMemoryAdRepository` 不依赖 GetStorage，纯内存，供 Task 5/6 测试注入。

- [ ] **Step 2: 写 pick 行为测试**

`test/ad_engine/ad_repository_test.dart`（先只测 InMemoryAdRepository 的 pick/getByCollection，Task 7 加 GetStorage 实现的持久化测试）：

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/ad/ad_repository.dart';
import 'package:kids_tv/data/models/ad_collection.dart';
import 'package:kids_tv/data/models/ad_creative.dart';

void main() {
  /// 构造含 3 条素材（1 条禁用）、1 个集合引用其中 2 条启用素材的仓储。
  InMemoryAdRepository buildRepo() {
    return InMemoryAdRepository(
      creatives: const [
        AdCreative(id: 'a1', title: 'A1', assetPath: 'p1'),
        AdCreative(id: 'a2', title: 'A2', assetPath: 'p2'),
        AdCreative(id: 'a3', title: 'A3', assetPath: 'p3', enabled: false),
      ],
      collections: const [
        AdCollection(id: 'col', name: 'C', creativeIds: ['a1', 'a2', 'a3']),
      ],
    );
  }

  group('InMemoryAdRepository.pick', () {
    test('loop=false 取 min(count, 可用数)', () {
      final repo = buildRepo();
      // 集合引用 3 个但 a3 禁用 → 启用 2 条；要 5 条但 loop=false → 只返 2
      final picked = repo.pick('col', 5, false);
      expect(picked.length, 2);
      expect(picked.map((c) => c.id), ['a1', 'a2']);
    });

    test('loop=true 不足则从头循环取满', () {
      final repo = buildRepo();
      // 启用 2 条，要 5 条 loop=true → [a1, a2, a1, a2, a1]
      final picked = repo.pick('col', 5, true);
      expect(picked.length, 5);
      expect(picked.map((c) => c.id), ['a1', 'a2', 'a1', 'a2', 'a1']);
    });

    test('count=0 返回空', () {
      expect(buildRepo().pick('col', 0, true), isEmpty);
    });

    test('集合不存在返回空', () {
      expect(buildRepo().pick('nope', 3, true), isEmpty);
    });

    test('跳过禁用素材', () {
      final repo = buildRepo();
      // 集合引用 a3 但 a3 禁用，pick 结果不应含 a3
      final picked = repo.pick('col', 10, true);
      expect(picked.any((c) => c.id == 'a3'), false);
    });
  });

  group('InMemoryAdRepository.getByCollection', () {
    test('返回集合下全部已启用素材', () {
      final all = buildRepo().getByCollection('col');
      expect(all.length, 2);
      expect(all.map((c) => c.id), ['a1', 'a2']);
    });

    test('集合不存在返回空', () {
      expect(buildRepo().getByCollection('nope'), isEmpty);
    });
  });
}
```

- [ ] **Step 3: 运行测试验证通过**

```bash
flutter test test/ad_engine/ad_repository_test.dart
```

Expected: 全部 7 个测试 PASS。

- [ ] **Step 4: 静态分析**

```bash
flutter analyze lib/data/ad/ test/ad_engine/
```

Expected: `No issues found!`

- [ ] **Step 5: 提交**

```bash
git add lib/data/ad/ad_repository.dart test/ad_engine/ad_repository_test.dart
git commit -m "feat: 添加 AdRepository 接口与 InMemoryAdRepository（编排层 mock 基础）与测试"
```

---

### Task 5: AdBreakPlanner（4 插入点策略）

**Files:**
- Create: `lib/data/ad/ad_break_planner.dart`
- Test: `test/ad_engine/ad_break_planner_test.dart`

**Interfaces:**
- Consumes: `ScheduleRuleSet`/`AdBreakRule`/`AdBreakType`（Phase 1）、`AdRepository`（Task 4）、`MediaSegment`/`PlaybackContext`（Task 3）。
- Produces: `AdBreakPlanner`（抽象）+ `DefaultAdBreakPlanner`。签名：
  - `List<MediaSegment> planPreroll(ScheduleRuleSet rule)`
  - `List<MediaSegment> checkMidroll(PlaybackContext ctx, ScheduleRuleSet rule)`
  - `List<MediaSegment> planInterroll(ScheduleRuleSet rule)`
- Task 6（EndScreenResolver）与本 task 共享 `_toAdSegment` 转换逻辑。

- [ ] **Step 1: 写失败测试**

`test/ad_engine/ad_break_planner_test.dart`：

```dart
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
      final ctx = PlaybackContext(
        currentEpisodeId: 'ep1',
        episodeIndex: 0,
        plannedEpisodeCount: 2,
        positionInEpisode: const Duration(minutes: 5),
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
      final ctx = PlaybackContext(
        currentEpisodeId: 'ep1',
        episodeIndex: 0,
        plannedEpisodeCount: 2,
        positionInEpisode: const Duration(minutes: 4),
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
      final ctx = PlaybackContext(
        currentEpisodeId: 'ep1',
        episodeIndex: 0,
        plannedEpisodeCount: 2,
        positionInEpisode: const Duration(minutes: 5),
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
      final ctx = PlaybackContext(
        currentEpisodeId: 'ep1',
        episodeIndex: 0,
        plannedEpisodeCount: 2,
        positionInEpisode: const Duration(minutes: 10),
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
      final ctx = PlaybackContext(
        currentEpisodeId: 'ep1',
        episodeIndex: 0,
        plannedEpisodeCount: 2,
        positionInEpisode: const Duration(minutes: 5),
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
      final ctx = PlaybackContext(
        currentEpisodeId: 'ep1',
        episodeIndex: 0,
        plannedEpisodeCount: 2,
        positionInEpisode: const Duration(minutes: 30),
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
      final ctx = PlaybackContext(
        currentEpisodeId: 'ep1',
        episodeIndex: 0,
        plannedEpisodeCount: 2,
        positionInEpisode: const Duration(minutes: 5),
        progressFraction: 0.5,
        phase: PlaybackPhase.preroll, // 非正片阶段
      );
      expect(planner.checkMidroll(ctx, rule), isEmpty);
    });
  });
}
```

- [ ] **Step 2: 运行测试验证失败**

```bash
flutter test test/ad_engine/ad_break_planner_test.dart
```

Expected: FAIL，`DefaultAdBreakPlanner` 未定义。

- [ ] **Step 3: 写 AdBreakPlanner 抽象 + DefaultAdBreakPlanner 实现**

`lib/data/ad/ad_break_planner.dart`：

```dart
import '../models/ad_break_type.dart';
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
```

> 注意：需要在文件顶部 import `'../models/ad_creative.dart'`（`_toAdSegment` 用 `AdCreative` 强类型）。策略层 import 模型不构成循环依赖。

- [ ] **Step 4: 运行测试验证通过**

```bash
flutter test test/ad_engine/ad_break_planner_test.dart
```

Expected: 全部测试 PASS。若 midroll 的 `intervalMinutes` 周期触发测试失败（`%  == 0` 边界），检查 `inMinutes` 计算与测试用例是否一致。

- [ ] **Step 5: 静态分析**

```bash
flutter analyze lib/data/ad/ test/ad_engine/
```

Expected: `No issues found!`

- [ ] **Step 6: 提交**

```bash
git add lib/data/ad/ad_break_planner.dart test/ad_engine/ad_break_planner_test.dart
git commit -m "feat: 添加 AdBreakPlanner（4 插入点策略，含循环与 midroll 阈值）与测试"
```

---

### Task 6: EndScreenResolver（片尾花屏兜底）

**Files:**
- Create: `lib/data/ad/end_screen_resolver.dart`
- Test: `test/ad_engine/end_screen_resolver_test.dart`

**Interfaces:**
- Consumes: `ScheduleRuleSet`/`AdBreakType`（Phase 1）、`AdRepository`（Task 4）、`MediaSegment`（Task 3）、`assets/videos/snow_fallback.mp4`（Task 2）。
- Produces: `EndScreenResolver`。签名：
  - `List<MediaSegment> resolve(ScheduleRuleSet rule)` —— 有 postroll 配置则用广告；无配置返回花屏兜底单片段（isLooping=true）。

- [ ] **Step 1: 写失败测试**

`test/ad_engine/end_screen_resolver_test.dart`：

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/ad/ad_repository.dart';
import 'package:kids_tv/data/ad/end_screen_resolver.dart';
import 'package:kids_tv/data/models/ad_break_type.dart';
import 'package:kids_tv/data/models/ad_collection.dart';
import 'package:kids_tv/data/models/ad_creative.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/media_segment.dart';
import 'package:kids_tv/data/models/schedule_rule_set.dart';

void main() {
  group('EndScreenResolver', () {
    test('有 postroll 配置（enabled + collectionId）→ 用集合内广告', () {
      final repo = InMemoryAdRepository(
        creatives: const [
          AdCreative(id: 'e1', title: 'E1', assetPath: 'ad/e1.mp4'),
          AdCreative(id: 'e2', title: 'E2', assetPath: 'ad/e2.mp4'),
        ],
        collections: const [
          AdCollection(id: 'col_end', name: '片尾', creativeIds: ['e1', 'e2']),
        ],
      );
      final resolver = EndScreenResolver(adRepository: repo);
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.postroll: AdBreakRule(
            type: AdBreakType.postroll,
            enabled: true,
            collectionId: 'col_end',
          ),
        },
      );
      final segs = resolver.resolve(rule);
      expect(segs.length, 2);
      expect(segs.every((s) => s.kind == SegmentKind.ad), true);
    });

    test('无 postroll 配置 → 花屏兜底（单片段 isLooping=true）', () {
      final repo = InMemoryAdRepository(creatives: const [], collections: const []);
      final resolver = EndScreenResolver(adRepository: repo);
      const rule = ScheduleRuleSet(dateType: DateType.weekday);
      final segs = resolver.resolve(rule);
      expect(segs.length, 1);
      expect(segs.single.kind, SegmentKind.endScreen);
      expect(segs.single.isLooping, true);
      expect(segs.single.assetPath, 'assets/videos/snow_fallback.mp4');
    });

    test('postroll disabled → 花屏兜底', () {
      final repo = InMemoryAdRepository(
        creatives: const [AdCreative(id: 'e1', title: 'E1', assetPath: 'p')],
        collections: const [AdCollection(id: 'c', name: 'n', creativeIds: ['e1'])],
      );
      final resolver = EndScreenResolver(adRepository: repo);
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.postroll: AdBreakRule(
            type: AdBreakType.postroll,
            enabled: false, // 禁用
            collectionId: 'c',
          ),
        },
      );
      final segs = resolver.resolve(rule);
      expect(segs.single.kind, SegmentKind.endScreen);
      expect(segs.single.assetPath, 'assets/videos/snow_fallback.mp4');
    });

    test('postroll enabled 但 collectionId 为空 → 花屏兜底', () {
      final repo = InMemoryAdRepository(creatives: const [], collections: const []);
      final resolver = EndScreenResolver(adRepository: repo);
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.postroll: AdBreakRule(
            type: AdBreakType.postroll,
            enabled: true,
            // collectionId 为空
          ),
        },
      );
      final segs = resolver.resolve(rule);
      expect(segs.single.kind, SegmentKind.endScreen);
    });

    test('postroll 集合无素材 → 花屏兜底', () {
      final repo = InMemoryAdRepository(
        creatives: const [],
        collections: const [AdCollection(id: 'empty', name: '空')],
      );
      final resolver = EndScreenResolver(adRepository: repo);
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.postroll: AdBreakRule(
            type: AdBreakType.postroll,
            enabled: true,
            collectionId: 'empty',
          ),
        },
      );
      final segs = resolver.resolve(rule);
      expect(segs.single.kind, SegmentKind.endScreen);
    });
  });
}
```

- [ ] **Step 2: 运行测试验证失败**

```bash
flutter test test/ad_engine/end_screen_resolver_test.dart
```

Expected: FAIL，`EndScreenResolver` 未定义。

- [ ] **Step 3: 写 EndScreenResolver**

`lib/data/ad/end_screen_resolver.dart`：

```dart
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
```

- [ ] **Step 4: 运行测试验证通过**

```bash
flutter test test/ad_engine/end_screen_resolver_test.dart
```

Expected: 全部 5 个测试 PASS。

- [ ] **Step 5: 静态分析**

```bash
flutter analyze lib/data/ad/ test/ad_engine/
```

Expected: `No issues found!`

- [ ] **Step 6: 提交**

```bash
git add lib/data/ad/end_screen_resolver.dart test/ad_engine/end_screen_resolver_test.dart
git commit -m "feat: 添加 EndScreenResolver（片尾花屏兜底，无广告配置时用 snow_fallback）与测试"
```

---

### Task 7: GetStorageAdRepository（GetStorage 持久化实现）

**Files:**
- Create: `lib/data/ad/get_storage_ad_repository.dart`
- Modify: `test/ad_engine/ad_repository_test.dart`（追加 GetStorage 持久化测试）

**Interfaces:**
- Consumes: `AdRepository` 接口（Task 4）、`AdCreative`/`AdCollection`（Task 3）、GetStorage（容器 `kids_tv`）。
- Produces: `GetStorageAdRepository implements AdRepository`。签名：
  - `GetStorageAdRepository(GetStorage box)` —— 构造接收 GetStorage 实例（便于测试注入独立容器）
  - `Future<void> addCreative(AdCreative c)` / `updateCreative` / `removeCreative`
  - `Future<void> saveCollection(AdCollection c)` / `removeCollection`
  - `getCreatives()` / `getCollections()` / `pick()` / `getByCollection()` 从 Task 4 接口实现（读时反序列化）
- Phase 4 家长区会调用 CRUD 方法。

- [ ] **Step 1: 写 GetStorage 持久化失败测试**

修改 `test/ad_engine/ad_repository_test.dart`：先在**文件顶部补全 import**（与 Task 4 的 import 合并，去重），再在 `main()` 内的最后一个 `group` 之后**追加**下面的 `group('GetStorageAdRepository', ...)`（保留 Task 4 的 InMemoryAdRepository group 不动）。

文件顶部需要的完整 import（与 Task 4 合并去重后）：

```dart
import 'dart:io';

import 'package:flutter/services.dart' show MethodChannel, setMockMethodCallHandler;
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/ad/ad_repository.dart';
import 'package:kids_tv/data/ad/get_storage_ad_repository.dart';
import 'package:kids_tv/data/models/ad_collection.dart';
import 'package:kids_tv/data/models/ad_creative.dart';
import 'package:get_storage/get_storage.dart';
```

在 `main()` 末尾追加的 group：

```dart
  group('GetStorageAdRepository', () {
    const testBox = 'kids_tv_ad_test';
    late GetStorage box;

    setUp(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      // mock path_provider channel（与 Phase 1 Task 6 同款）
      setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async {
        final dir = await Directory.systemTemp.createTemp('gs_ad_test_');
        return dir.path;
      });
      await GetStorage.init(testBox);
      box = GetStorage(testBox);
      await box.erase();
    });

    tearDown(() async {
      await box.erase();
    });

    test('addCreative 后 getCreatives 返回该素材', () async {
      final repo = GetStorageAdRepository(box);
      const c = AdCreative(id: 'ad_1', title: 'T', assetPath: 'p', durationSeconds: 10);
      await repo.addCreative(c);
      final all = repo.getCreatives();
      expect(all.length, 1);
      expect(all.first.id, 'ad_1');
      expect(all.first.durationSeconds, 10);
    });

    test('saveCollection 后 pick 能取到素材', () async {
      final repo = GetStorageAdRepository(box);
      await repo.addCreative(const AdCreative(id: 'a1', title: 'A1', assetPath: 'p1'));
      await repo.addCreative(const AdCreative(id: 'a2', title: 'A2', assetPath: 'p2'));
      await repo.saveCollection(const AdCollection(id: 'col', name: 'C', creativeIds: ['a1', 'a2']));
      final picked = repo.pick('col', 2, false);
      expect(picked.length, 2);
      expect(picked.map((c) => c.id), ['a1', 'a2']);
    });

    test('removeCreative 后 getCreatives 不含该素材', () async {
      final repo = GetStorageAdRepository(box);
      await repo.addCreative(const AdCreative(id: 'a1', title: 'A1', assetPath: 'p1'));
      await repo.addCreative(const AdCreative(id: 'a2', title: 'A2', assetPath: 'p2'));
      await repo.removeCreative('a1');
      final all = repo.getCreatives();
      expect(all.length, 1);
      expect(all.first.id, 'a2');
    });

    test('重启模拟（新实例读同一容器）数据持久', () async {
      final repo1 = GetStorageAdRepository(box);
      await repo1.addCreative(const AdCreative(id: 'a1', title: 'A1', assetPath: 'p1'));
      // 模拟重启：用同一容器名新实例
      final repo2 = GetStorageAdRepository(box);
      expect(repo2.getCreatives().length, 1);
    });

    test('pick 集合不存在返回空', () {
      expect(GetStorageAdRepository(box).pick('nope', 3, true), isEmpty);
    });
  });
}
```

- [ ] **Step 2: 运行测试验证失败**

```bash
flutter test test/ad_engine/ad_repository_test.dart
```

Expected: FAIL，`GetStorageAdRepository` 未定义。

- [ ] **Step 3: 写 GetStorageAdRepository**

`lib/data/ad/get_storage_ad_repository.dart`：

```dart
import 'dart:convert';

import 'package:get_storage/get_storage.dart';

import '../models/ad_collection.dart';
import '../models/ad_creative.dart';
import 'ad_repository.dart';

/// AdRepository 的 GetStorage 实现（生产用容器 `kids_tv`）。
///
/// 素材与集合分别用 `ad_creatives` / `ad_collections` 键存储，
/// JSON 列表序列化。CRUD 写入后立即持久化。
class GetStorageAdRepository implements AdRepository {
  /// 构造。box 为已初始化的 GetStorage 容器。
  GetStorageAdRepository(this.box);

  final GetStorage box;

  static const String _creativesKey = 'ad_creatives';
  static const String _collectionsKey = 'ad_collections';

  // —— AdCreative CRUD ——
  @override
  List<AdCreative> getCreatives() {
    final raw = box.read<String>(_creativesKey);
    if (raw == null) return <AdCreative>[];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => AdCreative.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// 新增素材。
  Future<void> addCreative(AdCreative c) async {
    final all = getCreatives()..add(c);
    await _writeCreatives(all);
  }

  /// 更新素材（按 id 替换）。
  Future<void> updateCreative(AdCreative c) async {
    final all = getCreatives();
    final i = all.indexWhere((e) => e.id == c.id);
    if (i >= 0) all[i] = c;
    await _writeCreatives(all);
  }

  /// 删除素材（按 id）。⚠️ 删除前应检查引用（家长区 UI 在 Phase 4 处理）。
  Future<void> removeCreative(String id) async {
    final all = getCreatives().where((e) => e.id != id).toList();
    await _writeCreatives(all);
  }

  // —— AdCollection CRUD ——
  @override
  List<AdCollection> getCollections() {
    final raw = box.read<String>(_collectionsKey);
    if (raw == null) return <AdCollection>[];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => AdCollection.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// 保存集合（新增或按 id 替换）。
  Future<void> saveCollection(AdCollection c) async {
    final all = getCollections();
    final i = all.indexWhere((e) => e.id == c.id);
    if (i >= 0) {
      all[i] = c;
    } else {
      all.add(c);
    }
    await _writeCollections(all);
  }

  /// 删除集合（按 id）。
  Future<void> removeCollection(String id) async {
    final all = getCollections().where((e) => e.id != id).toList();
    await _writeCollections(all);
  }

  // —— pick / getByCollection（复用内存逻辑）——
  @override
  List<AdCreative> pick(String collectionId, int count, bool loop) {
    final all = _enabledByCollection(collectionId);
    if (all.isEmpty || count <= 0) return <AdCreative>[];
    if (!loop) return all.take(count).toList();
    final result = <AdCreative>[];
    var i = 0;
    while (result.length < count) {
      result.add(all[i % all.length]);
      i++;
    }
    return result;
  }

  @override
  List<AdCreative> getByCollection(String collectionId) =>
      _enabledByCollection(collectionId);

  // —— 内部 ——
  List<AdCreative> _enabledByCollection(String collectionId) {
    final col = getCollections().where((c) => c.id == collectionId).firstOrNull;
    if (col == null) return <AdCreative>[];
    final byId = {for (final c in getCreatives()) c.id: c};
    return col.creativeIds
        .where((id) => byId[id]?.enabled ?? false)
        .map((id) => byId[id]!)
        .toList();
  }

  Future<void> _writeCreatives(List<AdCreative> all) async {
    await box.write(
      _creativesKey,
      jsonEncode(all.map((c) => c.toJson()).toList()),
    );
  }

  Future<void> _writeCollections(List<AdCollection> all) async {
    await box.write(
      _collectionsKey,
      jsonEncode(all.map((c) => c.toJson()).toList()),
    );
  }
}
```

- [ ] **Step 4: 运行测试验证通过**

```bash
flutter test test/ad_engine/ad_repository_test.dart
```

Expected: 全部测试 PASS（InMemory 7 + GetStorage 5 = 12）。

- [ ] **Step 5: 静态分析**

```bash
flutter analyze lib/data/ad/ test/ad_engine/
```

Expected: `No issues found!`

- [ ] **Step 6: 提交**

```bash
git add lib/data/ad/get_storage_ad_repository.dart test/ad_engine/ad_repository_test.dart
git commit -m "feat: 添加 GetStorageAdRepository（GetStorage 持久化广告素材/集合）与测试"
```

---

### Task 8: 全量回归 + 集成测试

**Files:**
- Create: `test/ad_engine/integration_test.dart`（编排层与规则集的端到端集成）

**Interfaces:**
- Consumes: Task 5/6/7 全部。
- Produces: 集成测试，验证"规则集 → planner/resolver → MediaSegment 列表"完整链路；全量 `flutter test` + `flutter analyze` 绿。

- [ ] **Step 1: 写集成测试**

`test/ad_engine/integration_test.dart`：

```dart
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
      final midCtx = PlaybackContext(
        currentEpisodeId: 'ep1',
        episodeIndex: 0,
        plannedEpisodeCount: 3,
        positionInEpisode: const Duration(minutes: 5),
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
      final ctx = PlaybackContext(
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
```

- [ ] **Step 2: 运行集成测试**

```bash
flutter test test/ad_engine/integration_test.dart
```

Expected: 全部 3 个测试 PASS。

- [ ] **Step 3: 全量回归**

```bash
flutter test
flutter analyze
```

Expected: 全部测试 PASS（Phase 1 的 35 + Phase 2 本期全部测试），分析 `No issues found!`。

- [ ] **Step 4: 提交**

```bash
git add test/ad_engine/integration_test.dart
git commit -m "test: 添加广告编排层集成测试（preroll/midroll/interroll/postroll 协同）"
```

---

## Phase 2 完成验收标准

- [ ] `flutter analyze` 全项目无 issue
- [ ] `flutter test` 全部通过（Phase 1 + Phase 2）
- [ ] `AdBreakPlanner`：4 插入点的 enabled/count/循环/midroll 阈值（百分比优先于周期）各分支正确
- [ ] `EndScreenResolver`：有 postroll 配置（enabled + collectionId + 集合非空）→ 广告；否则 → 花屏兜底（isLooping=true）
- [ ] `AdRepository` 接口 + `InMemoryAdRepository`（pick 循环/不循环、跳过禁用）+ `GetStorageAdRepository`（CRUD 持久化往返一致）
- [ ] `assets/videos/snow_fallback.mp4` 存在且可被 EndScreenResolver 引用
- [ ] 集成测试验证完整链路（规则集 → planner/resolver → MediaSegment）

## 后续阶段（另写计划，不在本期）

- **Phase 3**：播放器编排（`PlaybackController` 状态机 + media_kit 接线，消费本期产出的 `MediaSegment`）
- **Phase 4**：家长区 CRUD UI（PIN + 4 个管理页，调本期的 `AdRepository` CRUD）
