# Kids TV — 家长区 CRUD UI Phase 4 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 建立家长区完整 CRUD UI：PIN 进入 + 4 个管理页（广告素材/广告集合/排播规则集/假期模板），覆盖 spec §6 的全部配置对象管理，macOS 实跑验收。同时修复 Phase 3 遗留的两项 backlog（todayWatchedSeconds 累计、dailyLimitMinutes 生效）。

**Architecture:** Feature-first。家长区落 `lib/features/parental/`（controller + views + widgets）。`ParentalController` 协调 PIN 校验 + 4 类配置对象的 CRUD，依赖 Phase 1 `ScheduleRepository` + Phase 2 `GetStorageAdRepository` + Phase 3 `ContentRepository`。UI 用 GetX Obx 响应式 + 儿童友好明亮主题（家长区用更紧凑的表格/表单布局，与孩子播放页区分）。

**Tech Stack:** Flutter 3.44.4 (Dart 3.12.2), get 4.7.3, get_storage 2.1.1, freezed 3.2.5, 复用 Phase 1/2/3 全部 Repository。

## Global Constraints

- **目标平台**：macOS（本期需 macOS 实跑验收家长区 CRUD）。
- **状态管理 / DI**：统一 `get`；禁止 provider/riverpod/bloc。
- **本地存储**：`get_storage`，容器名固定 `kids_tv`；测试用独立容器。
- **PIN 安全**：本期明文存 4 位 PIN（沿用初始架构 spec，后续可换 hash）；默认 PIN `0000`。
- **删除需授权**（AGENTS.md）：UI 层删除操作必须弹**确认对话框**说明影响范围；**引用完整性检查**——删除被引用对象时阻断或提示。代码层 Agent 实现时删除前也要先说明影响等待确认。
- **目录结构**：`lib/features/parental/`（controller + views + widgets）。
- **TDD 强制**（AGENTS.md）：controller 逻辑先写失败测试（用 fake repository），再写实现。Widget 测试覆盖关键交互。
- **lint**：`prefer_const_constructors`、`prefer_const_literals_to_create_immutables`、`avoid_print`；禁止 `print()`，用 `debugPrint`；能 `const` 一律加。
- **注释**：公开 API/Controller/复杂 Widget 必须有中文 `///` 文档注释。
- **Git 提交**：每个 task 结束提交一次，`feat:`/`test:`/`chore:` 前缀 + 中文描述。**stage 时只 `git add` 本 task 文件**。
- **不删除**旧代码（删除需授权）；新页面落 `lib/features/parental/`。

## Scope Note（Phase 4 边界）

- **本期产出**：PIN 服务 + 4 个 CRUD 管理页 + ParentalController + 路由接线 + macOS 实跑；Phase 3 backlog 修复（todayWatchedSeconds 累计 + dailyLimitMinutes 生效）。
- **依赖**：Phase 1（ScheduleRepository/ScheduleConfig/ScheduleRuleSet/HolidayTemplates/DateType）、Phase 2（GetStorageAdRepository/AdCreative/AdCollection/AdBreakRule/AdBreakType）、Phase 3（ContentRepository/PlaybackController）。
- **关键架构差异说明**（spec §6.3 vs 实际实现）：
  - spec §6.3 把 CRUD 写在 `AdRepository` 接口上，但 Phase 2 实际拆分：`AdRepository`（抽象，仅 read/pick）+ `GetStorageAdRepository implements AdRepository`（额外有 CRUD）。**本期家长区直接用 `GetStorageAdRepository` 的 CRUD 方法**（addCreative/updateCreative/removeCreative/saveCollection/removeCollection）。
  - spec §6.3 的 `ScheduleRepository.getHolidayTemplates/saveHolidayTemplates` 在 Phase 1 未实现——假期模板存在 `ScheduleConfig.holidayTemplates` 里，通过 `getConfig`/`saveConfig` 间接读写。**本期不新增这些方法**，家长区直接操作 `ScheduleConfig.holidayTemplates` 后 `saveConfig`。
- **不在本期**：真实广告素材文件导入 UI（素材 assetPath 手填或占位，文件选择器 YAGNI）、多孩子档案、内容过滤、PIN hash 升级。
- **UI 精度**：本期交付**功能完整、布局清晰**的 CRUD 界面；"精美" polish（动画/自定义图标/高级视觉）作为后续迭代，避免本期失控。

## File Structure

```
kids-tv/
├── test/
│   └── parental/
│       ├── parental_service_test.dart         # Task 2
│       ├── parental_controller_test.dart      # Task 3
│       └── widgets/
│           └── delete_confirm_dialog_test.dart # Task 8
└── lib/
    ├── shared/
    │   └── services/
    │       └── parental_service.dart          # Task 2（PIN 校验服务）
    └── features/
        └── parental/
            ├── parental_controller.dart       # Task 3（PIN + CRUD 协调）
            ├── parental_view.dart             # Task 4（家长区主页 + PIN 入口）
            ├── ad_creatives_view.dart         # Task 5（广告素材 CRUD）
            ├── ad_collections_view.dart       # Task 6（广告集合 CRUD）
            ├── schedule_rules_view.dart       # Task 7（排播规则集编辑）
            ├── holiday_templates_view.dart    # Task 7（假期模板启用/微调）
            └── widgets/
                ├── pin_pad.dart               # Task 4（PIN 输入键盘）
                ├── delete_confirm_dialog.dart  # Task 8（删除确认+引用检查）
                └── rule_set_editor.dart        # Task 7（规则集表单）
```

**职责边界：**
- `lib/shared/services/parental_service.dart`：PIN 校验（明文，本期）+ 设置/读取 PIN。
- `lib/features/parental/parental_controller.dart`：PIN 状态 + 4 类配置对象的响应式列表 + CRUD 协调方法。
- 各 view：纯 UI，Obx 读 controller，调 controller 方法。

---

### Task 1: 验证 Phase 3 基线 + 切分支

**Files:** 无新增

- [ ] **Step 1: 确认 main 基线绿**

```bash
cd /Users/eskyfun/develop/private_project/kids-tv
git branch --show-current   # main
flutter test                # 期望 100/100 PASS
flutter analyze             # 期望 No issues found!
```

- [ ] **Step 2: 切分支**

```bash
git checkout -b feat/parental-phase4
git rev-parse HEAD   # 记为 BASE
```

无提交。

---

### Task 2: ParentalService（PIN 校验）

**Files:**
- Create: `lib/shared/services/parental_service.dart`
- Test: `test/parental/parental_service_test.dart`

**Interfaces:**
- Consumes: GetStorage（容器 `kids_tv`）。
- Produces: `ParentalService`。签名：
  - `ParentalService(GetStorage box)`
  - `bool verify(String pin)` —— 校验 PIN（明文比对，本期）
  - `String getPin()` / `Future<void> setPin(String pin)` —— 读写 PIN（4 位数字）
  - 默认 PIN `0000`（无存储时返回默认）
