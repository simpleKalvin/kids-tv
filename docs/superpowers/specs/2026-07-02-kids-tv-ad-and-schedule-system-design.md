# Kids TV — 广告系统与排播引擎升级设计 (Ad & Schedule System Design)

- **Date:** 2026-07-02
- **Status:** Draft (pending user review)
- **Owner:** eskyfun
- **Scope:** 在已批准的初始架构基础上，新增广告编排系统、日期类型驱动的排播引擎、片尾花屏兜底、家长区完整 CRUD
- **前置依赖:** `2026-07-02-kids-tv-initial-architecture-design.md`（已批准）

## 0. 背景与动机

初始架构 spec 把广告（`adsEnabled` 默认 false）和片头/广告策略（`skipPolicy` 数据模型预留）排除在首期之外，排播也只有 `dayOfWeek`（1-7 平铺）单一维度。本设计针对以下需求做**有针对性的升级**（不推翻已批准架构）：

1. **完整广告系统**：本地 mp4 广告素材；4 个可配置插入点（片头/集间/片中/片尾循环），每个插入点的数量/阈值/循环全部可配。
2. **日期类型驱动的排播**：家长面对"工作日规则""周末规则""暑假规则"等**可命名概念**配置，而非手动点日历；系统自动判定今天属于哪种日期类型并套用对应规则集。
3. **片尾花屏兜底**：无片尾广告配置时，用内置花屏/雪花屏动画循环（复古电视待机感）。
4. **家长区完整 CRUD**：管理广告素材、广告集合、各日期类型规则集、假期模板。

整套需求是同一个产品愿景（"复古电视台式儿童观看体验"），各部分高度耦合，作为一个连贯设计推进，分阶段落地。

## 1. 整体架构与核心抽象

在现有架构（`View ↔ Controller ↔ Repository`）之上，新增两个**纯逻辑领域层**，不依赖 Flutter、可独立单测：

```
features/player (View)
        ↕ Rx/Obx
PlaybackController ──编排协调──┐
        ↕                       ↕
┌─────────────────────┐  ┌──────────────────────┐
│  排播判定层 (纯Dart)  │  │  广告编排层 (纯Dart)   │
│                     │  │                      │
│ DateTypeClassifier  │  │ AdBreakPlanner       │
│   (策略: 日期→类型)   │  │   (策略: 4个插入点)     │
│ ScheduleResolver    │  │ EndScreenResolver    │
│   (类型→今日规则集)   │  │   (无广告→花屏兜底)     │
└─────────┬───────────┘  └──────────┬───────────┘
          ↕                         ↕
┌─────────────────────────────────────────────┐
│  Repository 层 (现有，唯一数据出口)            │
│  ContentRepo · ScheduleRepo · AdRepo · ...   │
└─────────────────────────────────────────────┘
```

### 1.1 四个核心抽象

| 抽象 | 职责 | 输入 → 输出 | 模式 |
|------|------|------------|------|
| **`DateTypeClassifier`** | 判定某天属哪种日期类型 | `DateTime → DateType` | Strategy（内置模板=策略实现） |
| **`ScheduleResolver`** | 取今天的排播规则集 | `DateType → ScheduleRuleSet` | 查表（纯函数） |
| **`AdBreakPlanner`** | 算出下一个该播的片段 | `PlaybackContext + 规则集 → MediaSegment 列表` | Strategy（4 插入点各一策略） |
| **`EndScreenResolver`** | 决定片尾放什么 | `ScheduleRuleSet → 循环源(广告\|花屏)` | 兜底策略 |

### 1.2 设计原则

- **OCP**：新增日期类型（如"节日特播"）→ 只加一个 `DateTypeClassifier` 策略实现，不改既有代码；新增广告插入点 → 只加一个策略方法。
- **避免散落 if/else**：所有"今天该用哪套规则""下一个播什么"的分支都收敛进策略对象，Controller 里只有 `final type = classifier.classify(today); final rule = resolver.resolve(type);`。
- **可测试**：4 个抽象都是纯 Dart、无 Flutter 依赖，TDD 友好（符合 AGENTS.md 强制 TDD）。
- **复用现有**：media_kit Player 不变，广告/正片/花屏统一是 `MediaSegment`，靠 `player.open()` 切换。
- **升级但不推翻**：升级 `ScheduleConfig` 数据结构，其余模型（Show/Episode/WatchProgress 等）原样保留。

## 2. 日期类型系统

对现有 spec `dayOfWeek`（1-7 平铺）的升级——引入**"日期类型"中间层**，让家长按概念配置，系统自动判定。

### 2.1 `DateType` 枚举（开箱即用）

```dart
/// 日期类型。家长面对的"可命名概念"，而非具体日期。
/// 新增类型（如节日特播）= 扩展此枚举 + 对应 Classifier 判定分支。
enum DateType {
  weekday,        // 工作日（周一至周五）
  weekend,        // 周末（周六、周日）
  summerHoliday,  // 暑假
  winterHoliday,  // 寒假
  publicHoliday,  // 法定节假日（内置表，需维护具体日期）
  customRange,    // 家长自定义日期范围
}
```

