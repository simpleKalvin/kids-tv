# Kids TV — 排播判定引擎 Phase 1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 从零建立日期类型驱动的排播判定引擎：跑通"日期 → DateType → 今日规则集"的纯逻辑链路，并用 GetStorage 持久化，全部 TDD。

**Architecture:** Feature-first 分层（`lib/data/models`、`lib/features/schedule`）。纯逻辑层（`DateTypeClassifier`/`ScheduleResolver`）无 Flutter 依赖、可独立单测；`ScheduleRepository` 用 GetStorage 持久化。freezed + json_serializable 生成不可变模型。本期只产出排播判定与数据读写，不接播放器、不做 UI（家长区 UI 在 Phase 4）。

**Tech Stack:** Flutter 3.44.4 (Dart 3.12.2), get 4.7.3, get_storage 2.1.1, freezed 3.2.5 + freezed_annotation 3.1.0, json_serializable 6.14.0 + json_annotation 4.12.0, build_runner 2.15.0。

## Global Constraints

- **目标平台**：macOS（本期验收只需 macOS 能编译+测试通过）。
- **状态管理 / 路由 / DI**：统一用 `get` 包，禁止混用 provider/riverpod/bloc。
- **本地存储**：用 `get_storage`，容器名固定 `kids_tv`（见 `lib/app/core/app_constants.dart`），禁止新建容器、禁止 sqflite/hive。
- **数据模型**：全部用 `freezed` + `json_serializable` 生成不可变类；生成文件（`*.g.dart`/`*.freezed.dart`）不手改，已在 `analysis_options.yaml` 排除。
- **目录结构**：严格遵循目标架构 `lib/data/models`（共享模型）、`lib/features/<name>`（功能模块）。新增文件落在目标结构下，与现有 `lib/app/` 旧代码共存（旧代码迁移不在本期范围）。
- **TDD 强制**（AGENTS.md）：每个逻辑类先写失败测试，再写实现，最后重构。
- **删除需授权**（AGENTS.md）：任何删除操作必须先征得用户同意。
- **lint**：`prefer_const_constructors`、`prefer_const_literals_to_create_immutables`、`avoid_print` 开启；禁止 `print()`，用 `debugPrint`；能 `const` 的一律加。
- **注释**：公开 API/模型/复杂方法必须有中文 `///` 文档注释。
- **Git 提交**：每个 task 结束提交一次，commit message 用 `feat:`/`test:`/`chore:` 前缀 + 中文描述。
- **零网络依赖**：全部本地化。

## Scope Note（分阶段说明）

本计划只覆盖 spec §9 的 **Phase 1（排播判定引擎）**。涉及的数据模型边界说明：

- `ScheduleRuleSet` 结构上引用 `AdBreakType`/`AdBreakRule`（广告规则挂在规则集上）。这两个是**纯数据模型**，本期一并创建（仅数据，无编排逻辑）。
- 广告**编排逻辑**（`AdBreakPlanner`/`EndScreenResolver`/`AdRepository`/`MediaSegment`/`PlaybackContext`）属 Phase 2，不在本期。
- `Show`/`Episode`/`WatchProgress` 等共享内容模型属初始架构脚手架（另一计划），不在本期。本期 `ShowPlan` 只用 `showId: String`/`episodeIds: List<String>` 引用，不 import `Show`。

Phase 2-4 在本计划完成、API 稳定后另写计划。

## File Structure

```
kids-tv/
├── assets/content/
│   └── holiday_templates.json              # Task 7（内置假期模板种子）
├── test/
│   └── schedule_engine/
│       ├── date_type_classifier_test.dart  # Task 4
│       ├── schedule_resolver_test.dart     # Task 5
│       └── schedule_repository_test.dart   # Task 6
└── lib/
    ├── data/
    │   ├── models/
    │   │   ├── date_type.dart              # Task 3（DateType + RecurrenceKind 枚举）
    │   │   ├── schedule_mode.dart          # Task 3（ScheduleMode 枚举）
    │   │   ├── date_range.dart             # Task 3（freezed）
    │   │   ├── ad_break_type.dart          # Task 3（AdBreakType 枚举 + AdBreakRule freezed）
    │   │   ├── show_plan.dart              # Task 3（freezed）
    │   │   ├── schedule_rule_set.dart      # Task 3（freezed）
    │   │   ├── holiday_templates.dart      # Task 3（freezed）
    │   │   └── schedule_config.dart        # Task 3（freezed）
    │   └── schedule/                       # Task 4-6（纯逻辑 + 仓储）
    │       ├── date_type_classifier.dart   # 策略接口 + 默认实现
    │       ├── schedule_resolver.dart      # DateType → 规则集
    │       └── schedule_repository.dart    # GetStorage 持久化
    └── features/
        └── schedule/
            └── schedule_engine.dart        # Task 8（门面：把 classifier+resolver 组合成"今天该用哪套规则"的便捷入口）
```

**职责边界：**
- `lib/data/models`：纯数据，freezed 生成，无业务逻辑、无 Flutter 依赖。
- `lib/data/schedule`：排播判定逻辑。`date_type_classifier`/`schedule_resolver` 纯 Dart；`schedule_repository` 依赖 GetStorage + Flutter。
- `lib/features/schedule/schedule_engine.dart`：薄门面，组合 classifier + resolver，供未来 Controller 调用。

---

### Task 1: 验证 build_runner 与 freezed 工具链可用

**Files:**
- Create: `lib/data/models/_tool_probe.dart`（临时探针，验证后删除——删除需授权，Task 1 Step 4 会征得确认）

**Interfaces:**
- Consumes: `pubspec.yaml` 已有的 freezed/json_serializable/build_runner 依赖。
- Produces: 确认 `dart run build_runner build` 能成功生成 freezed/json 代码，后续 task 可放心用 `@freezed`。

- [ ] **Step 1: 创建 models 目录与探针文件**

创建 `lib/data/models/_tool_probe.dart`：

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part '_tool_probe.freezed.dart';
part '_tool_probe.g.dart';

@freezed
class _ToolProbe with __ToolProbe {
  const factory _ToolProbe({@Default(0) int value}) = __ToolProbe;

