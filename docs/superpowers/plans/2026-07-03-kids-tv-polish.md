# Kids TV — Polish 实施计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 补齐家长区两处功能缺口（节目计划编辑 UI、假期日期微调 UI）、升级 PIN 安全（hash）、做 UI 视觉精美化（过渡动画/空状态/配色统一）。四项 polish 收尾，让产品体验完整。

**Architecture:** 沿用现有 Feature-first。PIN hash 在 `ParentalService` 内部升级（对外接口不变，向后兼容已有明文 PIN 自动迁移）。节目计划编辑器嵌入现有 `RuleSetEditor`。假期日期微调接 `HolidayTemplatesView`（controller 的 `updateTemplateDates` 已存在）。视觉 polish 用 `flutter_animate` 包做过渡动画 + 统一空状态 widget。

**Tech Stack:** Flutter 3.44.4 (Dart 3.12.2), get 4.7.3, freezed 3.2.5, 新增 `crypto 3.0.6`（PIN hash）、`flutter_animate 4.5.0`（过渡动画）。

## Global Constraints

- **目标平台**：macOS（实跑验收）。
- **状态管理 / DI**：统一 `get`。
- **本地存储**：`get_storage`，容器 `kids_tv`。
- **freezed 3.x 语法**（强制）。
- **TDD 强制**（AGENTS.md）：逻辑改动（PIN hash）必须先写测试。
- **删除需授权**；不删旧代码。
- **lint**：`avoid_print`、`const` 优先、中文 `///` 文档注释。
- **stage 时只 `git add` 本 task 文件**，不 `git add -A`。
- **向后兼容**：PIN hash 升级时，已存储的明文 PIN 必须自动迁移（首次 verify 时检测明文 → hash 化存储），不破坏现有用户数据。

## Scope（四项 polish）

1. **节目计划编辑 UI**（Task 3）：`RuleSetEditor` 加 dailyShowPlan 编辑（选节目 dropdown + 集数 stepper，支持多条计划）。
2. **假期日期微调 UI**（Task 4）：`HolidayTemplatesView` 加日期编辑（annualRange 改 MM-DD 范围、fixedDates 增删日期）。
3. **PIN hash 升级**（Task 2）：`ParentalService` 用 SHA-256+salt，明文自动迁移。
4. **UI 视觉精美化**（Task 5-7）：统一空状态 widget、关键交互过渡动画（flutter_animate）、配色细节。

## File Structure

```
kids-tv/
├── pubspec.yaml                                  # Task 1（加 crypto + flutter_animate）
├── test/
│   ├── parental/parental_service_test.dart       # Task 2（改：hash 测试）
│   └── widgets/empty_state_test.dart             # Task 5
└── lib/
    ├── shared/
    │   ├── services/parental_service.dart        # Task 2（hash 升级）
    │   └── widgets/empty_state.dart              # Task 5（统一空状态）
    ├── features/
    │   ├── parental/
    │   │   ├── widgets/
    │   │   │   ├── rule_set_editor.dart          # Task 3（加 dailyShowPlan 编辑）
    │   │   │   └── show_plan_card.dart           # Task 3（单条节目计划卡片）
    │   │   └── holiday_templates_view.dart       # Task 4（加日期微调）
    │   ├── player/playback_view.dart             # Task 6（动画 polish）
    │   └── schedule/...（首页 polish Task 6）
    └── app/core/app_colors.dart                  # Task 7（如需补色）
```

---

### Task 1: 加依赖（crypto + flutter_animate）

**Files:** Modify `pubspec.yaml`

- [ ] **Step 1: 在 dependencies 加两个包**

在 `pubspec.yaml` 的 `dependencies:` 区块（`uuid` 之后、`# UI` 注释附近）加：

```yaml
  # 安全
  crypto: 3.0.6

  # 动画
  flutter_animate: 4.5.0
```

- [ ] **Step 2: 拉依赖 + 验证**

```bash
cd /Users/eskyfun/develop/private_project/kids-tv
flutter pub get
flutter analyze   # 期望无 issue（包未被引用不报错）
```

- [ ] **Step 3: 提交**

```bash
git add pubspec.yaml pubspec.lock
git commit -m "chore: 添加 crypto（PIN hash）与 flutter_animate（动画）依赖"
```

---

### Task 2: PIN hash 升级（SHA-256 + salt + 明文自动迁移）

**Files:**
- Modify: `lib/shared/services/parental_service.dart`
- Modify: `test/parental/parental_service_test.dart`