`DateType` 按规律类型（`RecurrenceKind`）分类，决定 `DateTypeClassifier` 如何判定命中：

```dart
/// 规律类型——决定判定逻辑。
enum RecurrenceKind {
  weekdayRule,   // 看 weekday：weekday / weekend
  annualRange,   // 看 MM-DD：summerHoliday / winterHoliday
  fixedDates,    // 看具体 yyyy-MM-dd：publicHoliday
  fixedRange,    // 看具体日期范围：customRange
}
```

### 2.2 内置假期模板（数据，非代码逻辑）

假期数据存 `assets/content/holiday_templates.json`，可被家长区"一键启用"并微调日期。**不写死在代码里**，便于维护：

```json
{
  "templates": [
    { "type": "summerHoliday", "name": "暑假", "kind": "annualRange", "start": "07-01", "end": "08-31" },
    { "type": "winterHoliday", "name": "寒假", "kind": "annualRange", "start": "01-20", "end": "02-28" },
    { "type": "publicHoliday", "name": "法定节假日", "kind": "fixedDates",
      "dates": ["2026-01-01", "2026-02-10", "2026-05-01"] }
  ]
}
```

> 月日格式（`MM-DD`）用于每年重复的假期；`publicHoliday` 用具体 `yyyy-MM-dd`（法定假日每年不同，需维护）。`dates` 列表为示例，实际维护时按年度补全。

### 2.3 `DateTypeClassifier`（策略接口）

```dart
/// 判定日期属于哪种类型。纯函数，无 Flutter 依赖。
abstract class DateTypeClassifier {
  DateType classify(DateTime date);
}

/// 默认实现：按优先级链式判定。
/// 新增日期类型 = 扩展判定分支（隔离在此类内）。
class DefaultDateTypeClassifier implements DateTypeClassifier {
  DefaultDateTypeClassifier({
    required this.customRanges,     // 家长自定义范围（优先级最高）
    required this.holidayTemplates, // 内置+家长微调后的假期数据
  });

  final List<DateRange> customRanges;
  final HolidayTemplates holidayTemplates;

  @override
  DateType classify(DateTime date) { /* 优先级判定，纯逻辑 */ }
}
```

**优先级判定（高→低）：**

1. `customRange` — 家长显式圈选的范围（命中即返回）
2. `publicHoliday` — 法定节假日具体日期
3. `summerHoliday` / `winterHoliday` — 月日范围
4. `weekend` — 周六/周日
5. `weekday` — 默认

### 2.4 升级后的全局配置与规则集

```dart
/// 全局排播配置：按日期类型分组。
/// 取代原 spec 的平铺 List<ScheduleSlot>。
@freezed
class ScheduleConfig with _$ScheduleConfig {
  const factory ScheduleConfig({
    @Default({}) Map<DateType, ScheduleRuleSet> ruleSets, // 按 DateType 索引
    required HolidayTemplates holidayTemplates,          // 启用中的假期模板
    @Default([]) List<DateRange> customRanges,           // 家长自定义范围
  }) = _ScheduleConfig;
}
```

## 3. DateType 规则集（三维度内聚）

核心设计决策：**播什么、总时长、广告规则三个维度全部内聚到 DateType 规则集上**，而非散落在全局配置。家长在"暑假规则""周末规则"卡片下编辑的就是这个 `ScheduleRuleSet`。

### 3.1 `ScheduleRuleSet`

```dart
/// 某日期类型的完整规则。三维度全部挂在此。
@freezed
class ScheduleRuleSet with _$ScheduleRuleSet {
  const factory ScheduleRuleSet({
    required DateType dateType,

    // ① 今日播什么动画 + 每个节目几集（含排播模式与时段）
    @Default([]) List<ShowPlan> dailyShowPlan,

    // ② 每日总时长上限（分钟，0=不限）
    @Default(0) int dailyLimitMinutes,

    // ③ 广告规则（每个插入点一条，引用广告集合）
    @Default({}) Map<AdBreakType, AdBreakRule> adRules,
  }) = _ScheduleRuleSet;
}
```

#### 排播三模式（沿用初始架构 spec §2.1）

初始架构已定义三种排播模式，本设计**完整保留**，`ScheduleMode` 挂在每个 `ShowPlan` 上决定该节目"何时可播"：

```dart
/// 排播模式（沿用初始 spec）。
/// - strict：到指定时间才能看对应集
/// - daily：今日计划 N 集，何时看由孩子决定
/// - hybrid：有建议时段（startMinutes-endMinutes），时段内可随时开始/暂停/回看
enum ScheduleMode { strict, daily, hybrid }

/// 单个节目的今日播放计划。
/// showId + episodeCount 表达"播什么、几集"（daily 模式只需这两项）；
/// mode + startMinutes/endMinutes 表达"何时播"（strict/hybrid 用）。
@freezed
class ShowPlan with _$ShowPlan {
  const factory ShowPlan({
    required String showId,
    required int episodeCount,            // 今天播几集
    @Default([]) List<String> episodeIds, // 可选：指定具体集；空=按顺序取
    @Default(ScheduleMode.daily) ScheduleMode mode, // 该节目的排播模式
    @Default(0) int startMinutes,         // strict/hybrid 用：当天 0 点起的分钟数（1080=18:00）
    @Default(0) int endMinutes,           // hybrid 用：0 表示无结束时间
  }) = _ShowPlan;
}
```