- Task 3（ParentalController）依赖此服务。

- [ ] **Step 1: 写失败测试**

`test/parental/parental_service_test.dart`：

```dart
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:kids_tv/shared/services/parental_service.dart';

void main() {
  const testBox = 'kids_tv_parental_test';
  late GetStorage box;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async {
      final dir = await Directory.systemTemp.createTemp('gs_parental_test_');
      return dir.path;
    });
    await GetStorage.init(testBox);
    box = GetStorage(testBox);
    await box.erase();
  });

  tearDown(() async => box.erase());

  group('ParentalService', () {
    test('无存储时默认 PIN 为 0000', () {
      expect(ParentalService(box).verify('0000'), true);
    });

    test('setPin 后 verify 用新 PIN 通过', () async {
      final svc = ParentalService(box);
      await svc.setPin('1234');
      expect(svc.verify('1234'), true);
      expect(svc.verify('0000'), false);
    });

    test('错误 PIN 校验失败', () async {
      final svc = ParentalService(box);
      await svc.setPin('9999');
      expect(svc.verify('0000'), false);
    });

    test('getPin 返回当前 PIN', () async {
      final svc = ParentalService(box);
      expect(svc.getPin(), '0000');
      await svc.setPin('4321');
      expect(svc.getPin(), '4321');
    });

    test('重启模拟（新实例同容器）PIN 持久', () async {
      await ParentalService(box).setPin('5678');
      expect(ParentalService(box).getPin(), '5678');
    });
  });
}
```

- [ ] **Step 2: 运行测试验证失败**

```bash
flutter test test/parental/parental_service_test.dart
```

Expected: FAIL，`ParentalService` 未定义。

- [ ] **Step 3: 写 ParentalService**

`lib/shared/services/parental_service.dart`：

```dart
import 'package:get_storage/get_storage.dart';

/// 家长区 PIN 校验服务。
///
/// 本期明文存储 4 位 PIN（沿用初始架构 spec，后续可升级 hash）。
/// 无存储记录时返回默认 PIN `0000`。
class ParentalService {
  /// 构造。box 为已初始化的 GetStorage 容器。
  ParentalService(this.box);

  final GetStorage box;

  static const String _pinKey = 'parental_pin';
  static const String _defaultPin = '0000';

  /// 校验 [pin] 是否正确。
  bool verify(String pin) => pin == getPin();

  /// 读取当前 PIN；无记录返回默认 `0000`。
  String getPin() => box.read<String>(_pinKey) ?? _defaultPin;

  /// 设置新 PIN（明文存储）。
  Future<void> setPin(String pin) async => box.write(_pinKey, pin);
}
```

- [ ] **Step 4: 运行测试验证通过**

```bash
flutter test test/parental/parental_service_test.dart
```

Expected: 全部 5 个测试 PASS。

- [ ] **Step 5: 静态分析 + 提交**

```bash
flutter analyze lib/shared/ test/parental/
git add lib/shared/services/parental_service.dart test/parental/parental_service_test.dart
git commit -m "feat: 添加 ParentalService（PIN 校验，明文存储，默认 0000）与测试"
```

---

### Task 3: ParentalController（PIN + CRUD 协调）

**Files:**
- Create: `lib/features/parental/parental_controller.dart`
- Test: `test/parental/parental_controller_test.dart`

**Interfaces:**
- Consumes: `ParentalService`（Task 2）、`GetStorageAdRepository`（Phase 2）、`ScheduleRepository`（Phase 1）、`ContentRepository`（Phase 3）。
- Produces: `ParentalController extends GetxController`。核心：
  - 响应式状态：`RxBool unlocked`、`RxList<AdCreative> creatives`、`RxList<AdCollection> collections`、`Rx<ScheduleConfig> scheduleConfig`
  - `Future<bool> unlock(String pin)` —— PIN 校验，成功后 reload 全部配置
  - 广告素材 CRUD：`addCreative/updateCreative/removeCreative`（删除前做引用检查，见 Task 8）
  - 广告集合 CRUD：`saveCollection/removeCollection`
  - 规则集：`saveRuleSet(DateType, ScheduleRuleSet)`、`getRuleSet(DateType)`
  - 假期模板：`enableTemplate(HolidayTemplate)`、`disableTemplate(DateType)`、`updateTemplateDates(...)`
  - `reloadAll()` —— 从仓储重载全部配置到 Rx

- [ ] **Step 1: 写失败测试**

`test/parental/parental_controller_test.dart`：

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/ad/get_storage_ad_repository.dart';
import 'package:kids_tv/data/models/ad_break_type.dart';
import 'package:kids_tv/data/models/ad_creative.dart';
import 'package:kids_tv/data/models/ad_collection.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/schedule_config.dart';
import 'package:kids_tv/data/models/schedule_rule_set.dart';
import 'package:kids_tv/features/parental/parental_controller.dart';
import 'package:kids_tv/shared/services/parental_service.dart';

void main() {
  /// 用内存 fake 构造 controller，避免 GetStorage。
  /// 注：ParentalController 构造接收 ParentalService + AdRepository + ScheduleRepository。
  /// 测试用 fake 实现注入。简化：本测试聚焦 PIN + 广告素材 CRUD，用 _FakeScheduleRepo。
  late ParentalController controller;

  setUp(() {
    // 见 Step 3：ParentalController 需要可注入的 fake。
    // 这里用最小 fake 验证核心逻辑。
  });

  group('ParentalController PIN', () {
    test('错误 PIN 不解锁', () async {
      // 构造：fake parentalService.verify 返回 false
      // expect(controller.unlocked.value, false)
    });

    test('正确 PIN 解锁并 reload', () async {
      // verify 返回 true → unlocked=true → creatives/collections 已加载
    });
  });

  group('ParentalController 广告素材 CRUD', () {
    test('addCreative 后 creatives 含该素材', () async {
      // controller.addCreative(...) → creatives.last == 该素材
    });

    test('removeCreative 后 creatives 不含该素材', () async {
      // 先 add，再 remove → creatives 不含
    });
  });

  group('ParentalController 规则集', () {
    test('saveRuleSet 后 getRuleSet 返回该规则', () async {
      // saveRuleSet(weekday, rule) → getRuleSet(weekday) == rule
    });
  });
}
```

> ⚠️ **测试需要可注入的 fake 仓储**。`ParentalService` 已是具体类（依赖 GetStorage），测试要么用 GetStorage 测试容器（同 Task 2），要么把 `ParentalService` 也抽成接口。**决策**：本期 `ParentalService` 保持具体类（PIN 逻辑极简，不值得抽接口），测试用 GetStorage 测试容器 + `InMemoryAdRepository`（Phase 2 已有）+ 内存 fake `ScheduleRepository`。

- [ ] **Step 2: 运行测试验证失败**

```bash
flutter test test/parental/parental_controller_test.dart
```

Expected: FAIL。

- [ ] **Step 3: 写 ParentalController**

`lib/features/parental/parental_controller.dart`：

```dart
import 'package:get/get.dart';