**Interfaces:**
- 对外接口**不变**：`verify(pin)` / `getPin()`(改为内部) / `setPin(pin)` 签名保持。
- 内部存储改为 `sha256(salt + pin)` 的 hex，salt 也存 GetStorage。
- **明文自动迁移**：`verify`/`getPin` 检测到存储值是 4 位明文（旧数据）时，自动 hash 化重新存储。
- 新增 `changePin(oldPin, newPin)`（家长区改 PIN 用，验证旧 PIN 后设新）。

- [ ] **Step 1: 先改测试（TDD）——加 hash 与迁移用例**

在 `test/parental/parental_service_test.dart` 的 group 内追加（保留现有 5 个测试）：

```dart
test('setPin 后存储的不是明文（hash 化）', () async {
  final svc = ParentalService(box);
  await svc.setPin('1234');
  // 直接读存储键，确认不是明文 1234
  final stored = box.read<String>('parental_pin');
  expect(stored, isNot('1234'));
  expect(stored?.length, greaterThan(20)); // hex 较长
});

test('verify 对同一 PIN 多次结果一致', () async {
  final svc = ParentalService(box);
  await svc.setPin('abcd');
  expect(svc.verify('abcd'), true);
  expect(svc.verify('abcd'), true); // 重复 verify 稳定
});

test('明文旧数据自动迁移为 hash', () async {
  // 模拟旧版本存的明文
  await box.write('parental_pin', '9999');
  final svc = ParentalService(box);
  expect(svc.verify('9999'), true);
  // 迁移后存储不再是明文
  expect(box.read<String>('parental_pin'), isNot('9999'));
});

test('changePin 验证旧 PIN 后设新', () async {
  final svc = ParentalService(box);
  await svc.setPin('1111');
  expect(await svc.changePin('0000', '2222'), false); // 旧 PIN 错
  expect(await svc.changePin('1111', '2222'), true);
  expect(svc.verify('2222'), true);
  expect(svc.verify('1111'), false);
});
```

> 注意：现有测试里 `getPin()` 返回明文 PIN 的断言（如 `expect(svc.getPin(), '0000')`）会失败——因为 hash 后 getPin 不再返回明文。**调整**：把 `getPin` 改为内部方法（`@visibleForTesting` 或私有），测试改为只验 `verify`。或保留 `getPin` 但返回"是否存在已设 PIN"的语义。**决策**：`getPin` 从公开 API 移除（hash 后对外暴露明文不合理），改测试用 `verify` 替代。

- [ ] **Step 2: 运行测试验证失败**

```bash
flutter test test/parental/parental_service_test.dart
```

Expected: FAIL（新测试 + 改后的旧测试）。

- [ ] **Step 3: 改 ParentalService 为 hash 实现**

`lib/shared/services/parental_service.dart`：

```dart
import 'package:crypto/crypto.dart';
import 'dart:convert';

import 'package:get_storage/get_storage.dart';

/// 家长区 PIN 校验服务（SHA-256 + salt）。
///
/// 对外只暴露 verify/setPin/changePin。存储为 sha256(salt+pin) 的 hex。
/// 兼容旧版明文 PIN：首次 verify 时检测明文（4 位数字）自动 hash 迁移。
class ParentalService {
  ParentalService(this.box);

  final GetStorage box;

  static const String _pinKey = 'parental_pin';
  static const String _saltKey = 'parental_salt';
  static const String _defaultPin = '0000';

  /// 校验 [pin]。
  ///
  /// 若存储的是旧版明文（4 位数字），先迁移为 hash 再校验。
  bool verify(String pin) {
    final stored = _readStored();
    if (stored == null) return pin == _defaultPin; // 无记录用默认
    if (_isPlaintext(stored)) {
      // 旧明文：比对，命中则迁移
      if (stored == pin) {
        _migrateToHash(pin);
        return true;
      }
      return false;
    }
    return stored == _hash(pin);
  }

  /// 设置新 PIN（hash 存储）。
  Future<void> setPin(String pin) async {
    await box.write(_pinKey, _hash(pin));
  }

  /// 改 PIN：验证旧 PIN 正确后设新。返回是否成功。
  Future<bool> changePin(String oldPin, String newPin) async {
    if (!verify(oldPin)) return false;
    await setPin(newPin);
    return true;
  }

  // —— 内部 ——
  String? _readStored() => box.read<String>(_pinKey);

  /// 检测是否旧版明文（恰好 4 位数字）。
  bool _isPlaintext(String s) => s.length == 4 && int.tryParse(s) != null;

  /// 明文迁移为 hash。
  Future<void> _migrateToHash(String plaintext) async {
    await box.write(_pinKey, _hash(plaintext));
  }

  /// sha256(salt + pin) hex。salt 懒初始化并持久化。
  String _hash(String pin) {
    var salt = box.read<String>(_saltKey);
    if (salt == null) {
      salt = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
      box.write(_saltKey, salt);
    }
    final bytes = utf8.encode('$salt$pin');
    return sha256.convert(bytes).toString();
  }
}
```