> 说明：`startMinutes`/`endMinutes` 沿用脚手架计划已有的 JSON 序列化方案（当天 0 点起的分钟数），避免存 Dart `TimeOfDay`。`ScheduleSlot` 的 `skipPolicy` 字段本设计不做 UI（继续 YAGNI），但可在后续扩展时挂到 `ShowPlan`。

### 3.2 数据流示例

```
今天 2026-07-15（周三，落在暑假范围内）
  → DateTypeClassifier.classify(today) = DateType.summerHoliday
  → ScheduleResolver.resolve(summerHoliday) = config.ruleSets[summerHoliday]
  → 套用"暑假规则集"（如 dailyLimitMinutes=120、dailyShowPlan=[奇妙儿歌×3集, 英语启蒙×2集]、adRules 含集间广告）
```

**家长区交互（概念化）：** 家长看到的是"暑假规则""周末规则"卡片，点进去编辑规则集；点"启用暑假模板"就是往 `holidayTemplates` 加一条。**从不要求家长手动点几号**——日期到 DateType 的映射由系统自动完成。

## 4. 广告编排系统

4 个插入点全可配，每个有独立的"数量/阈值/循环"。设计把**广告素材**、**广告集合**、**广告规则**、**编排逻辑**四者彻底分离。

### 4.1 广告素材模型

```dart
/// 一条广告素材（本地 mp4）。纯数据，无逻辑。
@freezed
class AdCreative with _$AdCreative {
  const factory AdCreative({
    required String id,
    required String title,
    required String assetPath,       // assets/ads/xxx.mp4
    @Default(0) int durationSeconds, // 信息字段，编排不依赖（实际用播放器时长）
    @Default(true) bool enabled,     // 家长可禁用单条
  }) = _AdCreative;
}
```

广告素材集中存 `assets/ads/`，元数据清单由 GetStorage 持久化，由 `AdRepository` 管理（CRUD by 家长区，§6）。

### 4.2 广告集合（家长先建集合，规则集再引用）

广告集合是**独立可复用对象**，多个 DateType 规则集可挂同一个集合：

```dart
/// 广告集合：一组命名的广告素材。家长先建（如"教育广告""健康提示"）。
@freezed
class AdCollection with _$AdCollection {
  const factory AdCollection({
    required String id,
    required String name,
    required List<String> creativeIds,
    @Default(0) int maxDurationMinutes, // 可选：该集合单轮总时长上限
  }) = _AdCollection;
}
```

### 4.3 广告规则（4 个插入点 + 循环维度）

```dart
/// 4 个插入点。
enum AdBreakType {
  preroll,   // 片头：开播前
  midroll,   // 片中：按 intervalMinutes 或 progressPercent 触发
  interroll, // 集间：两集之间
  postroll,  // 片尾循环：计划集数播完后循环
}

/// 某插入点的规则（挂在规则集.adRules 里）。循环控制对所有 4 个插入点通用。
@freezed
class AdBreakRule with _$AdBreakRule {
  const factory AdBreakRule({
    required AdBreakType type,
    @Default(false) bool enabled,
    String? collectionId,              // enabled=true 时必填，引用 AdCollection
    @Default(1) int count,             // 每轮插几条

    // —— 片中触发阈值（仅 midroll 用）——
    @Default(0) int intervalMinutes,   // 每 N 分钟触发一次
    @Default(0) int progressPercent,   // 到 X% 触发

    // —— 循环控制 ——
    @Default(false) bool loopEnabled,        // 是否循环
    @Default(0) int loopIntervalMinutes,     // 循环时每轮间隔（分钟）；loopEnabled=true 时生效
  }) = _AdBreakRule;
}
```

### 4.4 阈值与循环语义（明确化，避免歧义）

**各插入点的字段使用：**

| 插入点 | `count` | `intervalMinutes` | `progressPercent` | `loopEnabled` |
|--------|---------|-------------------|-------------------|---------------|
| preroll（片头） | 插 N 条 | 不用 | 不用 | 可选：循环到家长手动跳过 |
| midroll（片中） | 每次触发插 N 条 | 每 N 分钟触发（>0 启用） | 到 X% 触发（>0 启用，两者同时配置时以百分比优先，见下） | 可选：循环到回到正片 |
| interroll（集间） | 插 N 条 | 不用 | 不用 | 可选：循环到进下一集 |
| postroll（片尾） | 忽略 | 不用 | 不用 | 恒循环（语义等同 loopEnabled=true） |

**循环语义：**

| `loopEnabled` | 行为 |
|---------------|------|
| `false`（默认） | 该插入点插 `count` 条广告，**播完即止**，继续正片/下一集 |
| `true` | 该插入点**循环播放**广告，每轮 `count` 条，轮与轮之间按 `loopIntervalMinutes` 间隔；直到触发退出条件才停 |