  factory _ToolProbe.fromJson(Map<String, dynamic> json) =>
      _$_ToolProbeFromJson(json);
}
```

- [ ] **Step 2: 运行 build_runner 生成代码**

```bash
cd /Users/eskyfun/develop/private_project/kids-tv
dart run build_runner build --delete-conflicting-outputs
```

Expected: 末行 `Succeeded after ...s with 2 outputs`，`lib/data/models/` 下出现 `_tool_probe.freezed.dart` 和 `_tool_probe.g.dart`。若失败，检查 pubspec 的 freezed_annotation/json_annotation 版本（3.1.0 / 4.12.0）。

- [ ] **Step 3: 运行静态分析确认无报错**

```bash
flutter analyze lib/data/models/
```

Expected: `No issues found!`（生成文件已被 analyzer 排除）。

- [ ] **Step 4: 删除探针文件（需用户授权）**

> ⚠️ 删除操作需授权（AGENTS.md）。向用户说明：探针文件 `_tool_probe.dart` 及其生成文件（`_tool_probe.freezed.dart`、`_tool_probe.g.dart`）仅为验证工具链，已完成使命，建议删除以保持目录干净。

确认后执行：

```bash
rm lib/data/models/_tool_probe.dart lib/data/models/_tool_probe.freezed.dart lib/data/models/_tool_probe.g.dart
```

- [ ] **Step 5: 提交（不提交探针文件）**

```bash
git add -A
git commit -m "chore: 验证 freezed/build_runner 工具链可用"
```

---

### Task 2: 声明 assets 目录（holiday_templates 种子位）

**Files:**
- Modify: `pubspec.yaml`（assets 声明，若已含 `assets/content/` 则跳过）
- Create: `assets/content/.gitkeep`

**Interfaces:**
- Produces: `assets/content/` 目录就绪，供 Task 7 写入 `holiday_templates.json`。

- [ ] **Step 1: 确认 assets 目录与 pubspec 声明**

检查 `pubspec.yaml` 的 `flutter.assets` 是否已含 `assets/content/`：

```bash
grep -A4 "^  assets:" pubspec.yaml
```

若输出含 `- assets/content/`，跳到 Step 2。否则，在 `pubspec.yaml` 的 `flutter:` → `assets:` 列表里补一行 `- assets/content/`。

- [ ] **Step 2: 创建目录占位**

```bash
mkdir -p assets/content
touch assets/content/.gitkeep
```

- [ ] **Step 3: 拉依赖（若改了 pubspec）并提交**

```bash
flutter pub get
git add pubspec.yaml assets/content/.gitkeep
git commit -m "chore: 声明 assets/content 目录用于假期模板"
```

---

### Task 3: 排播数据模型（freezed 生成）

**Files:**
- Create: `lib/data/models/date_type.dart`
- Create: `lib/data/models/schedule_mode.dart`
- Create: `lib/data/models/date_range.dart`
- Create: `lib/data/models/ad_break_type.dart`
- Create: `lib/data/models/show_plan.dart`
- Create: `lib/data/models/schedule_rule_set.dart`
- Create: `lib/data/models/holiday_templates.dart`
- Create: `lib/data/models/schedule_config.dart`

**Interfaces:**
- Consumes: 无（最底层模型）。
- Produces: 全部排播相关模型 + `fromJson`/`toJson`（json_serializable 生成）。Task 4-6 依赖这些模型。
- **类型契约（后续 task 必须严格匹配）：**
  - `DateType` 枚举：`weekday | weekend | summerHoliday | winterHoliday | publicHoliday | customRange`
  - `RecurrenceKind` 枚举：`weekdayRule | annualRange | fixedDates | fixedRange`
  - `ScheduleMode` 枚举：`strict | daily | hybrid`
  - `AdBreakType` 枚举：`preroll | midroll | interroll | postroll`
  - `DateRange({required DateTime start, required DateTime end})`
  - `AdBreakRule({required AdBreakType type, bool enabled, String? collectionId, int count, int intervalMinutes, int progressPercent, bool loopEnabled, int loopIntervalMinutes})`
  - `ShowPlan({required String showId, required int episodeCount, List<String> episodeIds, ScheduleMode mode, int startMinutes, int endMinutes})`
  - `ScheduleRuleSet({required DateType dateType, List<ShowPlan> dailyShowPlan, int dailyLimitMinutes, Map<AdBreakType, AdBreakRule> adRules})`
  - `HolidayTemplate({required DateType type, required String name, required RecurrenceKind kind, String? start, String? end, List<String> dates})`
  - `HolidayTemplates({List<HolidayTemplate> templates})`
  - `ScheduleConfig({Map<DateType, ScheduleRuleSet> ruleSets, HolidayTemplates holidayTemplates, List<DateRange> customRanges})`

- [ ] **Step 1: 写 date_type.dart（枚举）**

`lib/data/models/date_type.dart`：

```dart
/// 日期类型。家长面对的"可命名概念"，而非具体日期。
///
/// 新增类型（如节日特播）= 扩展此枚举 + 对应 Classifier 判定分支。
enum DateType {
  weekday, // 工作日（周一至周五）
  weekend, // 周末（周六、周日）
  summerHoliday, // 暑假
  winterHoliday, // 寒假
  publicHoliday, // 法定节假日（内置表，需维护具体日期）
  customRange, // 家长自定义日期范围
}

/// 规律类型——决定 DateTypeClassifier 如何判定命中。
enum RecurrenceKind {
  weekdayRule, // 看 weekday：weekday / weekend
  annualRange, // 看 MM-DD：summerHoliday / winterHoliday
  fixedDates, // 看具体 yyyy-MM-dd：publicHoliday
  fixedRange, // 看具体日期范围：customRange
}
```

- [ ] **Step 2: 写 schedule_mode.dart（枚举，沿用初始架构 spec）**

`lib/data/models/schedule_mode.dart`：

```dart
/// 排播模式（沿用初始架构 spec §2.1）。
///
/// - strict：到指定时间才能看对应集
/// - daily：今日计划 N 集，何时看由孩子决定
/// - hybrid：有建议时段，时段内可随时开始/暂停/回看
enum ScheduleMode { strict, daily, hybrid }
```

- [ ] **Step 3: 写 date_range.dart（freezed）**

`lib/data/models/date_range.dart`：

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'date_range.freezed.dart';
part 'date_range.g.dart';

/// 日期范围（含首尾当天）。
///
/// - annualRange 场景：start/end 仅用 MM-DD，年份忽略（存每年重复范围）。
/// - fixedRange 场景：start/end 为完整 yyyy-MM-dd。
@freezed
class DateRange with _$DateRange {
  const factory DateRange({
    required DateTime start,
    required DateTime end,
  }) = _DateRange;

  factory DateRange.fromJson(Map<String, dynamic> json) =>
      _$DateRangeFromJson(json);
}
```

- [ ] **Step 4: 写 ad_break_type.dart（枚举 + AdBreakRule freezed）**

`lib/data/models/ad_break_type.dart`：

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'ad_break_rule.freezed.dart';
part 'ad_break_rule.g.dart';

/// 广告插入点。
enum AdBreakType {
  preroll, // 片头：开播前
  midroll, // 片中：按 intervalMinutes 或 progressPercent 触发
  interroll, // 集间：两集之间
  postroll, // 片尾循环：计划集数播完后循环
}