- [ ] **Step 4: 修正旧测试（移除 getPin 断言，改用 verify）**

删除/修改原测试中对 `getPin()` 的调用：
- `getPin() 返回当前 PIN` 测试 → 删除（getPin 不再公开）。
- `无存储时默认 PIN 为 0000` 测试：原可能用 `getPin()`，改为 `expect(svc.verify('0000'), true)`（已是此形式则保留）。
- `重启模拟` 测试：原 `expect(ParentalService(box).getPin(), '5678')` → 改为 `expect(ParentalService(box).verify('5678'), true)`。

- [ ] **Step 5: 运行测试验证通过**

```bash
flutter test test/parental/parental_service_test.dart
```

Expected: 全部 PASS（5 改 + 4 新 = 约 8 个）。

- [ ] **Step 6: 静态分析 + 检查 controller/view 是否调用 getPin**

```bash
grep -rn "getPin" lib/   # 若 ParentalController/View 调用了 getPin，需移除
flutter analyze
```

- [ ] **Step 7: 提交**

```bash
git add lib/shared/services/parental_service.dart test/parental/parental_service_test.dart
git commit -m "feat: PIN 升级为 SHA-256+salt hash，明文旧数据自动迁移，加 changePin"
```

---

### Task 3: 节目计划编辑 UI（RuleSetEditor 加 dailyShowPlan）

**Files:**
- Modify: `lib/features/parental/widgets/rule_set_editor.dart`
- Create: `lib/features/parental/widgets/show_plan_card.dart`

**Interfaces:**
- Consumes: `ParentalController`（读 scheduleConfig + ContentRepository 取节目列表）、Phase 1 `ShowPlan`/`ScheduleMode`。
- Produces：RuleSetEditor 顶部新增"dailyShowPlan 编辑区"：列表显示已加的节目计划（每条一个 `ShowPlanCard`）+ "添加节目"按钮（弹 dropdown 选节目 + 集数 stepper）。

- [ ] **Step 1: 写 ShowPlanCard widget**

`lib/features/parental/widgets/show_plan_card.dart`：单条节目计划卡片，显示节目名 + 集数 stepper（-/+）+ 删除按钮。

