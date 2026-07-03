# Kids TV — 播放器编排 Phase 3 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 补齐内容数据层（Episode/Show/Category 模型 + ContentRepository + ProgressRepository + sample seed），建立 `PlaybackController` 播放状态机，接 media_kit，跑通"片头广告 → 正片 → 集间广告 → 片尾花屏循环"的完整链路，macOS 实跑验收。

**Architecture:** Feature-first 分层。新增内容模型落 `lib/data/models`，内容/进度仓储落 `lib/data/content`、`lib/data/progress`，播放编排落 `lib/features/player`。`PlaybackController` 用 `Queue<MediaSegment>` + 播放完成回调驱动状态机，消费 Phase 2 的 `AdBreakPlanner`/`EndScreenResolver` 产出片段。media_kit Player 通过抽象接口注入便于单测 mock。

**Tech Stack:** Flutter 3.44.4 (Dart 3.12.2), freezed 3.2.5 + freezed_annotation 3.1.0, json_serializable 6.14.0 + json_annotation 4.12.0, build_runner 2.15.0, get 4.7.3, get_storage 2.1.1, media_kit 1.2.6 + media_kit_video 2.0.1, ffmpeg 8.0.1（生成 sample.mp4）。

## Global Constraints

- **目标平台**：macOS（本期需 macOS 实跑验收完整播放链路）。
- **状态管理 / DI**：统一 `get`；禁止 provider/riverpod/bloc。
- **本地存储**：`get_storage`，容器名固定 `kids_tv`；测试用独立容器。
- **MediaKit 初始化**：必须在创建任何 `Player` 前调用 `MediaKit.ensureInitialized()`（已在 `main.dart` 完成，本期不改初始化顺序）。
- **视频资源**：通过 `asset://<path>` scheme 打开（如 `asset://assets/videos/sample.mp4`）。
- **freezed 3.x 语法强制**（Phase 1/2 教训）：所有 `@freezed` 类必须 `abstract class X with _$X`。
- **目录结构**：`lib/data/models`（共享模型）、`lib/data/content`（内容仓储）、`lib/data/progress`（进度仓储）、`lib/features/player`（播放编排）。
- **TDD 强制**（AGENTS.md）：每个逻辑类先写失败测试，再写实现。
- **删除需授权**（AGENTS.md）：任何删除操作必须先征得用户同意。
- **lint**：`prefer_const_constructors`、`prefer_const_literals_to_create_immutables`、`avoid_print`；禁止 `print()`，用 `debugPrint`；能 `const` 一律加。
- **注释**：公开 API/模型/复杂方法必须有中文 `///` 文档注释。
- **Git 提交**：每个 task 结束提交一次，`feat:`/`test:`/`chore:` 前缀 + 中文描述。**stage 时只 `git add` 本 task 文件**，不要 `git add -A`。
- **零网络依赖**。

## Scope Note（Phase 3 边界 + 补齐依赖）

Phase 3 的 `PlaybackController`（spec §5）依赖 Episode 模型、ProgressRepository、sample.mp4，这些属 initial-scaffold 计划但尚未做。本计划**先补齐这些依赖**（Task 2-4），再做 PlaybackController（Task 5-7）。

- **本期产出**：Episode/Show/Category 模型、ContentRepository（读 assets JSON）、ProgressRepository（GetStorage）、sample.mp4 seed、PlaybackController 状态机、MediaKitPlayerAdapter（封装 media_kit Player 便于测试）、播放页接线 + macOS 实跑。
- **依赖 Phase 1**：`ScheduleRuleSet`、`ShowPlan`、`ScheduleEngine`。
- **依赖 Phase 2**：`AdBreakPlanner`、`EndScreenResolver`、`AdRepository`、`MediaSegment`、`PlaybackContext`/`PlaybackPhase`。
- **不在本期**：家长区 CRUD UI（Phase 4）、真实节目内容填充（继续用 sample.mp4）、片头/广告跳过策略 UI（skipPolicy 不做）。
- **本期不删除**旧 `lib/app/modules/player/` 骨架代码（删除需授权）；新播放页落 `lib/features/player/`，旧代码留待后续迁移。

## File Structure

```
kids-tv/
├── assets/
│   ├── videos/sample.mp4                         # Task 2（测试用正片 mp4）
│   └── content/shows.json                        # Task 2（Mock 节目元数据）
├── test/
│   ├── data/models/content_models_test.dart      # Task 3
│   ├── data/content_repository_test.dart         # Task 4
│   ├── data/progress_repository_test.dart        # Task 4
│   └── player/
│       └── playback_controller_test.dart         # Task 6
└── lib/
    ├── data/
    │   ├── models/
    │   │   ├── episode.dart                      # Task 3（freezed）
    │   │   ├── show.dart                         # Task 3（freezed，含 ShowAttributes）
    │   │   └── category.dart                     # Task 3（freezed）
    │   ├── content/
    │   │   └── content_repository.dart           # Task 4（读 assets JSON）
    │   └── progress/
    │       └── progress_repository.dart          # Task 4（GetStorage 持久化进度）
    └── features/
        └── player/
            ├── media_player.dart                 # Task 5（抽象 Player 接口 + media_kit 实现）
            ├── playback_controller.dart          # Task 6（状态机）
            └── playback_view.dart                # Task 7（播放页 UI + 接线）
```