/// 某插入点的广告规则（挂在 ScheduleRuleSet.adRules 里）。
///
/// 循环控制（loopEnabled）对所有 4 个插入点通用。
/// 编排逻辑（AdBreakPlanner）在 Phase 2 实现，本期只建数据模型。
@freezed
class AdBreakRule with _$AdBreakRule {
  const factory AdBreakRule({
    required AdBreakType type,
    @Default(false) bool enabled,
    String? collectionId, // enabled=true 时必填，引用 AdCollection（Phase 2）
    @Default(1) int count, // 每轮插几条
    @Default(0) int intervalMinutes, // 片中：每 N 分钟触发一次
    @Default(0) int progressPercent, // 片中：到 X% 触发
    @Default(false) bool loopEnabled, // 是否循环
    @Default(0) int loopIntervalMinutes, // 循环时每轮间隔（分钟）
  }) = _AdBreakRule;

  factory AdBreakRule.fromJson(Map<String, dynamic> json) =>
      _$AdBreakRuleFromJson(json);
}
```

> 说明：part 文件名用 `ad_break_rule.*`（与类名一致），文件本身叫 `ad_break_type.dart`（含枚举+规则）。这是 freezed 的 part 指令要求——part 文件名需与生成器输出名匹配。

- [ ] **Step 5: 写 show_plan.dart（freezed）**

`lib/data/models/show_plan.dart`：

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

import 'schedule_mode.dart';

part 'show_plan.freezed.dart';
part 'show_plan.g.dart';

/// 单个节目的今日播放计划。
///
/// showId + episodeCount 表达"播什么、几集"（daily 模式只需这两项）；
/// mode + startMinutes/endMinutes 表达"何时播"（strict/hybrid 用）。
@freezed
class ShowPlan with _$ShowPlan {
  const factory ShowPlan({
    required String showId,
    required int episodeCount, // 今天播几集
    @Default(<String>[]) List<String> episodeIds, // 可选：指定具体集；空=按顺序取
    @Default(ScheduleMode.daily) ScheduleMode mode, // 该节目的排播模式
    @Default(0) int startMinutes, // strict/hybrid 用：当天 0 点起的分钟数（1080=18:00）
    @Default(0) int endMinutes, // hybrid 用：0 表示无结束时间
  }) = _ShowPlan;

  factory ShowPlan.fromJson(Map<String, dynamic> json) =>
      _$ShowPlanFromJson(json);
}
```

- [ ] **Step 6: 写 schedule_rule_set.dart（freezed）**

`lib/data/models/schedule_rule_set.dart`：

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

import 'ad_break_type.dart';
import 'date_type.dart';
import 'show_plan.dart';

part 'schedule_rule_set.freezed.dart';
part 'schedule_rule_set.g.dart';

/// 某日期类型的完整排播规则。三维度全部挂在此：
/// ① 今日播什么（dailyShowPlan）
/// ② 每日总时长上限（dailyLimitMinutes）
/// ③ 广告规则（adRules，按插入点索引）
@freezed
class ScheduleRuleSet with _$ScheduleRuleSet {
  const factory ScheduleRuleSet({
    required DateType dateType,
    @Default(<ShowPlan>[]) List<ShowPlan> dailyShowPlan,
    @Default(0) int dailyLimitMinutes, // 0=不限
    @Default(<AdBreakType, AdBreakRule>{}) Map<AdBreakType, AdBreakRule> adRules,
  }) = _ScheduleRuleSet;

  factory ScheduleRuleSet.fromJson(Map<String, dynamic> json) =>
      _$ScheduleRuleSetFromJson(json);
}
```

> 注意：`Map<AdBreakType, AdBreakRule>` 的 JSON 序列化——json_serializable 对 enum key 的 Map 会用 key 的名字字符串。本期 Task 6 的仓储测试会验证往返一致。

- [ ] **Step 7: 写 holiday_templates.dart（freezed）**

`lib/data/models/holiday_templates.dart`：

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

import 'date_type.dart';

part 'holiday_templates.freezed.dart';
part 'holiday_templates.g.dart';

/// 单个假期模板定义。
///
/// - annualRange：start/end 用 "MM-DD"（每年重复，如暑假 07-01~08-31）
/// - fixedDates：dates 用完整 "yyyy-MM-dd"（法定假日，每年需维护）
@freezed
class HolidayTemplate with _$HolidayTemplate {
  const factory HolidayTemplate({
    required DateType type,
    required String name,
    required RecurrenceKind kind,
    String? start, // "MM-DD"（annualRange 用）
    String? end, // "MM-DD"（annualRange 用）
    @Default(<String>[]) List<String> dates, // "yyyy-MM-dd" 列表（fixedDates 用）
  }) = _HolidayTemplate;

  factory HolidayTemplate.fromJson(Map<String, dynamic> json) =>
      _$HolidayTemplateFromJson(json);
}

/// 全部假期模板集合（内置 + 家长微调覆盖）。
@freezed
class HolidayTemplates with _$HolidayTemplates {
  const factory HolidayTemplates({
    @Default(<HolidayTemplate>[]) List<HolidayTemplate> templates,
  }) = _HolidayTemplates;

  factory HolidayTemplates.fromJson(Map<String, dynamic> json) =>
      _$HolidayTemplatesFromJson(json);
}
```

- [ ] **Step 8: 写 schedule_config.dart（freezed）**

`lib/data/models/schedule_config.dart`：

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

import 'date_range.dart';
import 'date_type.dart';
import 'holiday_templates.dart';
import 'schedule_rule_set.dart';

part 'schedule_config.freezed.dart';
part 'schedule_config.g.dart';

/// 全局排播配置：按日期类型分组。
///
/// 取代原架构 spec 的平铺 List<ScheduleSlot>。
/// DateTypeClassifier 判定今天属哪种 DateType → 从 ruleSets 取对应规则集。
@freezed
class ScheduleConfig with _$ScheduleConfig {
  const factory ScheduleConfig({
    @Default(<DateType, ScheduleRuleSet>{})
    Map<DateType, ScheduleRuleSet> ruleSets, // 按 DateType 索引
    @Default(HolidayTemplates()) HolidayTemplates holidayTemplates,
    @Default(<DateRange>[]) List<DateRange> customRanges, // 家长自定义范围（优先级最高）
  }) = _ScheduleConfig;