```dart
import 'package:flutter/material.dart';

import '../../../data/models/show_plan.dart';

/// 单条节目计划卡片：节目名 + 集数 stepper + 删除。
class ShowPlanCard extends StatelessWidget {
  const ShowPlanCard({
    super.key,
    required this.plan,
    required this.showTitle,
    required this.onChanged,
    required this.onRemove,
  });

  final ShowPlan plan;
  final String showTitle; // 节目标题（ShowPlan 只有 showId，标题由外部传入）
  final ValueChanged<ShowPlan> onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(showTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Text('集数'),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: plan.episodeCount > 1
                          ? () => onChanged(plan.copyWith(episodeCount: plan.episodeCount - 1))
                          : null,
                    ),
                    Text('${plan.episodeCount}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () => onChanged(plan.copyWith(episodeCount: plan.episodeCount + 1)),
                    ),
                  ]),
                ],
              ),
            ),
            IconButton(icon: const Icon(Icons.delete_outline), onPressed: onRemove),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: 在 RuleSetEditor 加 dailyShowPlan 编辑区**

修改 `lib/features/parental/widgets/rule_set_editor.dart`，在 `dailyLimitMinutes` 输入框之后、广告规则之前，插入：

```dart
const SizedBox(height: 16),
// 节目计划编辑区
const Text('今日节目', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
..._rule.dailyShowPlan.asMap().entries.map((e) {
  final i = e.key; final p = e.value;
  return ShowPlanCard(
    plan: p,
    showTitle: _showTitle(p.showId),
    onChanged: (np) => setState(() {
      final list = [..._rule.dailyShowPlan];
      list[i] = np;
      _rule = _rule.copyWith(dailyShowPlan: list);
    }),
    onRemove: () => setState(() {
      final list = [..._rule.dailyShowPlan]..removeAt(i);
      _rule = _rule.copyWith(dailyShowPlan: list);
    }),
  );
}),
TextButton.icon(
  icon: const Icon(Icons.add),
  label: const Text('添加节目'),
  onPressed: _addShowPlan,
),
```

在 `_RuleSetEditorState` 加方法：

```dart
Future<void> _addShowPlan() async {
  // 从 ContentRepository 取节目列表
  final shows = await _contentRepo.loadShows();
  if (!mounted) return;
  final selected = await showDialog<String>(
    context: context,
    builder: (_) => SimpleDialog(
      title: const Text('选择节目'),
      children: shows.map((s) => SimpleDialogOption(
        onPressed: () => Get.back(result: s.id),
        child: Text(s.title),
      )).toList(),
    ),
  );
  if (selected == null) return;
  setState(() {
    _rule = _rule.copyWith(dailyShowPlan: [..._rule.dailyShowPlan, ShowPlan(showId: selected, episodeCount: 1)]);
  });
}

String _showTitle(String showId) {
  // 同步取标题需要 ContentRepository 缓存；简化：从 _loadedShows 取
  final s = _loadedShows.where((e) => e.id == showId).firstOrNull;
  return s?.title ?? showId;
}
```

并在 `initState` 异步加载节目列表到 `_loadedShows`：

```dart
late List<Show> _loadedShows = const [];

@override
void initState() {
  super.initState();
  _controller = Get.find<ParentalController>();
  _rule = _controller.getRuleSet(widget.dateType);
  _loadShows();
}

Future<void> _loadShows() async {
  final shows = await _contentRepo.loadShows();
  if (mounted) setState(() => _loadedShows = shows);
}
```

> 需要 `Get.find<ContentRepository>()`。补 import：`import '../../../data/content/content_repository.dart';` + `import '../../../data/models/show.dart';` + `import 'show_plan_card.dart';`。`_contentRepo` 在 `initState` 用 `Get.find<ContentRepository>()` 取（需在 `/parental` binding 注册 ContentRepository——见 Step 3）。

- [ ] **Step 3: 在 /parental binding 注册 ContentRepository**

修改 `lib/main.dart` 的 `/parental` 路由 binding，加 `Get.put(ContentRepository())`（若未注册）。

- [ ] **Step 4: 删除 RuleSetEditor 顶部"简化"注释**

移除文件顶部关于"dailyShowPlan 编辑暂不做"的注释（已实现）。

- [ ] **Step 5: 静态分析 + macOS 编译检查**

```bash
flutter analyze lib/features/parental/
flutter build macos --debug   # 编译 OK
```

- [ ] **Step 6: 提交**

```bash
git add lib/features/parental/widgets/show_plan_card.dart lib/features/parental/widgets/rule_set_editor.dart lib/main.dart
git commit -m "feat: RuleSetEditor 加节目计划编辑（选节目+集数，多条计划）"
```

---

### Task 4: 假期日期微调 UI（HolidayTemplatesView 接 updateTemplateDates）

**Files:**
- Modify: `lib/features/parental/holiday_templates_view.dart`

**Interfaces:**
- Consumes: `ParentalController.updateTemplateDates`（已存在）、`HolidayTemplate`（annualRange 改 start/end、fixedDates 增删日期）。
- Produces：已启用模板的每行加"编辑日期"按钮，弹对话框编辑。

- [ ] **Step 1: 在 HolidayTemplatesView 加编辑入口**

修改 `lib/features/parental/holiday_templates_view.dart`，把 `SwitchListTile` 改为带 trailing 编辑按钮的 `Tile`（仅在已启用时显示编辑按钮）：

```dart
ListTile(
  title: Text(t.name),
  subtitle: Text(_desc(t)),
  trailing: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (isEnabled)
        IconButton(
          icon: const Icon(Icons.edit_calendar),
          onPressed: () => _editDates(t),
        ),
      Switch(
        value: isEnabled,
        onChanged: (v) async {
          if (v) { await controller.enableTemplate(t); }
          else { await controller.disableTemplate(t.type); }
        },
      ),
    ],
  ),
),
```

加 `_editDates` 方法：

```dart
Future<void> _editDates(HolidayTemplate t) async {
  if (t.kind == RecurrenceKind.annualRange) {
    await _editAnnualRange(t);
  } else if (t.kind == RecurrenceKind.fixedDates) {
    await _editFixedDates(t);
  }
}