import '../../data/ad/ad_repository.dart';
import '../../data/models/ad_break_type.dart';
import '../../data/models/ad_collection.dart';
import '../../data/models/ad_creative.dart';
import '../../data/models/date_type.dart';
import '../../data/models/holiday_templates.dart';
import '../../data/models/schedule_config.dart';
import '../../data/models/schedule_rule_set.dart';
import '../../data/schedule/schedule_repository.dart';
import '../../shared/services/parental_service.dart';

/// 家长区控制器：PIN 校验 + 4 类配置对象的 CRUD 协调。
///
/// View 通过 Obx 读 unlocked/creatives/collections/scheduleConfig 等响应式状态，
/// 调用 CRUD 方法触发仓储写入后自动刷新列表。
class ParentalController extends GetxController {
  ParentalController({
    required this.parentalService,
    required this.adRepository,
    required this.scheduleRepository,
  });

  final ParentalService parentalService;
  final AdRepository adRepository;
  final ScheduleRepository scheduleRepository;

  // —— 响应式状态 ——
  final RxBool unlocked = false.obs;
  final RxList<AdCreative> creatives = <AdCreative>[].obs;
  final RxList<AdCollection> collections = <AdCollection>[].obs;
  final Rx<ScheduleConfig> scheduleConfig = const ScheduleConfig().obs;

  /// PIN 解锁；成功后 reload 全部配置。
  Future<bool> unlock(String pin) async {
    unlocked.value = parentalService.verify(pin);
    if (unlocked.value) await reloadAll();
    return unlocked.value;
  }

  /// 锁定（退出家长区）。
  void lock() => unlocked.value = false;

  /// 从仓储重载全部配置到响应式状态。
  Future<void> reloadAll() async {
    creatives.assignAll(_readCreatives());
    collections.assignAll(_readCollections());
    scheduleConfig.value = scheduleRepository.getConfig();
  }

  List<AdCreative> _readCreatives() {
    final repo = adRepository;
    if (repo is GetStorageAdRepository) return repo.getCreatives();
    return const [];
  }

  List<AdCollection> _readCollections() {
    final repo = adRepository;
    if (repo is GetStorageAdRepository) return repo.getCollections();
    return const [];
  }

  // —— 广告素材 CRUD ——
  Future<void> addCreative(AdCreative c) async {
    final repo = adRepository;
    if (repo is GetStorageAdRepository) {
      await repo.addCreative(c);
      creatives.assignAll(repo.getCreatives());
    }
  }

  Future<void> updateCreative(AdCreative c) async {
    final repo = adRepository;
    if (repo is GetStorageAdRepository) {
      await repo.updateCreative(c);
      creatives.assignAll(repo.getCreatives());
    }
  }

  /// 删除素材。返回是否被引用阻断（true=已删除，false=被引用）。
  /// 引用检查：该素材被某集合引用时阻断（Task 8 widget 弹确认）。
  Future<bool> removeCreative(String id) async {
    if (_isCreativeReferenced(id)) return false;
    final repo = adRepository;
    if (repo is GetStorageAdRepository) {
      await repo.removeCreative(id);
      creatives.assignAll(repo.getCreatives());
    }
    return true;
  }

  bool _isCreativeReferenced(String creativeId) {
    for (final col in collections) {
      if (col.creativeIds.contains(creativeId)) return true;
    }
    return false;
  }

  // —— 广告集合 CRUD ——
  Future<void> saveCollection(AdCollection c) async {
    final repo = adRepository;
    if (repo is GetStorageAdRepository) {
      await repo.saveCollection(c);
      collections.assignAll(repo.getCollections());
    }
  }

  /// 删除集合。返回是否被引用阻断。
  Future<bool> removeCollection(String id) async {
    if (_isCollectionReferenced(id)) return false;
    final repo = adRepository;
    if (repo is GetStorageAdRepository) {
      await repo.removeCollection(id);
      collections.assignAll(repo.getCollections());
    }
    return true;
  }

  bool _isCollectionReferenced(String collectionId) {
    for (final rule in scheduleConfig.value.ruleSets.values) {
      for (final adRule in rule.adRules.values) {
        if (adRule.collectionId == collectionId) return true;
      }
    }
    return false;
  }

  // —— 排播规则集 ——
  ScheduleRuleSet getRuleSet(DateType type) {
    return scheduleConfig.value.ruleSets[type] ?? ScheduleRuleSet(dateType: type);
  }

  Future<void> saveRuleSet(DateType type, ScheduleRuleSet rule) async {
    final cfg = scheduleConfig.value;
    final newRuleSets = Map<DateType, ScheduleRuleSet>.from(cfg.ruleSets);
    newRuleSets[type] = rule;
    scheduleConfig.value = cfg.copyWith(ruleSets: newRuleSets);
    await scheduleRepository.saveConfig(scheduleConfig.value);
  }

  // —— 假期模板 ——
  Future<void> enableTemplate(HolidayTemplate t) async {
    final cfg = scheduleConfig.value;
    final templates = [...cfg.holidayTemplates.templates, t];
    scheduleConfig.value = cfg.copyWith(
      holidayTemplates: cfg.holidayTemplates.copyWith(templates: templates),
    );
    await scheduleRepository.saveConfig(scheduleConfig.value);
  }

  Future<void> disableTemplate(DateType type) async {
    final cfg = scheduleConfig.value;
    final templates = cfg.holidayTemplates.templates.where((t) => t.type != type).toList();
    scheduleConfig.value = cfg.copyWith(
      holidayTemplates: cfg.holidayTemplates.copyWith(templates: templates),
    );
    await scheduleRepository.saveConfig(scheduleConfig.value);
  }

  Future<void> updateTemplateDates(DateType type, List<String> dates) async {
    final cfg = scheduleConfig.value;
    final templates = cfg.holidayTemplates.templates.map((t) {
      if (t.type == type) return t.copyWith(dates: dates);
      return t;
    }).toList();
    scheduleConfig.value = cfg.copyWith(
      holidayTemplates: cfg.holidayTemplates.copyWith(templates: templates),
    );
    await scheduleRepository.saveConfig(scheduleConfig.value);
  }
}
```

> 说明：controller 用 `adRepository is GetStorageAdRepository` 做类型分支调用 CRUD——因为 Phase 2 把 CRUD 放在具体实现而非接口。测试注入 `InMemoryAdRepository` 时 CRUD 方法不存在（走 else 分支返回空），所以**测试 PIN + 规则集 + 假期模板逻辑**（这些不依赖 AdRepository CRUD），广告素材/集合 CRUD 用集成测试（Task 5/6 的 widget 测试 + 真实 GetStorage 容器）。

- [ ] **Step 4: 完善测试（聚焦可测逻辑：PIN + 规则集 + 假期模板）**

重写 `test/parental/parental_controller_test.dart`，用 GetStorage 测试容器 + 真实 `ScheduleRepository` + `InMemoryAdRepository`：

```dart
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:kids_tv/data/ad/ad_repository.dart';
import 'package:kids_tv/data/ad/get_storage_ad_repository.dart';
import 'package:kids_tv/data/models/ad_creative.dart';
import 'package:kids_tv/data/models/ad_collection.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/holiday_templates.dart';
import 'package:kids_tv/data/models/schedule_rule_set.dart';
import 'package:kids_tv/data/schedule/schedule_repository.dart';
import 'package:kids_tv/features/parental/parental_controller.dart';
import 'package:kids_tv/shared/services/parental_service.dart';