  factory ScheduleConfig.fromJson(Map<String, dynamic> json) =>
      _$ScheduleConfigFromJson(json);
}
```

- [ ] **Step 9: 运行 build_runner 生成代码**

```bash
dart run build_runner build --delete-conflicting-outputs
```

Expected: `Succeeded after ...s with N outputs`。检查 `lib/data/models/` 下每个 freezed 模型生成 `.freezed.dart` + `.g.dart`（date_type.dart / schedule_mode.dart 无生成文件，纯枚举）。

- [ ] **Step 10: 静态分析**

```bash
flutter analyze lib/data/models/
```

Expected: `No issues found!`

- [ ] **Step 11: 写模型往返测试**

`test/data/models/models_test.dart`：

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/models/ad_break_type.dart';
import 'package:kids_tv/data/models/date_range.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/holiday_templates.dart';
import 'package:kids_tv/data/models/schedule_config.dart';
import 'package:kids_tv/data/models/schedule_mode.dart';
import 'package:kids_tv/data/models/schedule_rule_set.dart';
import 'package:kids_tv/data/models/show_plan.dart';

void main() {
  group('AdBreakRule', () {
    test('fromJson 解析正确', () {
      final json = {
        'type': 'midroll',
        'enabled': true,
        'collectionId': 'col_1',
        'count': 2,
        'intervalMinutes': 10,
        'progressPercent': 0,
        'loopEnabled': false,
        'loopIntervalMinutes': 0,
      };
      final r = AdBreakRule.fromJson(json);
      expect(r.type, AdBreakType.midroll);
      expect(r.enabled, true);
      expect(r.count, 2);
      expect(r.intervalMinutes, 10);
    });

    test('toJson 往返一致', () {
      const r = AdBreakRule(type: AdBreakType.preroll, enabled: true, count: 3);
      final rt = AdBreakRule.fromJson(r.toJson());
      expect(rt, r);
    });
  });

  group('ShowPlan', () {
    test('默认 mode 为 daily', () {
      const p = ShowPlan(showId: 'show_1', episodeCount: 2);
      expect(p.mode, ScheduleMode.daily);
      expect(p.episodeIds, isEmpty);
      expect(p.startMinutes, 0);
    });

    test('strict 模式带时段往返一致', () {
      const p = ShowPlan(
        showId: 'show_1',
        episodeCount: 1,
        mode: ScheduleMode.strict,
        startMinutes: 1080,
      );
      final rt = ShowPlan.fromJson(p.toJson());
      expect(rt, p);
      expect(rt.mode, ScheduleMode.strict);
      expect(rt.startMinutes, 1080);
    });
  });

  group('ScheduleRuleSet', () {
    test('含 adRules 的 Map 往返一致', () {
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        dailyLimitMinutes: 30,
        adRules: {
          AdBreakType.preroll: AdBreakRule(type: AdBreakType.preroll, count: 1),
          AdBreakType.interroll:
              AdBreakRule(type: AdBreakType.interroll, count: 2),
        },
        dailyShowPlan: [ShowPlan(showId: 'show_1', episodeCount: 3)],
      );
      final rt = ScheduleRuleSet.fromJson(rule.toJson());
      expect(rt, rule);
      expect(rt.adRules.length, 2);
      expect(rt.adRules[AdBreakType.preroll]?.count, 1);
    });
  });

  group('HolidayTemplates', () {
    test('解析 annualRange 与 fixedDates', () {
      final json = {
        'templates': [
          {
            'type': 'summerHoliday',
            'name': '暑假',
            'kind': 'annualRange',
            'start': '07-01',
            'end': '08-31',
          },
          {
            'type': 'publicHoliday',
            'name': '法定节假日',
            'kind': 'fixedDates',
            'dates': ['2026-01-01', '2026-05-01'],
          },
        ],
      };
      final t = HolidayTemplates.fromJson(json);
      expect(t.templates.length, 2);
      expect(t.templates[0].type, DateType.summerHoliday);
      expect(t.templates[0].start, '07-01');
      expect(t.templates[1].dates, ['2026-01-01', '2026-05-01']);
    });
  });

  group('ScheduleConfig', () {
    test('默认值正确', () {
      const c = ScheduleConfig();
      expect(c.ruleSets, isEmpty);
      expect(c.customRanges, isEmpty);
      expect(c.holidayTemplates.templates, isEmpty);
    });

    test('含 ruleSets 的 Map 往返一致', () {
      const c = ScheduleConfig(
        ruleSets: {
          DateType.weekday: ScheduleRuleSet(
            dateType: DateType.weekday,
            dailyLimitMinutes: 30,
          ),
        },
      );
      final rt = ScheduleConfig.fromJson(c.toJson());
      expect(rt, c);
      expect(rt.ruleSets[DateType.weekday]?.dailyLimitMinutes, 30);
    });
  });

  group('DateRange', () {
    test('toJson/fromJson 往返一致', () {
      final r = DateRange(
        start: DateTime(2026, 7, 1),
        end: DateTime(2026, 8, 31),
      );
      final rt = DateRange.fromJson(r.toJson());
      expect(rt, r);
    });
  });
}
```

- [ ] **Step 12: 运行测试**

```bash
flutter test test/data/models/models_test.dart
```

Expected: 全部 PASS（6 组测试）。若 Map 往返失败，检查 json_serializable 对 enum-key Map 的处理（默认用 enum.name 作 key）。

- [ ] **Step 13: 提交**

```bash
git add -A
git commit -m "feat: 添加排播数据模型（DateType/ScheduleRuleSet/ScheduleConfig 等）与单元测试"
```

---

### Task 4: DateTypeClassifier（策略：日期 → DateType）

**Files:**
- Create: `lib/data/schedule/date_type_classifier.dart`
- Test: `test/schedule_engine/date_type_classifier_test.dart`

**Interfaces:**
- Consumes: `DateType`、`RecurrenceKind`（Task 3）、`DateRange`（Task 3）、`HolidayTemplates`/`HolidayTemplate`（Task 3）。
- Produces: `DateTypeClassifier`（抽象）、`DefaultDateTypeClassifier`（默认实现）。签名：
  - `DateType classify(DateTime date)`
- Task 5（ScheduleResolver）与 Task 8（ScheduleEngine）调用 `classify`。

- [ ] **Step 1: 写失败测试**

`test/schedule_engine/date_type_classifier_test.dart`：

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/models/date_range.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/holiday_templates.dart';
import 'package:kids_tv/data/schedule/date_type_classifier.dart';