**midroll 触发规则（`intervalMinutes` 与 `progressPercent` 同时配置时）：** 以 `progressPercent` 为优先——进度百分比是显式锚点，`intervalMinutes` 仅在未设百分比时作为周期触发。即：`progressPercent > 0` 时用百分比；否则用 `intervalMinutes > 0` 作周期；两者都为 0 则 midroll 不触发。

**各插入点的循环退出条件：**

| 插入点 | 循环退出条件 |
|--------|-------------|
| preroll | 循环到家长手动跳过（`loopIntervalMinutes` 仅控制轮间间隔，无自动退出） |
| midroll | 循环到 `loopIntervalMinutes` 耗尽自动回到正片（或家长手动继续） |
| interroll | 循环到家长手动继续（进入下一集） |
| postroll | **不退出**（这正是片尾的本意），循环到家长关闭才停 |

### 4.5 `MediaSegment` —— 播放器统一播放单元

把广告、正片、花屏兜底统一成一个类型，播放器只认这个，编排层负责产出它：

```dart
/// 播放器编排的最小单元。Controller 只消费此类型，不关心它是广告还是正片。
@freezed
class MediaSegment with _$MediaSegment {
  const factory MediaSegment({
    required String assetPath,
    required SegmentKind kind,        // episode / ad / endScreen
    String? episodeId,                // kind=episode 时
    String? adCreativeId,             // kind=ad 时
    @Default(false) bool isLooping,   // kind=endScreen 时循环
  }) = _MediaSegment;
}

enum SegmentKind { episode, ad, endScreen }
```

### 4.6 `AdBreakPlanner`（策略接口，纯逻辑）

```dart
/// 广告编排策略。纯函数，输入规则+上下文，输出 MediaSegment 列表。
/// 4 个插入点对应方法；新增插入点 = 加方法（OCP）。
abstract class AdBreakPlanner {
  List<MediaSegment> planPreroll(ScheduleRuleSet rule);
  List<MediaSegment> checkMidroll(PlaybackContext ctx, ScheduleRuleSet rule);
  List<MediaSegment> planInterroll(ScheduleRuleSet rule);
}

/// 播放上下文（不可变快照）。
@freezed
class PlaybackContext with _$PlaybackContext {
  const factory PlaybackContext({
    required String currentEpisodeId,
    required int episodeIndex,            // 今日计划的第几集
    required int plannedEpisodeCount,     // 今日计划总集数
    required Duration positionInEpisode,  // 当前集已播时长
    required double progressFraction,     // 0.0-1.0
    required PlaybackPhase phase,
  }) = _PlaybackContext;
}

/// 播放阶段（与 §5 状态机对应）。
enum PlaybackPhase {
  preroll,         // 片头广告阶段
  inEpisode,       // 正片播放中（可能触发 midroll）
  betweenEpisodes, // 集间（可能触发 interroll）
  allCompleted,    // 计划集数全播完
  postroll,        // 片尾循环阶段
}
```

### 4.7 `EndScreenResolver`（片尾兜底——花屏/雪花屏）

```dart
/// 片尾循环源解析。无 postroll 广告 → 内置花屏动画兜底。
class EndScreenResolver {
  EndScreenResolver({required this.adRepository});
  final AdRepository adRepository;

  /// 返回片尾循环要播的片段列表（循环播放）。
  List<MediaSegment> resolve(ScheduleRuleSet rule) {
    final r = rule.adRules[AdBreakType.postroll];
    if (r != null && r.enabled && r.collectionId != null) {
      // 有配置广告 → 用广告
      return adRepository.getByCollection(r.collectionId!).map(_toAdSegment).toList();
    }
    // 无配置 → 花屏兜底（内置 asset）
    return [const MediaSegment(
      assetPath: 'assets/videos/snow_fallback.mp4',
      kind: SegmentKind.endScreen,
      isLooping: true,
    )];
  }
}
```

> 花屏/雪花屏作为 `assets/videos/snow_fallback.mp4` 内置一个几秒的循环动画 asset（复用脚手架计划的 ffmpeg 生成方式，做一个带噪点的片段）。

### 4.8 编排时序示例

```
[preroll×2 广告] → 第1集 ──(播到 50% 触发 midroll×1)── 继续第1集 → 结束
  → [interroll×2 广告] → 第2集 ──(每 10 分钟 midroll×1)── 结束
  → ... 所有计划集播完
  → [postroll 循环：有配置=循环广告 / 无配置=花屏循环]（家长关闭才停）
```

## 5. 播放器编排与 Controller

`PlaybackController` 消费规则集，通过 `AdBreakPlanner` 产出 `MediaSegment`，用**播放状态机**把 4 个插入点 + 循环语义统一管理。

### 5.1 播放状态机