void main() {
  const testBox = 'kids_tv_pc_test';
  late GetStorage box;
  late ParentalController controller;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async {
      final dir = await Directory.systemTemp.createTemp('gs_pc_test_');
      return dir.path;
    });
    await GetStorage.init(testBox);
    box = GetStorage(testBox);
    await box.erase();
    controller = ParentalController(
      parentalService: ParentalService(box),
      adRepository: GetStorageAdRepository(box),
      scheduleRepository: ScheduleRepository(box),
    );
  });

  group('PIN', () {
    test('错误 PIN 不解锁', () async {
      expect(await controller.unlock('9999'), false);
      expect(controller.unlocked.value, false);
    });

    test('默认 PIN 0000 解锁并 reload', () async {
      expect(await controller.unlock('0000'), true);
      expect(controller.unlocked.value, true);
    });
  });

  group('广告素材 CRUD（真实 GetStorage 容器）', () {
    test('addCreative 后 creatives 含该素材', () async {
      await controller.unlock('0000');
      const c = AdCreative(id: 'ad1', title: 'A1', assetPath: 'ad/a1.mp4');
      await controller.addCreative(c);
      expect(controller.creatives.any((e) => e.id == 'ad1'), true);
    });

    test('removeCreative 被集合引用时阻断', () async {
      await controller.unlock('0000');
      await controller.addCreative(const AdCreative(id: 'ad1', title: 'A1', assetPath: 'p'));
      await controller.saveCollection(const AdCollection(id: 'col1', name: 'C', creativeIds: ['ad1']));
      expect(await controller.removeCreative('ad1'), false); // 被引用阻断
      expect(controller.creatives.any((e) => e.id == 'ad1'), true);
    });

    test('removeCreative 无引用时删除成功', () async {
      await controller.unlock('0000');
      await controller.addCreative(const AdCreative(id: 'ad2', title: 'A2', assetPath: 'p'));
      expect(await controller.removeCreative('ad2'), true);
      expect(controller.creatives.any((e) => e.id == 'ad2'), false);
    });
  });

  group('规则集', () {
    test('saveRuleSet 后 getRuleSet 返回该规则', () async {
      const rule = ScheduleRuleSet(dateType: DateType.weekday, dailyLimitMinutes: 45);
      await controller.saveRuleSet(DateType.weekday, rule);
      expect(controller.getRuleSet(DateType.weekday).dailyLimitMinutes, 45);
    });
  });

  group('假期模板', () {
    test('enableTemplate 后 scheduleConfig 含该模板', () async {
      const t = HolidayTemplate(
        type: DateType.summerHoliday, name: '暑假',
        kind: RecurrenceKind.annualRange, start: '07-01', end: '08-31',
      );
      await controller.enableTemplate(t);
      expect(controller.scheduleConfig.value.holidayTemplates.templates.any((e) => e.type == DateType.summerHoliday), true);
    });

    test('disableTemplate 后不含该类型', () async {
      const t = HolidayTemplate(
        type: DateType.winterHoliday, name: '寒假',
        kind: RecurrenceKind.annualRange, start: '01-20', end: '02-28',
      );
      await controller.enableTemplate(t);
      await controller.disableTemplate(DateType.winterHoliday);
      expect(controller.scheduleConfig.value.holidayTemplates.templates.any((e) => e.type == DateType.winterHoliday), false);
    });
  });
}
```

- [ ] **Step 5: 运行测试验证通过**

```bash
flutter test test/parental/parental_controller_test.dart
```

Expected: 全部测试 PASS。

- [ ] **Step 6: 静态分析 + 提交**

```bash
flutter analyze lib/features/parental/ test/parental/
git add lib/features/parental/parental_controller.dart test/parental/parental_controller_test.dart
git commit -m "feat: 添加 ParentalController（PIN+CRUD 协调，含引用完整性检查）与测试"
```

---

### Task 4: PIN 输入页 + 家长区主页骨架

**Files:**
- Create: `lib/features/parental/widgets/pin_pad.dart`
- Create: `lib/features/parental/parental_view.dart`
- Modify: `lib/main.dart`（加 `/parental` 路由 + binding 注册）
- Modify: `lib/app/modules/home/views/home_view.dart`（首页加"家长区"入口）

**Interfaces:**
- Consumes: Task 3 `ParentalController`。
- Produces: `PinPad` widget（4 位数字输入）+ `ParentalView`（PIN 门 + 解锁后显示管理页入口卡片）。

- [ ] **Step 1: 写 PinPad widget**

`lib/features/parental/widgets/pin_pad.dart`：大按钮数字键盘（1-9 + 0 + 删除），输入满 4 位自动触发 `onComplete(pin)`。

```dart
import 'package:flutter/material.dart';

/// 4 位 PIN 输入键盘。大点击区，儿童友好风格（家长操作但保持一致视觉）。
class PinPad extends StatefulWidget {
  const PinPad({super.key, required this.onComplete});

  /// 输入满 4 位时回调。
  final ValueChanged<String> onComplete;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _input = '';

  void _tap(String d) {
    if (_input.length >= 4) return;
    setState(() => _input += d);
    if (_input.length == 4) {
      final pin = _input;
      setState(() => _input = '');
      widget.onComplete(pin);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // PIN 圆点指示
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (i) => Container(
            margin: const EdgeInsets.all(8),
            width: 20, height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < _input.length ? Theme.of(context).colorScheme.primary : Colors.grey.shade300,
            ),
          )),
        ),
        const SizedBox(height: 24),
        // 数字键盘 1-9
        for (final row in [['1','2','3'],['4','5','6'],['7','8','9']])
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [for (final d in row) _key(d)],
            ),
          ),
        // 0 + 删除
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 72), // 占位
              _key('0'),
              IconButton(
                iconSize: 40,
                icon: const Icon(Icons.backspace_outlined),
                onPressed: () => setState(() {
                  if (_input.isNotEmpty) _input = _input.substring(0, _input.length - 1);
                }),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _key(String d) => Padding(
        padding: const EdgeInsets.all(8),
        child: SizedBox(
          width: 72, height: 72,
          child: ElevatedButton(
            onPressed: () => _tap(d),
            style: ElevatedButton.styleFrom(shape: const CircleBorder(), textStyle: const TextStyle(fontSize: 28)),
            child: Text(d),
          ),
        ),
      );
}
```

- [ ] **Step 2: 写 ParentalView（PIN 门 + 管理入口）**

`lib/features/parental/parental_view.dart`：

```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'ad_creatives_view.dart';
import 'ad_collections_view.dart';
import 'holiday_templates_view.dart';
import 'schedule_rules_view.dart';
import 'widgets/pin_pad.dart';