Future<void> _editAnnualRange(HolidayTemplate t) async {
  final startCtrl = TextEditingController(text: t.start ?? '');
  final endCtrl = TextEditingController(text: t.end ?? '');
  final updated = await showDialog<HolidayTemplate>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text('编辑 ${t.name} 日期'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(controller: startCtrl, decoration: const InputDecoration(labelText: '开始（MM-DD，如 07-01）')),
          TextFormField(controller: endCtrl, decoration: const InputDecoration(labelText: '结束（MM-DD，如 08-31）')),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('取消')),
        ElevatedButton(
          onPressed: () => Get.back(result: t.copyWith(start: startCtrl.text, end: endCtrl.text)),
          child: const Text('保存'),
        ),
      ],
    ),
  );
  if (updated == null) return;
  // 先禁用再启用新模板（因为 updateTemplateDates 按 type 查找）
  final controller = Get.find<ParentalController>();
  await controller.disableTemplate(t.type);
  await controller.enableTemplate(updated);
}

Future<void> _editFixedDates(HolidayTemplate t) async {
  // 简化：用一个多行 TextField 编辑日期（每行一个 yyyy-MM-dd）
  final datesCtrl = TextEditingController(text: t.dates.join('\n'));
  final updated = await showDialog<List<String>>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text('编辑 ${t.name} 日期'),
      content: SizedBox(
        width: double.maxFinite,
        child: TextFormField(
          controller: datesCtrl,
          maxLines: 8,
          decoration: const InputDecoration(labelText: '每行一个日期（yyyy-MM-dd）', alignLabelWithHint: true),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('取消')),
        ElevatedButton(
          onPressed: () => Get.back(result: datesCtrl.text.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).toList()),
          child: const Text('保存'),
        ),
      ],
    ),
  );
  if (updated == null) return;
  await Get.find<ParentalController>().updateTemplateDates(t.type, updated);
}
```

> 注：annualRange 编辑用 disable+enable 新模板的方式（因为 controller 没有直接 update annualRange 的方法，只有 updateTemplateDates 针对 fixedDates）。或者给 controller 加个通用 `updateTemplate(HolidayTemplate)`。**简化决策**：加一个 controller 方法 `Future<void> updateTemplate(HolidayTemplate updated)`，按 type 替换。这样 annualRange 和 fixedDates 都用它。

- [ ] **Step 2: 给 ParentalController 加 updateTemplate**

在 `parental_controller.dart` 加：

```dart
/// 按 type 替换假期模板（用于微调日期）。
Future<void> updateTemplate(HolidayTemplate updated) async {
  final cfg = scheduleConfig.value;
  final templates = cfg.holidayTemplates.templates.map((t) => t.type == updated.type ? updated : t).toList();
  scheduleConfig.value = cfg.copyWith(
    holidayTemplates: cfg.holidayTemplates.copyWith(templates: templates),
  );
  await scheduleRepository.saveConfig(scheduleConfig.value);
}
```

`_editDates` 的两个分支都改用 `controller.updateTemplate(updated)`。

- [ ] **Step 3: 静态分析 + 提交**

```bash
flutter analyze lib/features/parental/
git add lib/features/parental/holiday_templates_view.dart lib/features/parental/parental_controller.dart
git commit -m "feat: 假期模板加日期微调 UI（annualRange 改范围，fixedDates 改日期列表）"
```

---

### Task 5: 统一空状态 widget

**Files:**
- Create: `lib/shared/widgets/empty_state.dart`
- Test: `test/widgets/empty_state_test.dart`

**Interfaces:**
- Produces: `EmptyState` widget——图标 + 标题 + 副标题 + 可选动作按钮，用于列表为空时统一展示（替代散落的 `Center(child: Text('暂无...'))`）。

- [ ] **Step 1: 写 EmptyState widget**

`lib/shared/widgets/empty_state.dart`：

```dart
import 'package:flutter/material.dart';