```
                ┌──────────────────────────────────────────┐
                │                                          ▼
  [preroll] ──► [inEpisode] ──midroll──► [inEpisode] ──► [betweenEpisodes]
     ▲              │                        (集间 interroll)    │
     │              └─全部计划集播完─► [allCompleted] ◄──────────┘
     │                                   │
     │                                   ▼
     │                              [postroll 循环]（家长关闭才停）
     └──手动重新开始────────────────────────┘
```

（`PlaybackPhase` 枚举见 §4.6）

### 5.2 `PlaybackController` 结构

```dart
/// 播放编排控制器。协调 media_kit Player 与广告编排层。
/// 不碰 UI，只产出播放指令；View 通过 Obx 读状态。
class PlaybackController extends GetxController {
  PlaybackController({
    required this.adBreakPlanner,
    required this.endScreenResolver,
    required this.adRepository,
    required this.progressRepository,
  });

  final AdBreakPlanner adBreakPlanner;
  final EndScreenResolver endScreenResolver;
  final AdRepository adRepository;
  final ProgressRepository progressRepository;

  // —— 响应式状态（View 读这些）——
  final Rx<PlaybackPhase> phase = PlaybackPhase.preroll.obs;
  final Rx<MediaSegment?> current = Rx<MediaSegment?>(null);
  final RxInt todayWatchedSeconds = 0.obs;
  final RxInt plannedEpisodeCount = 0.obs;

  late final Player _player;       // media_kit
  StreamSubscription? _posSub;     // 监听播放进度（驱动 midroll + 时长统计）
  final Queue<MediaSegment> _pending = Queue();  // 待播片段队列

  /// 启动今日播放。由 ScheduleController 触发。
  Future<void> startDay(ScheduleRuleSet rule, List<Episode> episodes) async {
    _rule = rule;
    _episodes = episodes;
    plannedEpisodeCount.value = episodes.length;
    _enqueuePrerollAds(rule);
    _enqueue(episodes.first);          // 正片入队
    await _playNext();                 // 开始消费队列
  }
}
```

### 5.3 编排核心：待播队列 + 插入点钩子

Controller 维护一个 `Queue<MediaSegment>`，4 个插入点各自往队列里塞片段：

```dart
/// 片头：在正片前入队（循环由 §5.4 完成回调重新入队实现）。
void _enqueuePrerollAds(ScheduleRuleSet rule) {
  _pending.addAll(adBreakPlanner.planPreroll(rule));
}

/// 集间：当前集结束时，先塞下一集广告，再塞下一集正片。
void _enqueueInterroll() {
  if (_currentEpisodeIndex >= _episodes.length - 1) {
    _enterPostroll();                 // 没下一集了 → 片尾
    return;
  }
  _pending.addAll(adBreakPlanner.planInterroll(_rule!));
  _pending.addAll([_episodeSegment(_episodes[++_currentEpisodeIndex])]);
}

/// 片中：进度回调里检查触发条件。
void _checkMidroll(Duration pos) {
  final ads = adBreakPlanner.checkMidroll(_buildContext(), _rule!);
  if (ads.isNotEmpty) {
    _pending.addAllFirst(ads);        // 中途插入，优先于后续正片
  }
}

/// 片尾：循环源（广告 or 花屏兜底）。
void _enterPostroll() {
  final segments = endScreenResolver.resolve(_rule!);
  _pending.clear();
  _pending.addAll(segments);          // 循环播放：播完会重新入队
}
```

### 5.4 循环与"播完即止"的实现

```dart
/// Player 完成回调：从队列取下一段。
Future<void> _handleSegmentEnd() async {
  // 刚播完的是广告 + loopEnabled → 重新入队（循环）
  if (_lastPlayed.kind == SegmentKind.ad && _isLooping(_lastPlayedRule)) {
    _pending.addLast(_lastPlayed);    // 重新排队，实现循环
  }
  // 片尾 endScreen 恒循环
  if (_lastPlayed.kind == SegmentKind.endScreen) {
    _pending.addLast(_lastPlayed);
  }
  if (_pending.isEmpty) {
    phase.value = PlaybackPhase.allCompleted;
    _enterPostroll();
    return;
  }
  await _playNext();
}
```

### 5.5 时长统计与上限

- `todayWatchedSeconds` 只累计**正片**时长（广告不计入每日上限——这是防沉迷语义）。
- 进度记忆（`WatchProgress`）只记录正片位置，广告不记录。
- 达到 `dailyLimitMinutes` → 直接进 postroll（无论计划集数是否播完），花屏/循环广告待机。

## 6. 家长区 CRUD 与数据流

### 6.1 家长区配置对象全景

```
家长区管理 4 类对象：
  ① AdCreative（广告素材）        — assets/ads/*.mp4，CRUD
  ② AdCollection（广告集合）       — 引用 ① 的 creativeIds，可复用
  ③ ScheduleRuleSet（日期类型规则）— 含 dailyShowPlan + 总时长 + adRules（引用 ②）
  ④ HolidayTemplates（假期模板）   — 内置 + 家长微调日期

依赖关系（引用方向）：
  ④ 假期模板 ──判定──► DateType
  ③ 规则集 ◄──按 DateType 索引── ScheduleConfig
  ③ 规则集.adRules[].collectionId ──引用──► ② 集合
  ② 集合.creativeIds ──引用──► ① 素材
```