/// 家长区视图：未解锁显示 PIN 键盘，解锁后显示 4 个管理入口卡片。
class ParentalView extends StatelessWidget {
  const ParentalView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ParentalController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('家长中心'),
        actions: [
          Obx(() => controller.unlocked.value
              ? TextButton(onPressed: () { controller.lock(); Get.back(); }, child: const Text('锁定', style: TextStyle(color: Colors.white)))
              : const SizedBox.shrink()),
        ],
      ),
      body: Obx(() => controller.unlocked.value ? _managementGrid(context) : _pinGate(controller)),
    );
  }

  Widget _pinGate(ParentalController controller) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, size: 64),
            const SizedBox(height: 16),
            const Text('请输入 PIN', style: TextStyle(fontSize: 22)),
            const SizedBox(height: 24),
            PinPad(onComplete: (pin) async {
              final ok = await controller.unlock(pin);
              if (!ok) Get.snackbar('错误', 'PIN 不正确');
            }),
          ],
        ),
      );

  Widget _managementGrid(BuildContext context) => GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        childAspectRatio: 1.4,
        children: [
          _entryCard(context, icon: Icons.movie, label: '广告素材', target: const AdCreativesView()),
          _entryCard(context, icon: Icons.folder, label: '广告集合', target: const AdCollectionsView()),
          _entryCard(context, icon: Icons.schedule, label: '排播规则', target: const ScheduleRulesView()),
          _entryCard(context, icon: Icons.event, label: '假期模板', target: const HolidayTemplatesView()),
        ],
      );

  Widget _entryCard(BuildContext context, {required IconData icon, required String label, required Widget target}) =>
      Card(
        child: InkWell(
          onTap: () => Get.to(() => target),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
}
```

> 注意：文件顶部需 `import 'parental_controller.dart';`（`Get.find<ParentalController>`）。

- [ ] **Step 3: 在 main.dart 加路由 + binding**

在 `main.dart` 的 `getPages` 加：

```dart
GetPage(
  name: '/parental',
  page: () => const ParentalView(),
  binding: BindingsBuilder(() {
    final box = GetStorage(AppConstants.storageBox);
    Get.put(ParentalService(box), permanent: true);
    Get.lazyPut<ParentalController>(() => ParentalController(
          parentalService: Get.find(),
          adRepository: GetStorageAdRepository(box),
          scheduleRepository: ScheduleRepository(box),
        ));
  }),
),
```

> 补 import：`parental_service.dart`、`parental_controller.dart`、`parental_view.dart`、`get_storage_ad_repository.dart`、`schedule_repository.dart`、`get_storage/get_storage.dart`、`app_constants.dart`（已有）。`AdCreativesView` 等在 Task 5-7 建，本 task 先建占位（空 Scaffold）让编译通过——或在 parental_view.dart 用条件 import / 先注释掉未建 view 的入口。**简化做法**：本 task 先建 PIN + 主页骨架 + 路由，4 个入口卡片在 Task 5-7 逐步点亮（先注释，建好一个解注释一个）。

- [ ] **Step 4: 首页加入口**

在 `lib/app/modules/home/views/home_view.dart` 的 AppBar actions 加"家长区"按钮：`IconButton(icon: Icon(Icons.settings), onPressed: () => Get.toNamed('/parental'))`。

- [ ] **Step 5: macOS 编译检查 + 提交**

```bash
flutter analyze
flutter test
git add lib/features/parental/widgets/pin_pad.dart lib/features/parental/parental_view.dart lib/main.dart lib/app/modules/home/views/home_view.dart
git commit -m "feat: 添加家长区 PIN 输入页 + 管理主页骨架（4 入口卡片）+ 路由接线"
```

---

### Task 6: 广告素材管理页（AdCreativesView）

**Files:**
- Create: `lib/features/parental/ad_creatives_view.dart`

**Interfaces:**
- Consumes: Task 3 `ParentalController`。
- Produces: 广告素材列表 + 新增/编辑/启用禁用/删除（删除走 Task 8 确认对话框）。

- [ ] **Step 1: 写 AdCreativesView**

`lib/features/parental/ad_creatives_view.dart`：列表显示全部素材（id/title/assetPath/enabled），FAB 新增（弹表单填 id/title/assetPath），点击编辑，启用/禁用开关，删除按钮（调 `removeCreative`，被引用阻断时提示）。

```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/ad_creative.dart';
import 'parental_controller.dart';
import 'widgets/delete_confirm_dialog.dart';

/// 广告素材管理页。
class AdCreativesView extends StatelessWidget {
  const AdCreativesView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ParentalController>();
    return Scaffold(
      appBar: AppBar(title: const Text('广告素材')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditor(context, controller),
        child: const Icon(Icons.add),
      ),
      body: Obx(() => controller.creatives.isEmpty
          ? const Center(child: Text('暂无素材，点 + 添加'))
          : ListView.builder(
              itemCount: controller.creatives.length,
              itemBuilder: (_, i) {
                final c = controller.creatives[i];
                return ListTile(
                  leading: const Icon(Icons.movie),
                  title: Text(c.title),
                  subtitle: Text('${c.id} · ${c.assetPath}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: c.enabled,
                        onChanged: (v) => controller.updateCreative(c.copyWith(enabled: v)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _confirmDelete(context, controller, c),
                      ),
                    ],
                  ),
                  onTap: () => _showEditor(context, controller, existing: c),
                );
              },
            )),
    );
  }

  Future<void> _showEditor(BuildContext context, ParentalController controller, {AdCreative? existing}) async {
    // 简易表单：id/title/assetPath 三个 TextField
    final id = existing?.id ?? '';
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final assetCtrl = TextEditingController(text: existing?.assetPath ?? '');
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<AdCreative>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(existing == null ? '新增素材' : '编辑素材'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(controller: titleCtrl, decoration: const InputDecoration(labelText: '标题'), validator: (v) => (v == null || v.isEmpty) ? '必填' : null),
              TextFormField(controller: assetCtrl, decoration: const InputDecoration(labelText: 'assetPath（如 assets/ads/x.mp4）'), validator: (v) => (v == null || v.isEmpty) ? '必填' : null),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('取消')),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Get.back(result: AdCreative(
                  id: existing?.id ?? 'ad_${DateTime.now().millisecondsSinceEpoch}',
                  title: titleCtrl.text,
                  assetPath: assetCtrl.text,
                ));
              }
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
    if (result == null) return;
    if (existing == null) {
      await controller.addCreative(result);
    } else {
      await controller.updateCreative(result);
    }
  }

  Future<void> _confirmDelete(BuildContext context, ParentalController controller, AdCreative c) async {
    final ok = await showDeleteConfirmDialog(
      context,
      title: '删除素材',
      content: '确定删除「${c.title}」？该素材若被广告集合引用将被阻断。',
    );
    if (ok != true) return;
    final deleted = await controller.removeCreative(c.id);
    if (!deleted) Get.snackbar('阻断', '该素材被广告集合引用，无法删除');
  }
}
```

- [ ] **Step 2: 静态分析 + 提交**

```bash
flutter analyze lib/features/parental/
git add lib/features/parental/ad_creatives_view.dart
git commit -m "feat: 添加广告素材管理页（列表+新增/编辑/启停/删除+引用阻断）"
```

---

### Task 7: 广告集合管理页（AdCollectionsView）

**Files:**
- Create: `lib/features/parental/ad_collections_view.dart`

**Interfaces:**
- Consumes: Task 3 `ParentalController`。
- Produces: 广告集合列表 + 新增/编辑（选素材多选）/删除。

- [ ] **Step 1: 写 AdCollectionsView**

`lib/features/parental/ad_collections_view.dart`：列表显示集合（name + creativeIds 数量），FAB 新增（弹表单填 id/name + 多选素材 checkbox），编辑，删除（引用阻断）。

```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/ad_collection.dart';
import 'parental_controller.dart';
import 'widgets/delete_confirm_dialog.dart';