void main() {
  /// 构造默认分类器（暑假 07-01~08-31，寒假 01-20~02-28，法定假日含 2026-01-01）。
  DefaultDateTypeClassifier buildClassifier({
    List<DateRange> customRanges = const [],
    List<HolidayTemplate> templates = const [],
  }) {
    final defaultTemplates = [
      const HolidayTemplate(
        type: DateType.summerHoliday,
        name: '暑假',
        kind: RecurrenceKind.annualRange,
        start: '07-01',
        end: '08-31',
      ),
      const HolidayTemplate(
        type: DateType.winterHoliday,
        name: '寒假',
        kind: RecurrenceKind.annualRange,
        start: '01-20',
        end: '02-28',
      ),
      const HolidayTemplate(
        type: DateType.publicHoliday,
        name: '法定节假日',
        kind: RecurrenceKind.fixedDates,
        dates: ['2026-01-01', '2026-05-01', '2026-10-01'],
      ),
    ];
    return DefaultDateTypeClassifier(
      customRanges: customRanges,
      holidayTemplates: HolidayTemplates(templates: [...defaultTemplates, ...templates]),
    );
  }

  group('DefaultDateTypeClassifier', () {
    test('暑假范围外的周三判定为 weekday', () {
      final c = buildClassifier();
      // 2026-05-13 周三，不在任何假期范围
      expect(c.classify(DateTime(2026, 5, 13)), DateType.weekday);
    });

    test('周六判定为 weekend', () {
      final c = buildClassifier();
      // 2026-09-19 周六，不在任何假期范围
      expect(c.classify(DateTime(2026, 9, 19)), DateType.weekend);
    });

    test('暑假范围内的周三判定为 summerHoliday（优先级高于 weekday）', () {
      final c = buildClassifier();
      // 2026-07-15 周三，在 07-01~08-31 内
      expect(c.classify(DateTime(2026, 7, 15)), DateType.summerHoliday);
    });

    test('暑假结束次周一判定为 weekday', () {
      final c = buildClassifier();
      // 2026-09-07 周一，暑假已结束
      expect(c.classify(DateTime(2026, 9, 7)), DateType.weekday);
    });

    test('寒假范围内判定为 winterHoliday', () {
      final c = buildClassifier();
      // 2026-02-10 在 01-20~02-28 内
      expect(c.classify(DateTime(2026, 2, 10)), DateType.winterHoliday);
    });

    test('法定节假日具体日期判定为 publicHoliday（优先级高于寒暑假）', () {
      final c = buildClassifier();
      // 2026-01-01 元旦
      expect(c.classify(DateTime(2026, 1, 1)), DateType.publicHoliday);
    });

    test('自定义范围优先级最高（覆盖法定假日）', () {
      final c = buildClassifier(
        customRanges: [
          DateRange(start: DateTime(2026, 1, 1), end: DateTime(2026, 1, 3)),
        ],
      );
      // 2026-01-01 既是法定假日又在自定义范围 → customRange 胜出
      expect(c.classify(DateTime(2026, 1, 1)), DateType.customRange);
    });

    test('暑假跨年边界：次年同月日仍命中（annualRange 每年重复）', () {
      final c = buildClassifier();
      expect(c.classify(DateTime(2027, 7, 20)), DateType.summerHoliday);
    });

    test('暑假结束当天仍命中（含首尾）', () {
      final c = buildClassifier();
      expect(c.classify(DateTime(2026, 8, 31)), DateType.summerHoliday);
      expect(c.classify(DateTime(2026, 9, 1)), DateType.weekday);
    });

    test('无任何模板时周六仍判为 weekend', () {
      final c = DefaultDateTypeClassifier(
        customRanges: [],
        holidayTemplates: const HolidayTemplates(templates: []),
      );
      expect(c.classify(DateTime(2026, 7, 18)), DateType.weekend);
    });
  });
}
```

- [ ] **Step 2: 运行测试验证失败**

```bash
flutter test test/schedule_engine/date_type_classifier_test.dart
```

Expected: FAIL，报 `date_type_classifier.dart` 不存在 / `DefaultDateTypeClassifier` 未定义。

- [ ] **Step 3: 写 DateTypeClassifier 抽象 + DefaultDateTypeClassifier 实现**

`lib/data/schedule/date_type_classifier.dart`：

```dart
import '../models/date_range.dart';
import '../models/date_type.dart';
import '../models/holiday_templates.dart';

/// 判定日期属于哪种 [DateType]。纯函数，无 Flutter 依赖。
///
/// 新增日期类型 = 扩展 [DateType] 枚举 + 在实现里加判定分支（OCP）。
abstract class DateTypeClassifier {
  /// 判定 [date] 属于哪种日期类型。
  DateType classify(DateTime date);
}

/// 默认实现：按优先级链式判定。
///
/// 优先级（高→低）：
/// 1. customRange（家长自定义范围）
/// 2. publicHoliday（法定节假日具体日期）
/// 3. summerHoliday / winterHoliday（annualRange 月日范围）
/// 4. weekend（周六/周日）
/// 5. weekday（默认）
class DefaultDateTypeClassifier implements DateTypeClassifier {
  /// 构造。
  const DefaultDateTypeClassifier({
    required this.customRanges,
    required this.holidayTemplates,
  });

  /// 家长自定义日期范围（优先级最高）。
  final List<DateRange> customRanges;

  /// 内置 + 家长微调后的假期模板。
  final HolidayTemplates holidayTemplates;

  @override
  DateType classify(DateTime date) {
    // 1. customRange（按具体日期匹配，含首尾）
    for (final r in customRanges) {
      if (!_dateOnly(date).isBefore(_dateOnly(r.start)) &&
          !_dateOnly(date).isAfter(_dateOnly(r.end))) {
        return DateType.customRange;
      }
    }

    // 按类型索引模板，避免多次遍历
    final byType = <DateType, HolidayTemplate>{};
    for (final t in holidayTemplates.templates) {
      byType[t.type] = t; // 同类型后写覆盖
    }

    // 2. publicHoliday（fixedDates：具体 yyyy-MM-dd）
    final public = byType[DateType.publicHoliday];
    if (public != null && public.kind == RecurrenceKind.fixedDates) {
      final ymd = _ymd(date);
      if (public.dates.contains(ymd)) {
        return DateType.publicHoliday;
      }
    }

    // 3. annualRange（寒暑假：MM-DD 范围，每年重复）
    for (final type in const [DateType.summerHoliday, DateType.winterHoliday]) {
      final t = byType[type];
      if (t != null &&
          t.kind == RecurrenceKind.annualRange &&
          t.start != null &&
          t.end != null) {
        if (_isInAnnualRange(date, t.start!, t.end!)) {
          return type;
        }
      }
    }

    // 4. weekend / 5. weekday
    final w = date.weekday; // DateTime.monday=1 ... sunday=7
    return (w == DateTime.saturday || w == DateTime.sunday)
        ? DateType.weekend
        : DateType.weekday;
  }

  /// 把日期截断到 0 点，便于范围比较。
  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// 格式化为 yyyy-MM-dd。
  String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// 判定 date 的 MM-DD 是否落在 [start, end]（含首尾，支持跨年）。
  ///
  /// start/end 格式 "MM-DD"。跨年场景（如 12-01~01-31）需特殊处理。
  bool _isInAnnualRange(DateTime date, String start, String end) {
    final cur = _md(date); // "MM-DD"
    final s = _normalizeMd(start);
    final e = _normalizeMd(end);
    if (s <= e) {
      // 不跨年：start <= cur <= end
      return cur.compareTo(s) >= 0 && cur.compareTo(e) <= 0;
    }
    // 跨年：cur >= start 或 cur <= end
    return cur.compareTo(s) >= 0 || cur.compareTo(e) <= 0;
  }