### 6.2 数据持久化分层

遵循现有架构"Repository 是唯一数据出口"：

| 配置对象 | 存储位置 | 读写方式 | Repository |
|---------|---------|---------|-----------|
| AdCreative | `assets/ads/`（素材文件，只读资源）+ GetStorage（元数据清单） | 文件 + GetStorage 索引 | `AdRepository` |
| AdCollection | GetStorage（`kids_tv` 容器） | JSON 序列化 | `AdRepository` |
| ScheduleRuleSet | GetStorage | JSON 序列化 | `ScheduleRepository` |
| HolidayTemplates | `assets/content/holiday_templates.json`（内置）+ GetStorage（家长微调覆盖） | JSON | `ScheduleRepository` |
| ScheduleConfig | GetStorage | JSON 序列化 | `ScheduleRepository` |

> **关键约束**（沿用 AGENTS.md）：GetStorage 容器名固定 `kids_tv`，不新建容器。广告素材文件本身存 assets 目录（只读资源），元数据清单存 GetStorage。

### 6.3 Repository 接口（唯一数据出口）

```dart
/// 广告数据仓储：管理素材 + 集合。家长区 CRUD 的后端。
abstract class AdRepository {
  // AdCreative（素材）
  List<AdCreative> getCreatives();
  Future<void> addCreative(AdCreative c);
  Future<void> updateCreative(AdCreative c);
  Future<void> removeCreative(String id);   // 删除需授权（AGENTS.md）

  // AdCollection（集合）
  List<AdCollection> getCollections();
  Future<void> saveCollection(AdCollection c);
  Future<void> removeCollection(String id);

  /// 按集合 id 取 count 条素材（编排层调用）。
  /// loop=true 时循环取（不够 count 则从头再来）。
  List<AdCreative> pick(String collectionId, int count, bool loop);

  /// 按集合 id 取该集合全部已启用素材（EndScreenResolver 用）。
  List<AdCreative> getByCollection(String collectionId);
}

/// 排播数据仓储：管理规则集 + 假期模板 + 全局配置。
abstract class ScheduleRepository {
  ScheduleConfig getConfig();
  Future<void> saveConfig(ScheduleConfig c);

  // 按 DateType 取规则集（播放层调用）
  ScheduleRuleSet getRuleSet(DateType type);

  // 假期模板
  HolidayTemplates getHolidayTemplates();
  Future<void> saveHolidayTemplates(HolidayTemplates t);
}
```

> 这两个接口可被内存 fake 实现替换（TDD 时 Controller/Planner 测试不依赖 GetStorage）。

### 6.4 家长区 Controller 与页面结构

```
features/parental/
├── parental_controller.dart        # PIN 校验入口 + CRUD 协调
├── parental_view.dart              # 家长区主页（PIN 后进入）
├── ad_creatives_view.dart          # ① 广告素材管理（列表+启用/禁用/删除）
├── ad_collections_view.dart        # ② 广告集合管理（建集合、选素材）
├── schedule_rules_view.dart        # ③ 各 DateType 规则集编辑
├── holiday_templates_view.dart     # ④ 假期模板启用/微调
└── widgets/
    ├── pin_pad.dart                # PIN 输入
    ├── ad_creative_picker.dart      # 素材多选
    └── rule_set_editor.dart         # 规则集编辑器（含循环开关 UI）
```

```dart
/// 家长区控制器：PIN 校验 + 各配置对象的 CRUD 协调。
class ParentalController extends GetxController {
  ParentalController({
    required this.adRepository,
    required this.scheduleRepository,
    required this.parentalService,   // PIN 服务（复用现有 shared/services）
  });

  final RxBool unlocked = false.obs;
  final RxList<AdCreative> creatives = <AdCreative>[].obs;
  final RxList<AdCollection> collections = <AdCollection>[].obs;
  final Rx<ScheduleConfig> scheduleConfig = ScheduleConfig().obs;

  /// PIN 解锁。
  Future<bool> unlock(String pin) async {
    unlocked.value = await parentalService.verify(pin);
    if (unlocked.value) await _reloadAll();
    return unlocked.value;
  }

  // —— AdCreative CRUD（View 调）——
  Future<void> addCreative(AdCreative c) async {
    await adRepository.addCreative(c);
    creatives.refresh();             // 响应式刷新
  }
  // update / remove 同理（remove 前由 View 弹确认框，符合删除授权要求）

  // —— ScheduleRuleSet CRUD ——
  Future<void> saveRuleSet(DateType type, ScheduleRuleSet rule) async {
    final cfg = scheduleConfig.value;
    scheduleConfig.value = cfg.copyWith(
      ruleSets: {...cfg.ruleSets, type: rule},
    );
    await scheduleRepository.saveConfig(scheduleConfig.value);
  }

  Future<void> _reloadAll() async { /* 拉取全部配置到 Rx */ }
}
```

### 6.5 删除授权的 UI 约束（遵循 AGENTS.md）

删除操作（素材、集合、规则集）在 UI 层：