/// 广告集合管理页。
class AdCollectionsView extends StatelessWidget {
  const AdCollectionsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ParentalController>();
    return Scaffold(
      appBar: AppBar(title: const Text('广告集合')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditor(context, controller),
        child: const Icon(Icons.add),
      ),
      body: Obx(() => controller.collections.isEmpty
          ? const Center(child: Text('暂无集合，点 + 添加'))
          : ListView.builder(
              itemCount: controller.collections.length,
              itemBuilder: (_, i) {
                final c = controller.collections[i];
                return ListTile(
                  leading: const Icon(Icons.folder),
                  title: Text(c.name),
                  subtitle: Text('${c.id} · ${c.creativeIds.length} 条素材'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _confirmDelete(context, controller, c),
                  ),
                  onTap: () => _showEditor(context, controller, existing: c),
                );
              },
            )),
    );
  }

  Future<void> _showEditor(BuildContext context, ParentalController controller, {AdCollection? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    // 多选素材
    final selected = <String>{...(existing?.creativeIds ?? const [])};
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<AdCollection>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(existing == null ? '新增集合' : '编辑集合'),
        content: SizedBox(
          width: double.maxFinite,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(controller: nameCtrl, decoration: const InputDecoration(labelText: '集合名称'), validator: (v) => (v == null || v.isEmpty) ? '必填' : null),
                const SizedBox(height: 12),
                const Text('选择素材：'),
                ...controller.creatives.map((c) => StatefulBuilder(
                      builder: (_, setStat) => CheckboxListTile(
                        value: selected.contains(c.id),
                        title: Text('${c.title} (${c.id})'),
                        onChanged: (v) => setStat(() {
                          if (v == true) { selected.add(c.id); } else { selected.remove(c.id); }
                        }),
                      ),
                    )),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('取消')),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Get.back(result: AdCollection(
                  id: existing?.id ?? 'col_${DateTime.now().millisecondsSinceEpoch}',
                  name: nameCtrl.text,
                  creativeIds: selected.toList(),
                ));
              }
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
    if (result == null) return;
    await controller.saveCollection(result);
  }

  Future<void> _confirmDelete(BuildContext context, ParentalController controller, AdCollection c) async {
    final ok = await showDeleteConfirmDialog(
      context,
      title: '删除集合',
      content: '确定删除「${c.name}」？该集合若被排播规则引用将被阻断。',
    );
    if (ok != true) return;
    final deleted = await controller.removeCollection(c.id);
    if (!deleted) Get.snackbar('阻断', '该集合被排播规则引用，无法删除');
  }
}
```

- [ ] **Step 2: 静态分析 + 提交**

```bash
flutter analyze lib/features/parental/
git add lib/features/parental/ad_collections_view.dart
git commit -m "feat: 添加广告集合管理页（列表+新增/编辑多选素材/删除+引用阻断）"
```

---

### Task 8: 排播规则集 + 假期模板管理页

**Files:**
- Create: `lib/features/parental/widgets/rule_set_editor.dart`
- Create: `lib/features/parental/schedule_rules_view.dart`
- Create: `lib/features/parental/holiday_templates_view.dart`

**Interfaces:**
- Consumes: Task 3 `ParentalController` + `ContentRepository`（选节目）。
- Produces：
  - `ScheduleRulesView`：列出 6 个 DateType，点击编辑对应规则集（用 `RuleSetEditor`）。
  - `RuleSetEditor`：编辑 dailyShowPlan（选节目+集数）、dailyLimitMinutes、4 个 AdBreakRule（enabled/collectionId/count/loop）。
  - `HolidayTemplatesView`：显示内置模板（从 `assets/content/holiday_templates.json` 加载），启用/禁用开关，微调日期。

- [ ] **Step 1: 写 RuleSetEditor（规则集表单）**

`lib/features/parental/widgets/rule_set_editor.dart`：全屏 Scaffold，接收 `DateType`，读 `controller.getRuleSet(type)`，编辑：
- dailyLimitMinutes（数字输入）
- dailyShowPlan（动态列表：选节目 + 集数 stepper）
- 4 个 AdBreakRule 卡片（enabled 开关 + 选集合 dropdown + count stepper + loop 开关；midroll 额外 intervalMinutes/progressPercent）

> 这是本期最复杂的 widget。**简化**：dailyShowPlan 编辑用"选节目 + 数字输入集数"，不做 episodeIds 细粒度选择（YAGNI）。4 个广告规则用统一卡片组件渲染，midroll 多两个字段。

```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/ad_break_type.dart';
import '../../../data/models/ad_collection.dart';
import '../../../data/models/date_type.dart';
import '../../../data/models/schedule_rule_set.dart';
import '../../../data/models/show_plan.dart';
import '../parental_controller.dart';

/// 规则集编辑器。编辑某 DateType 的 dailyShowPlan + dailyLimitMinutes + adRules。
class RuleSetEditor extends StatefulWidget {
  const RuleSetEditor({super.key, required this.dateType});
  final DateType dateType;

  @override
  State<RuleSetEditor> createState() => _RuleSetEditorState();
}