  /// 格式化为 MM-DD（补零）。
  String _md(DateTime d) =>
      '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// 规范化 MM-DD（补零），容忍输入 "7-1"。
  String _normalizeMd(String md) {
    final parts = md.split('-');
    if (parts.length != 2) return md;
    final m = parts[0].padLeft(2, '0');
    final d = parts[1].padLeft(2, '0');
    return '$m-$d';
  }
}
```

- [ ] **Step 4: 运行测试验证通过**

```bash
flutter test test/schedule_engine/date_type_classifier_test.dart
```

Expected: 全部 10 个测试 PASS。注意 weekday 测试用的日期（2026-05-13）必须在暑假范围外，否则会返回 summerHoliday 而非 weekday。

- [ ] **Step 5: 静态分析**

```bash
flutter analyze lib/data/schedule/ test/schedule_engine/
```

Expected: `No issues found!`

- [ ] **Step 6: 提交**

```bash
git add -A
git commit -m "feat: 添加 DateTypeClassifier（日期→类型判定，含优先级与寒暑假跨年）与测试"
```

---

### Task 5: ScheduleResolver（DateType → 规则集）

**Files:**
- Create: `lib/data/schedule/schedule_resolver.dart`
- Test: `test/schedule_engine/schedule_resolver_test.dart`

**Interfaces:**
- Consumes: `ScheduleConfig`、`ScheduleRuleSet`、`DateType`（Task 3）。
- Produces: `ScheduleResolver`。签名：
  - `ScheduleRuleSet resolve(DateType type)` —— 返回该类型的规则集；若未配置返回该类型的默认空规则集。
  - `ScheduleResolver(ScheduleConfig config)` —— 构造接收全局配置。
- Task 8（ScheduleEngine）调用 `resolve`。

- [ ] **Step 1: 写失败测试**

`test/schedule_engine/schedule_resolver_test.dart`：

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/schedule_config.dart';
import 'package:kids_tv/data/models/schedule_rule_set.dart';
import 'package:kids_tv/data/models/show_plan.dart';
import 'package:kids_tv/data/schedule/schedule_resolver.dart';

void main() {
  group('ScheduleResolver', () {
    test('返回已配置的规则集', () {
      const weekdayRule = ScheduleRuleSet(
        dateType: DateType.weekday,
        dailyLimitMinutes: 30,
        dailyShowPlan: [ShowPlan(showId: 'show_1', episodeCount: 2)],
      );
      const config = ScheduleConfig(
        ruleSets: {DateType.weekday: weekdayRule},
      );
      final resolver = ScheduleResolver(config);
      expect(resolver.resolve(DateType.weekday), weekdayRule);
    });

    test('未配置的类型返回该类型的空默认规则集', () {
      const config = ScheduleConfig(); // 空
      final resolver = ScheduleResolver(config);
      final result = resolver.resolve(DateType.summerHoliday);
      expect(result.dateType, DateType.summerHoliday);
      expect(result.dailyShowPlan, isEmpty);
      expect(result.dailyLimitMinutes, 0);
      expect(result.adRules, isEmpty);
    });

    test('每个 DateType 都能取到默认值（不抛异常）', () {
      const config = ScheduleConfig();
      final resolver = ScheduleResolver(config);
      for (final type in DateType.values) {
        final r = resolver.resolve(type);
        expect(r.dateType, type);
      }
    });
  });
}
```

- [ ] **Step 2: 运行测试验证失败**

```bash
flutter test test/schedule_engine/schedule_resolver_test.dart
```

Expected: FAIL，`ScheduleResolver` 未定义。

- [ ] **Step 3: 写 ScheduleResolver**

`lib/data/schedule/schedule_resolver.dart`：

```dart
import '../models/date_type.dart';
import '../models/schedule_config.dart';
import '../models/schedule_rule_set.dart';

/// 按 [DateType] 取今日排播规则集。纯函数，无 Flutter 依赖。
///
/// 给定 [DateType]，从 [ScheduleConfig.ruleSets] 查对应规则集；
/// 未配置则返回该类型的空默认规则集（dailyShowPlan 空、dailyLimitMinutes 0）。
class ScheduleResolver {
  /// 构造。
  const ScheduleResolver(this.config);

  /// 全局排播配置。
  final ScheduleConfig config;

  /// 取 [type] 对应的规则集；未配置返回空默认。
  ScheduleRuleSet resolve(DateType type) {
    return config.ruleSets[type] ?? ScheduleRuleSet(dateType: type);
  }
}
```

- [ ] **Step 4: 运行测试验证通过**

```bash
flutter test test/schedule_engine/schedule_resolver_test.dart
```

Expected: 全部 3 个测试 PASS。

- [ ] **Step 5: 提交**

```bash
git add -A
git commit -m "feat: 添加 ScheduleResolver（DateType→规则集，未配置返回空默认）与测试"
```

---

### Task 6: ScheduleRepository（GetStorage 持久化）

**Files:**
- Create: `lib/data/schedule/schedule_repository.dart`
- Test: `test/schedule_engine/schedule_repository_test.dart`

**Interfaces:**
- Consumes: `ScheduleConfig`（Task 3）、GetStorage（容器 `kids_tv`）。
- Produces: `ScheduleRepository`。签名：
  - `ScheduleConfig getConfig()` —— 读；首次无数据返回空默认 `ScheduleConfig()`。
  - `Future<void> saveConfig(ScheduleConfig config)` —— 写（JSON 序列化）。
  - `ScheduleRuleSet getRuleSet(DateType type)` —— 便捷读：`getConfig().ruleSets[type] ?? 默认`。
- Task 8（ScheduleEngine）与 Phase 4 家长区会调用。
- **依赖注入**：构造接收 `GetStorage` 实例（便于测试注入 mock/真实容器）。

- [ ] **Step 1: 写失败测试**

`test/schedule_engine/schedule_repository_test.dart`：

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:kids_tv/data/models/ad_break_type.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/schedule_config.dart';
import 'package:kids_tv/data/models/schedule_rule_set.dart';
import 'package:kids_tv/data/models/show_plan.dart';
import 'package:kids_tv/data/schedule/schedule_repository.dart';

void main() {
  // 用独立测试容器名，避免污染真实 kids_tv 容器。
  const testBox = 'kids_tv_schedule_test';
  late GetStorage box;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await GetStorage.init(testBox);
    box = GetStorage(testBox);
    await box.erase();
  });

  tearDown(() async {
    await box.erase();
  });

  group('ScheduleRepository', () {
    test('首次读取返回空默认 ScheduleConfig', () {
      final repo = ScheduleRepository(box);
      final config = repo.getConfig();
      expect(config.ruleSets, isEmpty);
      expect(config.customRanges, isEmpty);
    });

    test('保存后读取往返一致（含 ruleSets Map）', () async {
      final repo = ScheduleRepository(box);
      const original = ScheduleConfig(
        ruleSets: {
          DateType.weekday: ScheduleRuleSet(
            dateType: DateType.weekday,
            dailyLimitMinutes: 45,
            dailyShowPlan: [ShowPlan(showId: 'show_1', episodeCount: 3)],
            adRules: {
              AdBreakType.preroll:
                  AdBreakRule(type: AdBreakType.preroll, enabled: true, count: 2),
            },
          ),
          DateType.weekend: ScheduleRuleSet(
            dateType: DateType.weekend,
            dailyLimitMinutes: 90,
          ),
        },
      );
      await repo.saveConfig(original);
      final loaded = repo.getConfig();
      expect(loaded, original);
      expect(loaded.ruleSets[DateType.weekday]?.dailyLimitMinutes, 45);
      expect(loaded.ruleSets[DateType.weekday]?.adRules[AdBreakType.preroll]?.count, 2);
      expect(loaded.ruleSets[DateType.weekend]?.dailyLimitMinutes, 90);
    });

    test('getRuleSet 未配置返回空默认', () {
      final repo = ScheduleRepository(box);
      final r = repo.getRuleSet(DateType.summerHoliday);
      expect(r.dateType, DateType.summerHoliday);
      expect(r.dailyShowPlan, isEmpty);
    });

    test('getRuleSet 已配置返回存储值', () async {
      final repo = ScheduleRepository(box);
      const config = ScheduleConfig(
        ruleSets: {
          DateType.weekday: ScheduleRuleSet(
            dateType: DateType.weekday,
            dailyLimitMinutes: 30,
          ),
        },
      );
      await repo.saveConfig(config);
      expect(repo.getRuleSet(DateType.weekday).dailyLimitMinutes, 30);
    });
  });
}
```

- [ ] **Step 2: 运行测试验证失败**

```bash
flutter test test/schedule_engine/schedule_repository_test.dart
```

Expected: FAIL，`ScheduleRepository` 未定义。

- [ ] **Step 3: 写 ScheduleRepository**

`lib/data/schedule/schedule_repository.dart`：

```dart
import 'dart:convert';