/// 统一空状态展示：图标 + 标题 + 副标题 + 可选动作。
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 72, color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.4)),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(subtitle!, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              FilledButton.tonalIcon(onPressed: onAction, icon: const Icon(Icons.add), label: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: 写 widget 测试**

`test/widgets/empty_state_test.dart`：

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/shared/widgets/empty_state.dart';

void main() {
  testWidgets('显示图标标题副标题', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: EmptyState(icon: Icons.movie, title: '暂无素材', subtitle: '点 + 添加'),
      ),
    ));
    expect(find.text('暂无素材'), findsOneWidget);
    expect(find.text('点 + 添加'), findsOneWidget);
    expect(find.byIcon(Icons.movie), findsOneWidget);
  });

  testWidgets('有 actionLabel 时显示动作按钮，点击触发回调', (tester) async {
    var tapped = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: EmptyState(
          icon: Icons.add, title: '空',
          actionLabel: '新增', onAction: () => tapped = true,
        ),
      ),
    ));
    await tester.tap(find.text('新增'));
    expect(tapped, true);
  });
}
```

- [ ] **Step 3: 运行测试 + 提交**

```bash
flutter test test/widgets/empty_state_test.dart
git add lib/shared/widgets/empty_state.dart test/widgets/empty_state_test.dart
git commit -m "feat: 添加统一 EmptyState widget 与测试"
```

---

### Task 6: 接入 EmptyState + 关键交互动画（flutter_animate）

**Files:**
- Modify: `lib/features/parental/ad_creatives_view.dart`（空状态用 EmptyState + 列表项入场动画）
- Modify: `lib/features/parental/ad_collections_view.dart`（同上）
- Modify: `lib/features/player/playback_view.dart`（片段切换淡入动画）

**Interfaces:**
- Consumes: Task 5 `EmptyState`、`flutter_animate`。

- [ ] **Step 1: ad_creatives_view 空状态 + 动画**

把 `controller.creatives.isEmpty ? Center(child: Text('暂无素材...')) :` 改为：

```dart
EmptyState(
  icon: Icons.movie_outlined,
  title: '暂无素材',
  subtitle: '点右下角 + 添加广告素材',
  actionLabel: '添加',
  onAction: () => _showEditor(context, controller),
)
```

列表项加 `.animate().fadeIn(duration: 200.ms).slideY(begin: 0.1)`（在 `ListView.builder` 的 itemBuilder 返回的 widget 链上加）。补 import：`import 'package:flutter_animate/flutter_animate.dart';` + `import '../../../shared/widgets/empty_state.dart';`。

- [ ] **Step 2: ad_collections_view 同样改造**（空状态 + 列表动画）。

- [ ] **Step 3: playback_view 片段切换淡入**

在 `Video` widget 外包一层 `AnimatedSwitcher`，或对 `current` 用 Obx 触发淡入：

```dart
Obx(() => AnimatedSwitcher(
  duration: 300.ms,
  child: Video(key: ValueKey(controller.current.value?.assetPath), controller: ...),
))
```

> 简化：本期只在 `current` 变化时给整个 Video 区域加 fadeIn 动画，不做复杂切换。

- [ ] **Step 4: 静态分析 + 提交**

```bash
flutter analyze
flutter test
git add lib/features/parental/ad_creatives_view.dart lib/features/parental/ad_collections_view.dart lib/features/player/playback_view.dart
git commit -m "feat: 接入 EmptyState + 列表入场动画 + 片段切换淡入"
```

---

### Task 7: 首页 + 配色细节 polish

**Files:**
- Modify: `lib/app/modules/home/views/home_view.dart`
- Modify: `lib/app/core/app_colors.dart`（如需补 success/warning 色）

- [ ] **Step 1: 首页美化**

改进首页布局：大图标节目卡片网格（替代当前简单列表），加今日可看集数提示，家长区入口用更醒目的卡片。

- [ ] **Step 2: 配色补全（如需）**

在 `app_colors.dart` 补 `success`（绿）、`warning`（橙）色用于状态指示。

- [ ] **Step 3: macOS 实跑验收 + 提交**

```bash
flutter build macos --debug
flutter run -d macos   # 验收：首页美化 + 家长区动画 + 空状态
git add lib/app/modules/home/views/home_view.dart lib/app/core/app_colors.dart
git commit -m "feat: 首页美化 + 配色补全（polish 收尾）"
```

---

## Polish 完成验收标准

- [ ] `flutter analyze` 无 issue
- [ ] `flutter test` 全部通过（含新增 EmptyState + PIN hash 测试）
- [ ] PIN hash：setPin 后存储非明文；旧明文自动迁移；changePin 验证旧 PIN
- [ ] 节目计划编辑：RuleSetEditor 可加/改/删节目计划（选节目 + 集数）
- [ ] 假期日期微调：annualRange 改 MM-DD、fixedDates 改日期列表
- [ ] 统一空状态：列表空时显示 EmptyState（图标+标题+动作）
- [ ] 动画：列表入场 fadeIn、片段切换淡入
- [ ] 首页美化 + macOS 实跑通过