class _RuleSetEditorState extends State<RuleSetEditor> {
  late ScheduleRuleSet _rule;
  late ParentalController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<ParentalController>();
    _rule = _controller.getRuleSet(widget.dateType);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('编辑 ${widget.dateType.name} 规则')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 总时长
          TextFormField(
            initialValue: _rule.dailyLimitMinutes == 0 ? '' : _rule.dailyLimitMinutes.toString(),
            decoration: const InputDecoration(labelText: '每日总时长上限（分钟，0=不限）'),
            keyboardType: TextInputType.number,
            onChanged: (v) => _rule = _rule.copyWith(dailyLimitMinutes: int.tryParse(v) ?? 0),
          ),
          const SizedBox(height: 16),
          // 广告规则（4 个）
          const Text('广告规则', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          ...AdBreakType.values.map((t) => _adRuleCard(t)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await _controller.saveRuleSet(widget.dateType, _rule);
          Get.back();
        },
        child: const Icon(Icons.check),
      ),
    );
  }

  Widget _adRuleCard(AdBreakType type) {
    var r = _rule.adRules[type] ?? AdBreakRule(type: type);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              title: Text(_breakLabel(type)),
              value: r.enabled,
              onChanged: (v) => setState(() {
                r = r.copyWith(enabled: v);
                _rule = _updateAdRule(type, r);
              }),
            ),
            if (r.enabled) ...[
              // 选集合
              DropdownButton<String>(
                value: r.collectionId,
                hint: const Text('选择广告集合'),
                items: _controller.collections.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                onChanged: (v) => setState(() {
                  r = r.copyWith(collectionId: v);
                  _rule = _updateAdRule(type, r);
                }),
              ),
              // count
              Row(children: [
                const Text('每轮条数'),
                const SizedBox(width: 8),
                Expanded(child: TextFormField(
                  initialValue: r.count.toString(),
                  keyboardType: TextInputType.number,
                  onChanged: (v) { r = r.copyWith(count: int.tryParse(v) ?? 1); _rule = _updateAdRule(type, r); },
                )),
              ]),
              if (type == AdBreakType.midroll) ...[
                Row(children: [
                  const Text('片中: 每 N 分钟'),
                  const SizedBox(width: 8),
                  Expanded(child: TextFormField(
                    initialValue: r.intervalMinutes.toString(),
                    keyboardType: TextInputType.number,
                    onChanged: (v) { r = r.copyWith(intervalMinutes: int.tryParse(v) ?? 0); _rule = _updateAdRule(type, r); },
                  )),
                ]),
                Row(children: [
                  const Text('或 到 X% 触发'),
                  const SizedBox(width: 8),
                  Expanded(child: TextFormField(
                    initialValue: r.progressPercent.toString(),
                    keyboardType: TextInputType.number,
                    onChanged: (v) { r = r.copyWith(progressPercent: int.tryParse(v) ?? 0); _rule = _updateAdRule(type, r); },
                  ]),
                ]),
              ],
              SwitchListTile(
                title: const Text('循环'),
                value: r.loopEnabled,
                onChanged: (v) => setState(() { r = r.copyWith(loopEnabled: v); _rule = _updateAdRule(type, r); }),
              ),
            ],
          ],
        ),
      ),
    );
  }

  ScheduleRuleSet _updateAdRule(AdBreakType type, AdBreakRule r) {
    final newRules = Map<AdBreakType, AdBreakRule>.from(_rule.adRules);
    newRules[type] = r;
    return _rule.copyWith(adRules: newRules);
  }

  String _breakLabel(AdBreakType t) => const {
    AdBreakType.preroll: '片头广告',
    AdBreakType.midroll: '片中广告',
    AdBreakType.interroll: '集间广告',
    AdBreakType.postroll: '片尾循环',
  }[t]!;
}
```

> 说明：本期简化——dailyShowPlan 编辑暂不做（rule_set_editor 顶部留占位，规则集默认空 dailyShowPlan）。完整节目计划编辑作为 polish 迭代（避免本期失控）。dailyLimitMinutes + 4 广告规则可完整编辑。

- [ ] **Step 2: 写 ScheduleRulesView**

`lib/features/parental/schedule_rules_view.dart`：

```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/date_type.dart';
import 'widgets/rule_set_editor.dart';

/// 排播规则管理页：列出 6 个 DateType，点击编辑。
class ScheduleRulesView extends StatelessWidget {
  const ScheduleRulesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('排播规则')),
      body: ListView(
        children: DateType.values.map((t) {
          final labels = {
            DateType.weekday: '工作日',
            DateType.weekend: '周末',
            DateType.summerHoliday: '暑假',
            DateType.winterHoliday: '寒假',
            DateType.publicHoliday: '法定假日',
            DateType.customRange: '自定义范围',
          };
          return ListTile(
            leading: const Icon(Icons.schedule),
            title: Text(labels[t] ?? t.name),
            onTap: () => Get.to(() => RuleSetEditor(dateType: t)),
          );
        }).toList(),
      ),
    );
  }
}
```

- [ ] **Step 3: 写 HolidayTemplatesView**

`lib/features/parental/holiday_templates_view.dart`：从 `assets/content/holiday_templates.json` 加载内置模板（用 `rootBundle` 直接读，或加个 helper），显示每个模板 + "启用/禁用"开关（调 controller enable/disable）。

```dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:get/get.dart';

import '../../data/models/date_type.dart';
import '../../data/models/holiday_templates.dart';
import 'parental_controller.dart';

/// 假期模板管理页：显示内置模板，启用/禁用。
class HolidayTemplatesView extends StatefulWidget {
  const HolidayTemplatesView({super.key});

  @override
  State<HolidayTemplatesView> createState() => _HolidayTemplatesViewState();
}

class _HolidayTemplatesViewState extends State<HolidayTemplatesView> {
  List<HolidayTemplate> _builtin = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadBuiltin();
  }

  Future<void> _loadBuiltin() async {
    final raw = await rootBundle.loadString('assets/content/holiday_templates.json');
    final t = HolidayTemplates.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    setState(() { _builtin = t.templates; _loaded = true; });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ParentalController>();
    return Scaffold(
      appBar: AppBar(title: const Text('假期模板')),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : Obx(() {
              final enabled = controller.scheduleConfig.value.holidayTemplates.templates;
              return ListView(
                children: _builtin.map((t) {
                  final isEnabled = enabled.any((e) => e.type == t.type);
                  return SwitchListTile(
                    title: Text(t.name),
                    subtitle: Text(_desc(t)),
                    value: isEnabled,
                    onChanged: (v) async {
                      if (v) { await controller.enableTemplate(t); }
                      else { await controller.disableTemplate(t.type); }
                    },
                  );
                }).toList(),
              );
            }),
    );
  }

  String _desc(HolidayTemplate t) {
    if (t.kind == RecurrenceKind.annualRange) return '每年 ${t.start} ~ ${t.end}';
    if (t.kind == RecurrenceKind.fixedDates) return '${t.dates.length} 天：${t.dates.first} 等';
    return t.type.name;
  }
}
```

- [ ] **Step 4: 静态分析 + 提交**

```bash
flutter analyze lib/features/parental/
git add lib/features/parental/widgets/rule_set_editor.dart lib/features/parental/schedule_rules_view.dart lib/features/parental/holiday_templates_view.dart
git commit -m "feat: 添加排播规则集编辑器 + 假期模板管理页（启用/禁用内置模板）"
```

---

### Task 5: 删除确认对话框 + 引用检查 widget 测试

> **顺序调整**：此 task 原为 Task 8，移到 Task 5（在广告素材/集合管理页之前），因为 Task 6/7 的删除操作依赖 `showDeleteConfirmDialog`。

**Files:**
- Create: `lib/features/parental/widgets/delete_confirm_dialog.dart`
- Test: `test/parental/widgets/delete_confirm_dialog_test.dart`

**Interfaces:**
- Consumes: 无（纯 widget）。
- Produces: `showDeleteConfirmDialog(context, {title, content}) → Future<bool>` helper + 对话框 widget。

- [ ] **Step 1: 写 delete_confirm_dialog**

`lib/features/parental/widgets/delete_confirm_dialog.dart`：

```dart
import 'package:flutter/material.dart';