**职责边界：**
- `lib/data/models`：纯数据，freezed 生成。
- `lib/data/content`：内容仓储，读 assets/content/*.json。
- `lib/data/progress`：进度仓储，GetStorage 持久化。
- `lib/features/player/media_player.dart`：抽象 `MediaPlayer` 接口（open/seek/position stream/completed stream/dispose）+ `MediaKitPlayer` 实现。**关键：把 media_kit 的 Player 包装成接口，便于 PlaybackController 单测注入 fake**。
- `lib/features/player/playback_controller.dart`：状态机 + 待播队列，消费 `AdBreakPlanner`/`EndScreenResolver`。
- `lib/features/player/playback_view.dart`：UI，Obx 读 controller 状态。

---

### Task 1: 验证 Phase 2 基线绿色 + 切分支

**Files:** 无新增（只读验证）

- [ ] **Step 1: 确认在 main 且基线绿**

```bash
cd /Users/eskyfun/develop/private_project/kids-tv
git branch --show-current   # 期望 main
flutter test                # 期望 77/77 PASS
flutter analyze             # 期望 No issues found!
```

- [ ] **Step 2: 切出 feature 分支**

```bash
git checkout -b feat/player-phase3
git rev-parse HEAD          # 记为 BASE
```

无提交。

---

### Task 2: 内容种子（sample.mp4 + shows.json）

**Files:**
- Create: `assets/videos/sample.mp4`
- Create: `assets/content/shows.json`

**Interfaces:**
- Consumes: ffmpeg、Phase 1 的 `Show`/`Episode` JSON schema（Task 3 定义，本 task 先写 JSON 对齐）。
- Produces: 一个可播放的正片 mp4 + 2 个节目（各 3 集）的元数据 JSON，供 Task 4 ContentRepository 加载、Task 7 实跑播放。

- [ ] **Step 1: 生成 sample.mp4（10 秒纯色，全平台可播）**

```bash
cd /Users/eskyfun/develop/private_project/kids-tv
ffmpeg -f lavfi -i "color=c=0x4A90E2:s=320x240:d=10:r=30" \
  -c:v libx264 -pix_fmt yuv420p -profile:v baseline -movflags +faststart \
  assets/videos/sample.mp4 -y -loglevel error
ls -la assets/videos/sample.mp4
ffprobe -v error -show_entries format=duration assets/videos/sample.mp4
```

Expected: 文件生成、duration=10.0。> 说明：纯蓝底 10 秒，作为每集正片的占位。

- [ ] **Step 2: 写 shows.json（2 个节目，各 3 集，字段对齐 Task 3 模型）**

`assets/content/shows.json`：

```json
{
  "shows": [
    {
      "id": "show_babybus",
      "title": "奇妙儿歌",
      "cover": "assets/images/placeholder.png",
      "ageRange": "2-4",
      "attributes": { "skippableIntro": true, "adsEnabled": false },
      "episodes": [
        { "id": "ep_babybus_1", "showId": "show_babybus", "index": 1, "title": "第一集：小星星", "assetPath": "assets/videos/sample.mp4", "durationSeconds": 10 },
        { "id": "ep_babybus_2", "showId": "show_babybus", "index": 2, "title": "第二集：两只老虎", "assetPath": "assets/videos/sample.mp4", "durationSeconds": 10 },
        { "id": "ep_babybus_3", "showId": "show_babybus", "index": 3, "title": "第三集：找朋友", "assetPath": "assets/videos/sample.mp4", "durationSeconds": 10 }
      ]
    },
    {
      "id": "show_english",
      "title": "英语启蒙",
      "cover": "assets/images/placeholder.png",
      "ageRange": "3-6",
      "attributes": { "skippableIntro": true, "adsEnabled": false },
      "episodes": [
        { "id": "ep_english_1", "showId": "show_english", "index": 1, "title": "ABC 字母歌", "assetPath": "assets/videos/sample.mp4", "durationSeconds": 10 },
        { "id": "ep_english_2", "showId": "show_english", "index": 2, "title": "数字 123", "assetPath": "assets/videos/sample.mp4", "durationSeconds": 10 },
        { "id": "ep_english_3", "showId": "show_english", "index": 3, "title": "颜色 Colors", "assetPath": "assets/videos/sample.mp4", "durationSeconds": 10 }
      ]
    }
  ]
}
```

- [ ] **Step 3: 确认 assets 已声明**

```bash
grep -A4 "^  assets:" pubspec.yaml
```

确认含 `- assets/content/` 与 `- assets/videos/`（均已声明）。

- [ ] **Step 4: 提交**

```bash
git add assets/videos/sample.mp4 assets/content/shows.json
git commit -m "chore: 添加内容种子（sample.mp4 + shows.json Mock 节目元数据）"
```

---

### Task 3: 内容数据模型（Episode/Show/Category）

**Files:**
- Create: `lib/data/models/episode.dart`
- Create: `lib/data/models/show.dart`（含 `ShowAttributes`）
- Create: `lib/data/models/category.dart`
- Test: `test/data/models/content_models_test.dart`

**Interfaces:**
- Consumes: Task 2 的 JSON schema（字段名严格对齐）。
- Produces: 内容模型 + `fromJson`/`toJson`。Task 4（ContentRepository）、Task 6（PlaybackController）使用。
- **类型契约：**
  - `Episode({required String id, required String showId, required int index, required String title, required String assetPath, int durationSeconds})`
  - `ShowAttributes({bool skippableIntro, bool adsEnabled})`
  - `Show({required String id, required String title, required String cover, required String ageRange, ShowAttributes attributes, List<Episode> episodes})`
  - `Category({required String id, required String name, required String icon, List<String> showIds})`

- [ ] **Step 1: 写 episode.dart（freezed 3.x）**

`lib/data/models/episode.dart`：

```dart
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
```

- [ ] **Step 2: 写 show.dart（含 ShowAttributes + nested Episode）**

`lib/data/models/show.dart`：

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

import 'episode.dart';

part 'show.freezed.dart';
part 'show.g.dart';

/// 节目属性。
@freezed
abstract class ShowAttributes with _$ShowAttributes {
  const factory ShowAttributes({
    @Default(true) bool skippableIntro,
    @Default(false) bool adsEnabled,
  }) = _ShowAttributes;

  factory ShowAttributes.fromJson(Map<String, dynamic> json) =>
      _$ShowAttributesFromJson(json);
}

/// 节目系列（含多集）。
@freezed
abstract class Show with _$Show {
  const factory Show({
    required String id,
    required String title,
    required String cover,
    required String ageRange,
    @Default(ShowAttributes()) ShowAttributes attributes,
    @Default(<Episode>[]) List<Episode> episodes,
  }) = _Show;

  factory Show.fromJson(Map<String, dynamic> json) => _$ShowFromJson(json);
}
```

- [ ] **Step 3: 写 category.dart**

`lib/data/models/category.dart`：

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'category.freezed.dart';
part 'category.g.dart';

/// 节目分类。
@freezed
abstract class Category with _$Category {
  const factory Category({
    required String id,
    required String name,
    required String icon,
    @Default(<String>[]) List<String> showIds,
  }) = _Category;

  factory Category.fromJson(Map<String, dynamic> json) =>
      _$CategoryFromJson(json);
}
```

- [ ] **Step 4: 运行 build_runner**

```bash
dart run build_runner build --delete-conflicting-outputs
```

Expected: `Succeeded ...`。检查 3 个模型各生成 `.freezed.dart` + `.g.dart`（`Show` 的生成文件含 nested Episode/ShowAttributes 序列化，依赖 `build.yaml` 的 `explicit_to_json: true`，已配）。

- [ ] **Step 5: 静态分析**

```bash
flutter analyze lib/data/models/
```

Expected: `No issues found!`

- [ ] **Step 6: 写模型往返测试**

`test/data/models/content_models_test.dart`：

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/models/category.dart';
import 'package:kids_tv/data/models/episode.dart';
import 'package:kids_tv/data/models/show.dart';

void main() {
  group('Episode', () {
    test('fromJson 解析', () {
      final ep = Episode.fromJson(const {
        'id': 'ep_1',
        'showId': 'show_1',
        'index': 1,
        'title': '测试集',
        'assetPath': 'assets/videos/sample.mp4',
        'durationSeconds': 10,
      });
      expect(ep.id, 'ep_1');
      expect(ep.durationSeconds, 10);
    });

    test('往返一致', () {
      const ep = Episode(
        id: 'ep_1', showId: 'show_1', index: 1,
        title: 't', assetPath: 'p', durationSeconds: 5,
      );
      expect(Episode.fromJson(ep.toJson()), ep);
    });
  });

  group('Show', () {
    test('含 nested episodes 与 attributes', () {
      final s = Show.fromJson(const {
        'id': 'show_1', 'title': '节目', 'cover': 'c', 'ageRange': '2-4',
        'attributes': {'skippableIntro': true, 'adsEnabled': false},
        'episodes': [
          {'id': 'ep_1', 'showId': 'show_1', 'index': 1, 'title': 't',
           'assetPath': 'p', 'durationSeconds': 10},
        ],
      });
      expect(s.episodes.length, 1);
      expect(s.attributes.skippableIntro, true);
    });

    test('往返一致（含 nested）', () {
      const s = Show(
        id: 's1', title: 'T', cover: 'c', ageRange: '2-4',
        episodes: [Episode(id: 'e1', showId: 's1', index: 1, title: 't', assetPath: 'p')],
      );
      final rt = Show.fromJson(s.toJson());
      expect(rt, s);
      expect(rt.episodes.first.id, 'e1');
    });
  });

  group('Category', () {
    test('往返一致', () {
      const c = Category(id: 'cat', name: '儿歌', icon: '🎵', showIds: ['s1', 's2']);
      expect(Category.fromJson(c.toJson()), c);
    });
  });
}
```

- [ ] **Step 7: 运行测试**

```bash
flutter test test/data/models/content_models_test.dart
```

Expected: 全部 PASS。

- [ ] **Step 8: 提交**

```bash
git add lib/data/models/episode.dart lib/data/models/episode.freezed.dart lib/data/models/episode.g.dart \
  lib/data/models/show.dart lib/data/models/show.freezed.dart lib/data/models/show.g.dart \
  lib/data/models/category.dart lib/data/models/category.freezed.dart lib/data/models/category.g.dart \
  test/data/models/content_models_test.dart
git commit -m "feat: 添加内容数据模型（Episode/Show/Category）与测试"
```

---

### Task 4: ContentRepository + ProgressRepository

**Files:**
- Create: `lib/data/content/content_repository.dart`
- Create: `lib/data/progress/progress_repository.dart`
- Test: `test/data/content_repository_test.dart`
- Test: `test/data/progress_repository_test.dart`

**Interfaces:**
- Consumes: Task 3 模型、Task 2 JSON、GetStorage。
- Produces:
  - `ContentRepository`：`Future<List<Show>> loadShows()`（读 assets/content/shows.json，带缓存）、`Episode? findEpisode(String id)`、`List<Episode> episodesForShow(String showId)`。
  - `ProgressRepository`：`WatchProgress? get(String episodeId)`、`Future<void> save(WatchProgress p)`、`Future<void> clear(String episodeId)`。`WatchProgress({required String episodeId, required int positionSeconds, DateTime? updatedAt, bool completed})`（新增 freezed 模型，在本 task 内建）。

- [ ] **Step 1: 写 WatchProgress 模型**

`lib/data/models/watch_progress.dart`：

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'watch_progress.freezed.dart';
part 'watch_progress.g.dart';

/// 单集观看进度。
@freezed
abstract class WatchProgress with _$WatchProgress {
  const factory WatchProgress({
    required String episodeId,
    required int positionSeconds,
    DateTime? updatedAt,
    @Default(false) bool completed,
  }) = _WatchProgress;

  factory WatchProgress.fromJson(Map<String, dynamic> json) =>
      _$WatchProgressFromJson(json);
}
```

- [ ] **Step 2: 写 ContentRepository**

`lib/data/content/content_repository.dart`：

```dart
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/episode.dart';
import '../models/show.dart';

/// 节目内容仓储：唯一访问 Show/Episode 的出口。
///
/// 从 assets/content/shows.json 加载（带内存缓存）。
class ContentRepository {
  List<Show>? _showsCache;

  /// 加载全部节目（首次读 assets，后续返回缓存）。
  Future<List<Show>> loadShows() async {
    _showsCache ??= await _loadFromAssets();
    return _showsCache!;
  }

  /// 按 id 查单集。
  Future<Episode?> findEpisode(String id) async {
    final shows = await loadShows();
    for (final s in shows) {
      final ep = s.episodes.where((e) => e.id == id).firstOrNull;
      if (ep != null) return ep;
    }
    return null;
  }

  /// 取某节目的全部集（按 index 排序）。
  Future<List<Episode>> episodesForShow(String showId) async {
    final shows = await loadShows();
    final s = shows.where((e) => e.id == showId).firstOrNull;
    if (s == null) return <Episode>[];
    return [...s.episodes]..sort((a, b) => a.index.compareTo(b.index));
  }

  /// 按 ShowPlan 组装今日要播的集列表。
  ///
  /// episodeIds 非空时按指定顺序取；否则按 index 顺序取前 episodeCount 集。
  Future<List<Episode>> collectForPlan({
    required String showId,
    required int episodeCount,
    List<String> episodeIds = const [],
  }) async {
    final all = await episodesForShow(showId);
    if (episodeIds.isNotEmpty) {
      final byId = {for (final e in all) e.id: e};
      return episodeIds.where((id) => byId.containsKey(id)).map((id) => byId[id]!).toList();
    }
    return all.take(episodeCount).toList();
  }

  Future<List<Show>> _loadFromAssets() async {
    final raw = await rootBundle.loadString('assets/content/shows.json');
    final list = jsonDecode(raw)['shows'] as List;
    return list.map((e) => Show.fromJson(e as Map<String, dynamic>)).toList();
  }
}
```

- [ ] **Step 3: 写 ProgressRepository（GetStorage）**

`lib/data/progress/progress_repository.dart`：

```dart
import 'dart:convert';

import 'package:get_storage/get_storage.dart';

import '../models/watch_progress.dart';

/// 观看进度仓储：用 GetStorage 持久化每集进度。
///
/// 构造接收 GetStorage 实例便于测试注入（生产用 `kids_tv` 容器）。
class ProgressRepository {
  ProgressRepository(this.box);

  final GetStorage box;

  static const String _prefix = 'progress_';

  /// 取某集进度；无记录返回 null。
  WatchProgress? get(String episodeId) {
    final raw = box.read<String>('$_prefix$episodeId');
    if (raw == null) return null;
    return WatchProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// 保存进度。
  Future<void> save(WatchProgress p) async {
    await box.write('$_prefix${p.episodeId}', jsonEncode(p.toJson()));
  }

  /// 清除某集进度。
  Future<void> clear(String episodeId) async {
    await box.remove('$_prefix$episodeId');
  }
}
```

- [ ] **Step 4: 运行 build_runner（生成 WatchProgress）**

```bash
dart run build_runner build --delete-conflicting-outputs
```

- [ ] **Step 5: 写 ContentRepository 测试**

`test/data/content_repository_test.dart`：

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/content/content_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ContentRepository', () {
    test('loadShows 加载 2 个节目', () async {
      final repo = ContentRepository();
      final shows = await repo.loadShows();
      expect(shows.length, 2);
      expect(shows.any((s) => s.id == 'show_babybus'), true);
    });

    test('episodesForShow 按集数排序', () async {
      final repo = ContentRepository();
      final eps = await repo.episodesForShow('show_english');
      expect(eps.length, 3);
      expect(eps.map((e) => e.index), [1, 2, 3]);
    });

    test('collectForPlan 按 index 取前 N 集', () async {
      final repo = ContentRepository();
      final eps = await repo.collectForPlan(showId: 'show_babybus', episodeCount: 2);
      expect(eps.length, 2);
      expect(eps.map((e) => e.index), [1, 2]);
    });

    test('collectForPlan 指定 episodeIds 按序取', () async {
      final repo = ContentRepository();
      final eps = await repo.collectForPlan(
        showId: 'show_babybus',
        episodeCount: 3,
        episodeIds: ['ep_babybus_3', 'ep_babybus_1'],
      );
      expect(eps.map((e) => e.index), [3, 1]);
    });

    test('findEpisode 跨节目查找', () async {
      final repo = ContentRepository();
      final ep = await repo.findEpisode('ep_english_2');
      expect(ep?.title, '数字 123');
    });

    test('未知节目返回空', () async {
      final repo = ContentRepository();
      expect(await repo.episodesForShow('nope'), isEmpty);
    });
  });
}
```

- [ ] **Step 6: 写 ProgressRepository 测试**

`test/data/progress_repository_test.dart`：

```dart
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:kids_tv/data/models/watch_progress.dart';
import 'package:kids_tv/data/progress/progress_repository.dart';

void main() {
  const testBox = 'kids_tv_progress_test';
  late GetStorage box;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async {
      final dir = await Directory.systemTemp.createTemp('gs_progress_test_');
      return dir.path;
    });
    await GetStorage.init(testBox);
    box = GetStorage(testBox);
    await box.erase();
  });

  tearDown(() async => box.erase());

  group('ProgressRepository', () {
    test('save 后 get 返回该进度', () async {
      final repo = ProgressRepository(box);
      final p = WatchProgress(episodeId: 'ep1', positionSeconds: 30, updatedAt: DateTime(2026, 7, 3));
      await repo.save(p);
      final got = repo.get('ep1');
      expect(got?.positionSeconds, 30);
      expect(got?.episodeId, 'ep1');
    });

    test('无记录返回 null', () {
      expect(ProgressRepository(box).get('nope'), isNull);
    });

    test('clear 后 get 返回 null', () async {
      final repo = ProgressRepository(box);
      await repo.save(WatchProgress(episodeId: 'ep1', positionSeconds: 5));
      await repo.clear('ep1');
      expect(repo.get('ep1'), isNull);
    });

    test('重启模拟（新实例）数据持久', () async {
      await ProgressRepository(box).save(const WatchProgress(episodeId: 'ep1', positionSeconds: 99));
      expect(ProgressRepository(box).get('ep1')?.positionSeconds, 99);
    });
  });
}
```

- [ ] **Step 7: 运行测试**

```bash
flutter test test/data/content_repository_test.dart test/data/progress_repository_test.dart
```

Expected: 全部 PASS（ContentRepo 6 + ProgressRepo 4 = 10）。

- [ ] **Step 8: 静态分析 + 提交**

```bash
flutter analyze lib/data/content/ lib/data/progress/ lib/data/models/watch_progress.dart
git add lib/data/models/watch_progress.dart lib/data/models/watch_progress.freezed.dart lib/data/models/watch_progress.g.dart \
  lib/data/content/content_repository.dart lib/data/progress/progress_repository.dart \
  test/data/content_repository_test.dart test/data/progress_repository_test.dart
git commit -m "feat: 添加 ContentRepository（assets JSON）、ProgressRepository（GetStorage）与 WatchProgress 模型"
```

---

### Task 5: MediaPlayer 抽象（封装 media_kit，便于测试 mock）

**Files:**
- Create: `lib/features/player/media_player.dart`

**Interfaces:**
- Consumes: media_kit `Player`。
- Produces: `MediaPlayer` 抽象接口 + `MediaKitPlayer` 实现 + `FakePlayer`（测试用）。签名：
  - `Future<void> open(String assetPath)` —— asset:// scheme 打开
  - `Future<void> play()` / `Future<void> pause()` / `Future<void> seek(Duration position)`
  - `Stream<Duration> get positionStream` / `Stream<bool> get completedStream` / `Stream<Duration> get durationStream`
  - `Duration get position` / `Duration get duration` / `bool get isPlaying`
  - `void dispose()`
- Task 6（PlaybackController）依赖此接口注入。

- [ ] **Step 1: 写 MediaPlayer 抽象 + MediaKitPlayer 实现 + FakePlayer**

`lib/features/player/media_player.dart`：

```dart
import 'dart:async';

import 'package:media_kit/media_kit.dart';

/// 播放器抽象接口，封装 media_kit Player 便于测试注入 fake。
///
/// PlaybackController 只依赖此接口，不直接持有 media_kit Player。
abstract class MediaPlayer {
  /// 打开资源（assetPath 用 asset:// scheme）。
  Future<void> open(String assetPath);

  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);

  /// 当前播放位置流（驱动 midroll 检查 + 时长统计）。
  Stream<Duration> get positionStream;

  /// 播放完成流（单段播完触发）。
  Stream<bool> get completedStream;

  /// 总时长流。
  Stream<Duration> get durationStream;

  /// 当前位置/总时长/是否在播（同步读）。
  Duration get position;
  Duration get duration;
  bool get isPlaying;

  void dispose();
}

/// media_kit Player 的适配实现。
class MediaKitPlayer implements MediaPlayer {
  MediaKitPlayer() : _player = Player();

  final Player _player;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<bool>? _completedSub;
  StreamController<Duration>? _posController;
  StreamController<bool>? _completedController;

  @override
  Future<void> open(String assetPath) async {
    await _player.open(Media('asset://$assetPath'));
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Stream<Duration> get positionStream => _player.stream.position;

  @override
  Stream<bool> get completedStream => _player.stream.completed;

  @override
  Stream<Duration> get durationStream => _player.stream.duration;

  @override
  Duration get position => _player.state.position;

  @override
  Duration get duration => _player.state.duration;

  @override
  bool get isPlaying => _player.state.playing;

  @override
  void dispose() => _player.dispose();
}

/// 测试用 fake：用 StreamController 模拟播放事件。
class FakePlayer implements MediaPlayer {
  FakePlayer({this.duration = const Duration(seconds: 10)});

  final Duration duration;
  final StreamController<Duration> _posCtrl = StreamController<Duration>.broadcast();
  final StreamController<bool> _completedCtrl = StreamController<bool>.broadcast();
  final StreamController<Duration> _durationCtrl = StreamController<Duration>.broadcast();

  String? currentAsset;
  bool _playing = false;
  Duration _position = Duration.zero;

  /// 测试驱动：模拟进度推进。
  void emitPosition(Duration p) {
    _position = p;
    _posCtrl.add(p);
  }

  /// 测试驱动：模拟单段播完。
  void emitCompleted() => _completedCtrl.add(true);

  @override
  Future<void> open(String assetPath) async {
    currentAsset = assetPath;
    _position = Duration.zero;
    _durationCtrl.add(duration);
  }

  @override
  Future<void> play() async => _playing = true;
  @override
  Future<void> pause() async => _playing = false;
  @override
  Future<void> seek(Duration position) async => _position = position;

  @override
  Stream<Duration> get positionStream => _posCtrl.stream;
  @override
  Stream<bool> get completedStream => _completedCtrl.stream;
  @override
  Stream<Duration> get durationStream => _durationCtrl.stream;
  @override
  Duration get position => _position;
  @override
  bool get isPlaying => _playing;

  @override
  void dispose() {
    _posCtrl.close();
    _completedCtrl.close();
    _durationCtrl.close();
  }
}
```

- [ ] **Step 2: 静态分析**

```bash
flutter analyze lib/features/player/media_player.dart
```

Expected: `No issues found!`

- [ ] **Step 3: 提交**

```bash
git add lib/features/player/media_player.dart
git commit -m "feat: 添加 MediaPlayer 抽象（封装 media_kit Player，含 FakePlayer 供测试）"
```

---

### Task 6: PlaybackController（播放状态机 + 待播队列）

**Files:**
- Create: `lib/features/player/playback_controller.dart`
- Test: `test/player/playback_controller_test.dart`

**Interfaces:**
- Consumes: Phase 1 `ScheduleRuleSet`/`ShowPlan`；Phase 2 `AdBreakPlanner`/`EndScreenResolver`/`MediaSegment`/`SegmentKind`/`PlaybackContext`/`PlaybackPhase`；Task 4 `ContentRepository`/`ProgressRepository`/`Episode`；Task 5 `MediaPlayer`。
- Produces: `PlaybackController`（GetxController）。核心方法：
  - `Future<void> startDay(ScheduleRuleSet rule, List<Episode> episodes)` —— 启动今日播放
  - `Future<void> skipCurrent()` —— 跳过当前片段（家长用）
  - 响应式状态：`Rx<PlaybackPhase> phase`、`Rx<MediaSegment?> current`、`RxInt todayWatchedSeconds`、`RxInt currentEpisodeIndex`、`RxInt plannedEpisodeCount`
- 这是本期最复杂的逻辑任务。

- [ ] **Step 1: 写失败测试**

`test/player/playback_controller_test.dart`：

```dart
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
```

> 说明：`_NoopProgressRepository` 是标准的空实现 fake（`implements ProgressRepository`），不依赖 GetStorage。前提是 Step 3 先把 `ProgressRepository` 抽成接口。

- [ ] **Step 2: 运行测试验证失败**

```bash
flutter test test/player/playback_controller_test.dart
```

Expected: FAIL，`PlaybackController` 未定义。

- [ ] **Step 3: 先重构 ProgressRepository 为接口**

修改 `lib/data/progress/progress_repository.dart`，把 `class ProgressRepository` 改为 `abstract class ProgressRepository`，原实现改名为 `GetStorageProgressRepository implements ProgressRepository`：

```dart
import 'dart:convert';

import 'package:get_storage/get_storage.dart';

import '../models/watch_progress.dart';

/// 观看进度仓储接口。
abstract class ProgressRepository {
  WatchProgress? get(String episodeId);
  Future<void> save(WatchProgress p);
  Future<void> clear(String episodeId);
}

/// GetStorage 实现（生产用 `kids_tv` 容器）。
class GetStorageProgressRepository implements ProgressRepository {
  GetStorageProgressRepository(this.box);

  final GetStorage box;

  static const String _prefix = 'progress_';

  @override
  WatchProgress? get(String episodeId) {
    final raw = box.read<String>('$_prefix$episodeId');
    if (raw == null) return null;
    return WatchProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> save(WatchProgress p) async {
    await box.write('$_prefix${p.episodeId}', jsonEncode(p.toJson()));
  }

  @override
  Future<void> clear(String episodeId) async => box.remove('$_prefix$episodeId');
}
```

更新 Task 4 的测试 import/类型（`ProgressRepository(box)` → `GetStorageProgressRepository(box)`），跑测试确认仍 PASS。

- [ ] **Step 4: 写 PlaybackController**

`lib/features/player/playback_controller.dart`：

```dart
import 'dart:async';
import 'dart:collection';

import 'package:get/get.dart';

import '../../data/ad/ad_break_planner.dart';
import '../../data/ad/end_screen_resolver.dart';
import '../../data/models/episode.dart';
import '../../data/models/media_segment.dart';
import '../../data/models/playback_context.dart';
import '../../data/models/schedule_rule_set.dart';
import '../../data/progress/progress_repository.dart';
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
  bool _midrollFiredThisEpisode = false;

  /// 启动今日播放。
  Future<void> startDay(ScheduleRuleSet rule, List<Episode> episodes) async {
    _rule = rule;
    _episodes = episodes;
    plannedEpisodeCount.value = episodes.length;
    currentEpisodeIndex.value = 0;
    phase.value = PlaybackPhase.preroll;

    // 监听播放完成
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
        _midrollFiredThisEpisode = false;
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
        if (phase.value != PlaybackPhase.inEpisode) phase.value = PlaybackPhase.preroll;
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
      progressRepository.save(_mkProgress(last.episodeId!, completed: true));
      await _enqueueInterroll();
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

  /// 进度回调：统计正片时长 + 检查 midroll。
  void _onPosition(Duration pos) {
    _currentDuration = pos;
    if (phase.value == PlaybackPhase.inEpisode && !_midrollFiredThisEpisode) {
      final ads = adBreakPlanner.checkMidroll(_buildContext(pos), _rule!);
      if (ads.isNotEmpty) {
        _midrollFiredThisEpisode = true;
        // 中途插广告：暂停正片，广告插队首
        player.pause();
        for (final ad in ads.reversed) {
          _pending.addFirst(ad);
        }
        _playNext();
      }
    }
    // 正片时长累计（广告不计入）
    if (current.value?.kind == SegmentKind.episode) {
      todayWatchedSeconds.value = pos.inSeconds;
      // 实时存进度
      final epId = current.value!.episodeId!;
      progressRepository.save(_mkProgress(epId, positionSeconds: pos.inSeconds));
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
```

- [ ] **Step 5: 运行测试验证通过**

```bash
flutter test test/player/playback_controller_test.dart
```

Expected: 全部测试 PASS（7 个）。

- [ ] **Step 6: 静态分析 + 全量回归**

```bash
flutter analyze
flutter test
```

Expected: analyze 无 issue；全量测试 PASS。

- [ ] **Step 7: 提交**

```bash
git add lib/features/player/playback_controller.dart lib/data/progress/progress_repository.dart \
  test/player/playback_controller_test.dart test/data/progress_repository_test.dart
git commit -m "feat: 添加 PlaybackController（播放状态机+待播队列），ProgressRepository 抽成接口"
```

---

### Task 7: 播放页接线 + macOS 实跑

**Files:**
- Create: `lib/features/player/playback_view.dart`
- Modify: `lib/main.dart`（注册 PlaybackController 路由，仅新增路由不动初始化）

**Interfaces:**
- Consumes: Task 6 `PlaybackController`、Task 5 `MediaKitPlayer`、Phase 1 `ScheduleEngine`、Task 4 `ContentRepository`。
- Produces: 一个可在 macOS 实跑的播放页：组装今日规则集 + 集列表 → 启动 PlaybackController → Video widget 显示 → 验收完整链路。

- [ ] **Step 1: 写 PlaybackView（播放页 UI）**

`lib/features/player/playback_view.dart`：

```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../data/models/media_segment.dart';
import '../../data/models/playback_context.dart';
import 'media_player.dart';
import 'playback_controller.dart';

/// 播放页视图。Obx 读 PlaybackController 状态。
class PlaybackView extends StatelessWidget {
  const PlaybackView({super.key});

  @override
  Widget build(BuildContext context) {
    // PlaybackController 在路由 binding 注入（这里 Get.find）
    final controller = Get.find<PlaybackController>();
    final player = Get.find<MediaPlayer>() as MediaKitPlayer;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Center(child: Video(controller: VideoController(player._player))),
            // 关闭按钮
            Positioned(
              top: 16,
              left: 16,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 32),
                onPressed: () => Get.back(),
              ),
            ),
            // 状态指示（验收用，正式 UI 在 Phase 4）
            Positioned(
              top: 16,
              right: 16,
              child: Obx(() => _PhaseChip(phase: controller.phase.value)),
            ),
            // 跳过按钮（家长用）
            Positioned(
              bottom: 24,
              right: 24,
              child: Obx(() => controller.current.value == null
                  ? const SizedBox.shrink()
                  : FloatingActionButton(
                      onPressed: controller.skipCurrent,
                      child: const Icon(Icons.skip_next),
                    )),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhaseChip extends StatelessWidget {
  const _PhaseChip({required this.phase});
  final PlaybackPhase phase;

  @override
  Widget build(BuildContext context) {
    const labels = {
      PlaybackPhase.preroll: '片头广告',
      PlaybackPhase.inEpisode: '正片',
      PlaybackPhase.betweenEpisodes: '集间',
      PlaybackPhase.allCompleted: '已播完',
      PlaybackPhase.postroll: '片尾循环',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        labels[phase] ?? phase.name,
        style: const TextStyle(color: Colors.white, fontSize: 14),
      ),
    );
  }
}
```

> 注意：`Video(controller: VideoController(player._player))` 需要访问 `MediaKitPlayer` 内部的 media_kit `Player`。给 `MediaKitPlayer` 加一个 getter `Player get kitPlayer => _player;`（在 Task 5 文件补），UI 用 `VideoController(player.kitPlayer)`。不要用 `_player`（私有）。

- [ ] **Step 2: 给 MediaKitPlayer 加 kitPlayer getter**

修改 `lib/features/player/media_player.dart` 的 `MediaKitPlayer`，在 `dispose` 前加：

```dart
  /// 暴露内部 media_kit Player（VideoController 需要）。
  Player get kitPlayer => _player;
```

- [ ] **Step 3: 在 main.dart 加播放路由 + 启动入口**

修改 `lib/main.dart`，在 `getPages` 加 `/playback` 路由，并加一个临时首页入口按钮触发今日播放（验收用）。**不删现有 `/` 与 `/player` 路由**（删除需授权）。

```dart
// 在 getPages 列表追加：
GetPage(
  name: '/playback',
  page: () => const PlaybackView(),
  binding: BindingsBuilder(() {
    Get.lazyPut<MediaPlayer>(() => MediaKitPlayer());
    Get.lazyPut<PlaybackController>(() => PlaybackController(
          player: Get.find<MediaPlayer>(),
          adBreakPlanner: DefaultAdBreakPlanner(adRepository: Get.find()),
          endScreenResolver: EndScreenResolver(adRepository: Get.find()),
          progressRepository: Get.find(),
        ));
  }),
),
```

> 顶部补 import：`import 'features/player/media_player.dart';`、`import 'features/player/playback_controller.dart';`、`import 'features/player/playback_view.dart';`、`import 'data/ad/ad_break_planner.dart';`、`import 'data/ad/end_screen_resolver.dart';`、`import 'data/ad/get_storage_ad_repository.dart';`、`import 'data/content/content_repository.dart';`、`import 'data/progress/progress_repository.dart';`、`import 'data/schedule/schedule_repository.dart';`、`import 'features/schedule/schedule_engine.dart';`。

> 注意：`PlaybackController.startDay` 需要外部（首页或 binding）组装规则集+集列表后调用。本期为验收，在 PlaybackView 加一个 `onInit` 触发：见 Step 4。

- [ ] **Step 4: 在 PlaybackController 加 onInit 自动组装今日播放（验收用）**

在 `PlaybackController` 加 `onInit`：

```dart
  @override
  void onInit() {
    super.onInit();
    _bootstrapToday();
  }

  /// 验收用：自动组装今日规则集 + 集列表并启动。
  Future<void> _bootstrapToday() async {
    final contentRepo = Get.find<ContentRepository>();
    final scheduleRepo = Get.find<ScheduleRepository>();
    // 简化：用今日 DateType 规则（若无则空规则集）+ babybus 前 2 集
    final config = scheduleRepo.getConfig();
    final classifier = DefaultDateTypeClassifier(
      customRanges: config.customRanges,
      holidayTemplates: config.holidayTemplates,
    );
    final type = classifier.classify(DateTime.now());
    final rule = config.ruleSets[type] ?? ScheduleRuleSet(dateType: type);
    final episodes = await contentRepo.collectForPlan(
      showId: 'show_babybus',
      episodeCount: 2,
    );
    if (episodes.isNotEmpty) {
      await startDay(rule, episodes);
    }
  }
```

> 说明：Phase 1 的 `ScheduleRepository` 是具体类（`class ScheduleRepository`，构造接收 `GetStorage`）。在路由 binding 里 `Get.lazyPut<ScheduleRepository>(() => ScheduleRepository(GetStorage('kids_tv')))`。

- [ ] **Step 5: macOS 实跑验收**

```bash
flutter run -d macos
```

验收清单（手动）：
- [ ] App 启动，进入首页
- [ ] 导航到 `/playback`（首页加入口或手动 `Get.toNamed('/playback')`）
- [ ] 看到蓝色 sample.mp4 播放（正片 ep1）
- [ ] 状态指示显示当前 phase
- [ ] ep1 播完（10 秒）→ ep2（本期默认无广告规则，直接下一集）
- [ ] ep2 播完 → postroll 花屏循环（snow_fallback.mp4）
- [ ] 点跳过按钮可跳过当前片段
- [ ] 点关闭返回

> 若要测广告链路，在 `_bootstrapToday` 临时给 rule 加 `adRules`（preroll/interroll 各开一条，引用一个测试集合），观察广告→正片切换。

- [ ] **Step 6: 静态分析 + 全量测试**

```bash
flutter analyze
flutter test
```

- [ ] **Step 7: 提交**

```bash
git add lib/features/player/playback_view.dart lib/features/player/media_player.dart lib/main.dart lib/features/player/playback_controller.dart
git commit -m "feat: 添加播放页 UI + macOS 接线（PlaybackView + 路由 + 自动 bootstrap）"
```

---

## Phase 3 完成验收标准

- [ ] `flutter analyze` 全项目无 issue
- [ ] `flutter test` 全部通过（Phase 1 + Phase 2 + Phase 3）
- [ ] 内容模型/仓储：Episode/Show/Category + ContentRepository（assets JSON 加载）+ ProgressRepository（GetStorage 持久化）
- [ ] MediaPlayer 抽象：MediaKitPlayer 实现 + FakePlayer 测试 mock
- [ ] PlaybackController 状态机：preroll → inEpisode → betweenEpisodes → postroll 全路径；集间插广告；片尾花屏循环；跳过；续播（进度记忆）
- [ ] macOS 实跑：sample.mp4 正片 → 集间切换 → 花屏循环；广告链路（手动配规则验证）
- [ ] 不删除旧 `lib/app/modules/player/` 骨架

## 后续阶段（另写计划，不在本期）

- **Phase 4**：家长区 CRUD UI（PIN + 广告/集合/规则集/假期模板管理页），调 Phase 2 的 `AdRepository` CRUD + Phase 1 的 `ScheduleRepository`。