import 'package:get_storage/get_storage.dart';

import '../models/date_type.dart';
import '../models/schedule_config.dart';
import '../models/schedule_rule_set.dart';

/// 排播配置仓储：用 GetStorage 持久化 [ScheduleConfig]。
///
/// 唯一读写排播配置的出口。构造接收 [GetStorage] 实例，
/// 便于测试注入独立容器（生产用 `kids_tv` 容器）。
class ScheduleRepository {
  /// 构造。
  ///
  /// [box] 为已初始化的 GetStorage 容器。生产环境传 `GetStorage('kids_tv')`。
  ScheduleRepository(this.box);

  final GetStorage box;

  /// GetStorage 存储键。
  static const String _key = 'schedule_config';

  /// 读取全局配置；无数据返回空默认。
  ScheduleConfig getConfig() {
    final raw = box.read<String>(_key);
    if (raw == null) return const ScheduleConfig();
    return ScheduleConfig.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  /// 保存全局配置（JSON 序列化）。
  Future<void> saveConfig(ScheduleConfig config) async {
    await box.write(_key, jsonEncode(config.toJson()));
  }

  /// 便捷读：取 [type] 的规则集；未配置返回空默认。
  ScheduleRuleSet getRuleSet(DateType type) {
    return getConfig().ruleSets[type] ?? ScheduleRuleSet(dateType: type);
  }
}
```

- [ ] **Step 4: 运行测试验证通过**

```bash
flutter test test/schedule_engine/schedule_repository_test.dart
```

Expected: 全部 4 个测试 PASS。若 Map 往返失败，检查 `ScheduleConfig.toJson()` 对 `Map<DateType, ScheduleRuleSet>` 的输出。

- [ ] **Step 5: 静态分析**

```bash
flutter analyze lib/data/schedule/ test/schedule_engine/
```

Expected: `No issues found!`

- [ ] **Step 6: 提交**

```bash
git add -A
git commit -m "feat: 添加 ScheduleRepository（GetStorage 持久化 ScheduleConfig）与测试"
```

---

### Task 7: 内置假期模板种子（holiday_templates.json）

**Files:**
- Create: `assets/content/holiday_templates.json`

**Interfaces:**
- Consumes: `HolidayTemplates` 模型（Task 3）的 JSON schema。
- Produces: 开箱即用的假期模板数据，未来家长区可"一键启用"并微调。本期只建数据文件 + 加载测试，不接 UI（UI 在 Phase 4）。

- [ ] **Step 1: 写 holiday_templates.json**

`assets/content/holiday_templates.json`：

```json
{
  "templates": [
    { "type": "summerHoliday", "name": "暑假", "kind": "annualRange", "start": "07-01", "end": "08-31" },
    { "type": "winterHoliday", "name": "寒假", "kind": "annualRange", "start": "01-20", "end": "02-28" },
    { "type": "publicHoliday", "name": "元旦", "kind": "fixedDates", "dates": ["2026-01-01"] },
    { "type": "publicHoliday", "name": "春节", "kind": "fixedDates", "dates": ["2026-02-17", "2026-02-18", "2026-02-19", "2026-02-20", "2026-02-21", "2026-02-22", "2026-02-23"] },
    { "type": "publicHoliday", "name": "清明节", "kind": "fixedDates", "dates": ["2026-04-05", "2026-04-06", "2026-04-07"] },
    { "type": "publicHoliday", "name": "劳动节", "kind": "fixedDates", "dates": ["2026-05-01", "2026-05-02", "2026-05-03"] },
    { "type": "publicHoliday", "name": "端午节", "kind": "fixedDates", "dates": ["2026-06-19", "2026-06-20", "2026-06-21"] },
    { "type": "publicHoliday", "name": "中秋节", "kind": "fixedDates", "dates": ["2026-09-25", "2026-09-26", "2026-09-27"] },
    { "type": "publicHoliday", "name": "国庆节", "kind": "fixedDates", "dates": ["2026-10-01", "2026-10-02", "2026-10-03", "2026-10-04", "2026-10-05", "2026-10-06", "2026-10-07"] }
  ]
}
```

> 说明：法定假日 dates 为 2026 年示例（按中国大陆常见安排，实际以当年官方公告为准）。家长可用 customRange 替代或微调。

- [ ] **Step 2: 写资源加载测试**

`test/schedule_engine/holiday_templates_seed_test.dart`：

```dart
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/holiday_templates.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('holiday_templates.json 能加载并解析为 HolidayTemplates', () async {
    final raw = await rootBundle.loadString('assets/content/holiday_templates.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final templates = HolidayTemplates.fromJson(decoded);

    expect(templates.templates, isNotEmpty);

    // 暑假模板存在且是 annualRange
    final summer = templates.templates.firstWhere(
      (t) => t.type == DateType.summerHoliday,
    );
    expect(summer.kind, RecurrenceKind.annualRange);
    expect(summer.start, '07-01');
    expect(summer.end, '08-31');

    // 至少有一个法定假日模板
    final hasPublic = templates.templates.any(
      (t) => t.type == DateType.publicHoliday,
    );
    expect(hasPublic, true);
  });
}
```

- [ ] **Step 3: 运行测试**

```bash
flutter test test/schedule_engine/holiday_templates_seed_test.dart
```

Expected: PASS。若报 `Unable to load asset`，确认 `pubspec.yaml` 的 `assets:` 含 `- assets/content/`（Task 2 已确保）。

- [ ] **Step 4: 提交**

```bash
git add -A
git commit -m "feat: 添加内置假期模板种子（寒暑假+2026法定假日）与加载测试"
```

---

### Task 8: ScheduleEngine 门面 + 全量回归

**Files:**
- Create: `lib/features/schedule/schedule_engine.dart`
- Test: `test/schedule_engine/schedule_engine_test.dart`

**Interfaces:**
- Consumes: `DateTypeClassifier`（Task 4）、`ScheduleResolver`（Task 5）、`ScheduleConfig`（Task 3）。
- Produces: `ScheduleEngine`——薄门面，组合 classifier + resolver，提供"给定日期取今日规则集"的一站式入口。签名：
  - `ScheduleEngine({required DateTypeClassifier classifier, required ScheduleResolver resolver})`
  - `ScheduleRuleSet ruleFor(DateTime date)` —— 判定 DateType → 取规则集。
  - `DateType typeOf(DateTime date)` —— 仅判定类型。
- 未来 `ScheduleController`（首页）调 `ruleFor(DateTime.now())` 取今日规则。

- [ ] **Step 1: 写失败测试**

`test/schedule_engine/schedule_engine_test.dart`：

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/holiday_templates.dart';
import 'package:kids_tv/data/models/schedule_config.dart';
import 'package:kids_tv/data/models/schedule_rule_set.dart';
import 'package:kids_tv/data/schedule/date_type_classifier.dart';
import 'package:kids_tv/data/schedule/schedule_resolver.dart';
import 'package:kids_tv/features/schedule/schedule_engine.dart';

void main() {
  /// 构造含暑假模板 + weekday/summerHoliday 规则的引擎。
  ScheduleEngine buildEngine() {
    final classifier = DefaultDateTypeClassifier(
      customRanges: const [],
      holidayTemplates: const HolidayTemplates(
        templates: [
          HolidayTemplate(
            type: DateType.summerHoliday,
            name: '暑假',
            kind: RecurrenceKind.annualRange,
            start: '07-01',
            end: '08-31',
          ),
        ],
      ),
    );
    const config = ScheduleConfig(
      ruleSets: {
        DateType.weekday: ScheduleRuleSet(
          dateType: DateType.weekday,
          dailyLimitMinutes: 30,
        ),
        DateType.summerHoliday: ScheduleRuleSet(
          dateType: DateType.summerHoliday,
          dailyLimitMinutes: 120,
        ),
      },
    );
    return ScheduleEngine(
      classifier: classifier,
      resolver: ScheduleResolver(config),
    );
  }

  group('ScheduleEngine', () {
    test('typeOf 暑假日期返回 summerHoliday', () {
      final engine = buildEngine();
      expect(engine.typeOf(DateTime(2026, 7, 20)), DateType.summerHoliday);
    });

    test('ruleFor 暑假日期返回暑假规则集（dailyLimit=120）', () {
      final engine = buildEngine();
      final rule = engine.ruleFor(DateTime(2026, 7, 20));
      expect(rule.dateType, DateType.summerHoliday);
      expect(rule.dailyLimitMinutes, 120);
    });

    test('ruleFor 普通工作日返回 weekday 规则集（dailyLimit=30）', () {
      final engine = buildEngine();
      // 2026-09-16 周三，非假期
      final rule = engine.ruleFor(DateTime(2026, 9, 16));
      expect(rule.dateType, DateType.weekday);
      expect(rule.dailyLimitMinutes, 30);
    });

    test('ruleFor 未配置的 DateType 返回空默认', () {
      final engine = buildEngine();
      // 2026-09-19 周六，非假期 → weekend（未配置规则集）
      final rule = engine.ruleFor(DateTime(2026, 9, 19));
      expect(rule.dateType, DateType.weekend);
      expect(rule.dailyShowPlan, isEmpty);
      expect(rule.dailyLimitMinutes, 0);
    });
  });
}
```

- [ ] **Step 2: 运行测试验证失败**

```bash
flutter test test/schedule_engine/schedule_engine_test.dart
```

Expected: FAIL，`ScheduleEngine` 未定义。

- [ ] **Step 3: 写 ScheduleEngine**

`lib/features/schedule/schedule_engine.dart`：

```dart
import '../../data/models/date_type.dart';
import '../../data/models/schedule_rule_set.dart';
import '../../data/schedule/date_type_classifier.dart';
import '../../data/schedule/schedule_resolver.dart';

/// 排播判定门面：组合 [DateTypeClassifier] + [ScheduleResolver]，
/// 提供"给定日期 → 今日规则集"的一站式入口。
///
/// 未来 [ScheduleController]（首页）调 `ruleFor(DateTime.now())` 取今日规则。
class ScheduleEngine {
  /// 构造。
  const ScheduleEngine({
    required this.classifier,
    required this.resolver,
  });

  /// 日期类型判定器。
  final DateTypeClassifier classifier;

  /// 规则集解析器。
  final ScheduleResolver resolver;

  /// 判定 [date] 的日期类型。
  DateType typeOf(DateTime date) => classifier.classify(date);

  /// 判定 [date] 的日期类型并返回对应规则集。
  ScheduleRuleSet ruleFor(DateTime date) => resolver.resolve(typeOf(date));
}
```

- [ ] **Step 4: 运行测试验证通过**

```bash
flutter test test/schedule_engine/schedule_engine_test.dart
```

Expected: 全部 4 个测试 PASS。

- [ ] **Step 5: 全量回归测试**

```bash
flutter test
```

Expected: 全部 PASS（含本计划所有测试 + 既有 `test/widget_test.dart`）。若有既有测试失败，需排查是否本计划改动导致。

- [ ] **Step 6: 全项目静态分析**

```bash
flutter analyze
```

Expected: `No issues found!`（生成文件已排除）。

- [ ] **Step 7: 提交**

```bash
git add -A
git commit -m "feat: 添加 ScheduleEngine 门面（日期→规则集一站式入口）与全量回归测试"
```

---

## Phase 1 完成验收标准

- [ ] `flutter analyze` 全项目无 issue
- [ ] `flutter test` 全部通过（models + classifier + resolver + repository + seed + engine）
- [ ] `DateTypeClassifier`：给定日期能按优先级正确判定 DateType（含寒暑假跨年、法定假日、自定义范围覆盖）
- [ ] `ScheduleResolver`：给定 DateType 返回规则集，未配置返回空默认
- [ ] `ScheduleRepository`：GetStorage 存取 `ScheduleConfig` 往返一致（含 enum-key Map）
- [ ] `assets/content/holiday_templates.json` 可加载并解析
- [ ] `ScheduleEngine.ruleFor(date)` 一站式返回今日规则集

## 后续阶段（另写计划，不在本期）

- **Phase 2**：广告编排层（`AdBreakPlanner`/`EndScreenResolver`/`AdRepository`/`MediaSegment`/`PlaybackContext`）+ 花屏 asset
- **Phase 3**：播放器编排（`PlaybackController` 状态机 + media_kit 接线）
- **Phase 4**：家长区 CRUD UI（PIN + 4 个管理页）