1. 必须弹**确认对话框**，明确说明影响范围（如"删除此集合将影响 3 个规则集的广告规则"）；
2. **引用完整性检查**：删除素材前检查是否被集合引用，删除集合前检查是否被规则集引用——**被引用时阻断或提示**。

> 这与 AGENTS.md 的"删除需授权"一致：UI 层先确认，代码层（Agent 实现时）删除前也要先说明影响范围等待确认。

### 6.6 端到端数据流（一次完整播放）

```
[启动]
  InitialBinding 注册 AdRepository / ScheduleRepository（现有注入模式）

[首页 ScheduleController.onInit]
  today = DateTime.now()
  type = DateTypeClassifier.classify(today)         ← §2 判定
  rule = ScheduleRepository.getRuleSet(type)        ← 本节取规则
  episodes = 按 rule.dailyShowPlan 从 ContentRepository 组装今日集列表
  → 首页展示"今日节目"（只读）+ "开始播放"按钮

[点播放 → PlaybackController.startDay(rule, episodes)]
  PlaybackController 消费 rule（含 adRules）        ← §5 编排
  → AdBreakPlanner.planPreroll(rule) 调 AdRepository.pick()
  → media_kit 播放 MediaSegment 队列
  → 状态机推进，中间插广告，播完进 postroll 循环

[家长区修改配置]
  ParentalController.saveRuleSet(type, newRule)
  → ScheduleRepository.saveConfig()
  → GetStorage 持久化
  → 下次 startDay 生效（当日进行中的会话不强制中断，避免打断孩子）
```

## 7. 与现有初始架构的关系

- **保留**：`Show`/`Episode`/`WatchProgress`/`ParentalSettings`/PIN 服务/GetStorage 容器/路由模式/binding 模式/media_kit Player 用法；排播三模式（strict/daily/hybrid，初始 spec §2.1）语义不变。
- **升级**：`ScheduleConfig` 从平铺 `List<ScheduleSlot>` → `Map<DateType, ScheduleRuleSet>`；原 `ScheduleSlot` 的 `dayOfWeek` 维度由 `DateType` 承载，`startMinutes`/`endMinutes`/`episodeId` 并入 `ShowPlan`（§3.1）；排播判定引入 `DateType` 中间层。
- **新增**：`AdCreative`/`AdCollection`/`AdBreakRule`/`AdBreakType`/`HolidayTemplates`/`MediaSegment`/`PlaybackContext` 等模型；广告编排层（`AdBreakPlanner`/`EndScreenResolver`）；`PlaybackController` 状态机；家长区 CRUD 页面与 `ParentalController`。
- **不新增（继续 YAGNI）**：收藏 UI、多孩子档案、内容过滤、片头/广告跳过策略的完整交互实现（`skipPolicy` 模型可保留但不做 UI）。

## 8. 非功能考量

- **可测试性**：`DateTypeClassifier`/`ScheduleResolver`/`AdBreakPlanner`/`EndScreenResolver` 均为纯 Dart、无 Flutter 依赖，单测无障碍；Repository 接口可被内存 fake 替换，Controller 测试不依赖 GetStorage。
- **OCP**：新增日期类型 = 扩展枚举 + Classifier 分支；新增广告插入点 = 加 `AdBreakPlanner` 方法；新增规则维度 = 扩展 `ScheduleRuleSet`。
- **可维护性**：广告素材/集合/规则/编排四层分离，职责单一；家长区按配置对象分页面，每页职责清晰。
- **离线优先**：全部内容本地化，无网络依赖（沿用现有）。
- **儿童友好 UI**：家长区外的播放体验保持大字体、大点击区、明亮配色；广告与正片无缝切换，不增加孩子操作负担。

## 9. 实施分阶段路线图

整套系统分 4 阶段，每阶段**可独立交付、可验收**。TDD + 小步提交贯穿全流程。

```
阶段0(已完成)  阶段1          阶段2            阶段3          阶段4
初始骨架  ──► 纯逻辑排播引擎 ──► 广告编排层 ──► 播放器编排 ──► 家长区 CRUD UI
                      ▲               ▲              ▲              ▲
                      └──────── TDD 贯穿全流程（每阶段先写测试）────────┘
```

### 阶段 1：排播判定引擎（纯逻辑，无 Flutter 依赖）

**目标：** 跑通"日期 → DateType → 今日规则集"的纯逻辑链路。

**产出：**
- 模型：`DateType`、`RecurrenceKind`、`DateRange`、`HolidayTemplates`、`ScheduleRuleSet`、`ShowPlan`、升级版 `ScheduleConfig`
- 逻辑：`DateTypeClassifier`（策略接口 + `DefaultDateTypeClassifier`）、`ScheduleResolver`
- 数据：`assets/content/holiday_templates.json`（内置模板）
- 升级 `ScheduleRepository`：读写新结构 `ScheduleConfig`

**验收（测试驱动，必须全绿）：**
- `DateTypeClassifier` 给定日期 → 正确 DateType（工作日/周末/寒暑假/法定假日/自定义范围，按优先级）
- `ScheduleResolver` 给定 DateType → 正确规则集
- `ScheduleRepository` 存取新 `ScheduleConfig` 往返一致