/// 删除确认对话框。返回 true 表示用户确认删除。
///
/// 遵循 AGENTS.md"删除需授权"：删除操作必须弹此对话框说明影响范围。
Future<bool?> showDeleteConfirmDialog(
  BuildContext context, {
  required String title,
  required String content,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Row(children: [
        const Icon(Icons.warning_amber, color: Colors.orange),
        const SizedBox(width: 8),
        Text(title),
      ]),
      content: Text(content),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('取消')),
        FilledButton.tonal(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(foregroundColor: Colors.red),
          child: const Text('删除'),
        ),
      ],
    ),
  );
}
```

- [ ] **Step 2: 写 widget 测试**

`test/parental/widgets/delete_confirm_dialog_test.dart`：

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/features/parental/widgets/delete_confirm_dialog.dart';

void main() {
  testWidgets('点删除返回 true', (tester) async {
    BuildContext? ctx;
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (c) { ctx = c; return const Scaffold(body: SizedBox()); }),
    ));
    final future = showDeleteConfirmDialog(ctx!, title: '测试', content: '影响范围');
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();
    expect(await future, true);
  });

  testWidgets('点取消返回 false', (tester) async {
    BuildContext? ctx;
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (c) { ctx = c; return const Scaffold(body: SizedBox()); }),
    ));
    final future = showDeleteConfirmDialog(ctx!, title: '测试', content: '影响范围');
    await tester.pumpAndSettle();
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(await future, false);
  });
}
```

- [ ] **Step 3: 运行测试 + 提交**

```bash
flutter test test/parental/widgets/delete_confirm_dialog_test.dart
flutter analyze lib/features/parental/widgets/delete_confirm_dialog.dart
git add lib/features/parental/widgets/delete_confirm_dialog.dart test/parental/widgets/delete_confirm_dialog_test.dart
git commit -m "feat: 添加删除确认对话框（引用影响说明）与 widget 测试"
```

---

### Task 9: Phase 3 backlog 修复 + macOS 实跑验收

**Files:**
- Modify: `lib/features/player/playback_controller.dart`（todayWatchedSeconds 累计 + dailyLimitMinutes 生效）
- Modify: `lib/features/player/playback_controller.dart`（设置 allCompleted 阶段）

**Interfaces:**
- Consumes: Phase 3 PlaybackController。
- Produces: 修复 todayWatchedSeconds（跨集累计）+ dailyLimitMinutes 达上限进 postroll + allCompleted 阶段。

- [ ] **Step 1: 修复 todayWatchedSeconds 累计**

在 `PlaybackController` 加累计逻辑：当前集已播秒数 + 之前集累计秒数。新增字段 `int _accumulatedSeconds = 0`，`_onPosition` 里：

```dart
if (current.value?.kind == SegmentKind.episode) {
  todayWatchedSeconds.value = _accumulatedSeconds + pos.inSeconds;
  // 存进度...
}
```

正片播完（`_handleSegmentEnd` episode 分支）时：`_accumulatedSeconds += player.position.inSeconds;`（把当前集时长加到累计）。

- [ ] **Step 2: dailyLimitMinutes 达上限进 postroll**

在 `_onPosition` 里（episode 分支），检查：

```dart
final limit = _rule?.dailyLimitMinutes ?? 0;
if (limit > 0 && todayWatchedSeconds.value >= limit * 60) {
  await _enterPostroll();
}
```

- [ ] **Step 3: 设置 allCompleted 阶段**

在 `_enqueueInterroll` 里，当 `currentEpisodeIndex >= _episodes.length - 1`（最后一集播完）时，进 postroll 前先设 `phase.value = PlaybackPhase.allCompleted`（一帧过渡），再 `_enterPostroll`。

- [ ] **Step 3: 加回归测试**

在 `test/player/playback_controller_test.dart` 加：
- "播完两集后 todayWatchedSeconds 大于单集时长"（用 FakePlayer 模拟两集各播完）
- "dailyLimitMinutes 达上限进 postroll"（设 dailyLimitMinutes=1，播到 60 秒触发）

- [ ] **Step 4: 全量回归 + macOS 实跑**

```bash
flutter test
flutter analyze
flutter build macos --debug
flutter run -d macos  # 验收：家长区 PIN 进入 + 4 管理页 CRUD + 播放 dailyLimit 生效
```

- [ ] **Step 5: 提交**

```bash
git add lib/features/player/playback_controller.dart test/player/playback_controller_test.dart
git commit -m "fix: PlaybackController todayWatchedSeconds 累计 + dailyLimitMinutes 生效 + allCompleted 阶段"
```

---

## Phase 4 完成验收标准

- [ ] `flutter analyze` 全项目无 issue
- [ ] `flutter test` 全部通过
- [ ] PIN：默认 0000，错误 PIN 不解锁，正确 PIN 进入
- [ ] 广告素材 CRUD：新增/编辑/启停/删除（被集合引用时阻断）
- [ ] 广告集合 CRUD：新增/编辑（多选素材）/删除（被规则引用时阻断）
- [ ] 排播规则集：6 个 DateType 各可编辑 dailyLimitMinutes + 4 广告规则（enabled/collection/count/loop，midroll 额外阈值）
- [ ] 假期模板：显示内置模板，启用/禁用
- [ ] 删除确认对话框：所有删除操作弹确认 + 影响说明
- [ ] macOS 实跑：完整家长区 CRUD 流程跑通
- [ ] Phase 3 backlog 修复：todayWatchedSeconds 累计 + dailyLimitMinutes 生效
- [ ] 不删除旧代码

## 项目完成状态

Phase 4 完成后，spec §1-§9 的核心交付物全部落地：
- §1-3 排播判定（Phase 1）✅
- §4 广告编排（Phase 2）✅
- §5 播放器（Phase 3）✅
- §6 家长区 CRUD（Phase 4）✅
- §7-10 非功能/风险/路线图（贯穿）

后续 polish（不在四期范围内）：真实内容填充、UI 精美化（动画/自定义视觉）、PIN hash 升级、广告素材文件选择器、多孩子档案。