**依赖：** 仅依赖阶段 0 的 freezed 模型基础设施。

### 阶段 2：广告编排层（纯逻辑，无 Flutter 依赖）

**目标：** 跑通"规则集 + 播放上下文 → 该插哪些广告"的纯逻辑。

**产出：**
- 模型：`AdCreative`、`AdCollection`、`AdBreakRule`（含循环维度）、`AdBreakType`、`MediaSegment`、`PlaybackContext`、`PlaybackPhase`
- 逻辑：`AdBreakPlanner`（4 插入点策略）、`EndScreenResolver`（花屏兜底）
- 数据：`AdRepository` 接口 + 内存 fake 实现（供测试）；`assets/videos/snow_fallback.mp4`（花屏 asset）
- `AdBreakPlanner` 单元测试覆盖：4 插入点的 enabled/count/阈值/循环/不循环各分支

**验收：**
- `AdBreakPlanner.planPreroll/checkMidroll/planInterroll` 各分支返回正确的 `MediaSegment` 序列
- `EndScreenResolver`：有 postroll 配置 → 广告；无配置 → 花屏兜底
- `AdRepository.pick()`：loop=true 不够 count 则从头再来；loop=false 播完即止

**依赖：** 阶段 1 的 `ScheduleRuleSet`（广告规则挂在它上面）。

### 阶段 3：播放器编排（接 media_kit）

**目标：** 跑通"播放状态机 + media_kit"驱动广告/正片/花屏切换的完整播放链路。

**产出：**
- `PlaybackController`（状态机 + 待播队列）
- mock `Player`（测试用）+ media_kit Player 接线
- 状态机测试：preroll → inEpisode → midroll → betweenEpisodes → postroll 全路径
- 时长统计（只算正片）+ `dailyLimitMinutes` 达上限进 postroll
- 续播：复用现有 `WatchProgress`（只记正片位置）

**验收：**
- macOS 实跑：点播放 → 片头广告 → 正片 → 集间广告 → … → 片尾花屏循环
- 中途退出再进入：从上次正片位置续播
- `dailyLimitMinutes` 到点正确进 postroll

**依赖：** 阶段 1（规则集）+ 阶段 2（广告编排）+ 阶段 0 的 media_kit 基础。

### 阶段 4：家长区 CRUD UI（GetX + 视图层）

**目标：** 家长通过 UI 完整管理四类配置对象。

**产出：**
- `ParentalController`（PIN 校验 + CRUD 协调，接两个 Repository）
- 4 个管理页：`AdCreativesView`、`AdCollectionsView`、`ScheduleRulesView`（含循环开关 UI）、`HolidayTemplatesView`
- 复用现有 `pin_pad.dart`、主题、路由模式
- 删除授权 UI：确认对话框 + 引用完整性检查
- Widget 测试：CRUD 操作、循环开关、删除确认流

**验收：**
- PIN 进入家长区
- 广告素材 CRUD（含启用/禁用）
- 广告集合 CRUD（选素材）
- 各 DateType 规则集编辑（播什么/总时长/4 广告规则含循环）
- 假期模板启用 + 日期微调
- 删除被引用对象时正确阻断/提示

**依赖：** 阶段 1-3 全部（Repository 接口已稳定）。

### 跨阶段约束（全流程）

| 约束 | 说明 |
|------|------|
| **TDD 强制** | 每阶段每个逻辑类先写失败测试，再实现（AGENTS.md） |
| **小步提交** | 每个 task（一个类/一组测试）一次提交，前缀 `feat:`/`test:`/`chore:` |
| **OCP** | 新增 DateType / 广告插入点 = 扩展策略，不改既有稳定代码 |
| **删除授权** | 删除文件/数据需 UI 确认 + Agent 实现时先说明影响等待确认 |
| **freezed 模型** | 改注解模型后必须跑 `build_runner` |
| **不新建 GetStorage 容器** | 沿用 `kids_tv` |

## 10. 风险与待决项

| 项 | 说明 | 处理 |
|----|------|------|
| media_kit 连续切换 Media 的稳定性 | 广告/正片/花屏频繁 `player.open()` 切换，需验证无黑屏/崩溃 | 阶段 3 在 macOS 实跑压测；必要时用队列预加载下一段 |
| 花屏 asset 质量 | `snow_fallback.mp4` 需足够"复古电视雪花"感 | 阶段 2 用 ffmpeg 生成带噪点的几秒循环动画 |
| 法定节假日数据维护 | `publicHoliday` 每年不同，需人工补 dates | 文档说明维护方式；家长也可改用 customRange 替代 |
| 广告循环的退出 UX | preroll/midroll/interroll 循环时，孩子端如何"退出循环继续" | 阶段 3/4 设计明确的"继续/跳过"大按钮（家长 PIN 后可强制跳过） |
| 当日会话配置变更生效时机 | 家长改配置后是否中断当前播放 | 规定：仅下次 `startDay` 生效，不中断当前会话 |
