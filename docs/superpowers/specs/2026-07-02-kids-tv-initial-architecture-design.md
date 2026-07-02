# Kids TV — 初始架构设计 (Initial Architecture Design)

- **Date:** 2026-07-02
- **Status:** Approved (pending implementation plan)
- **Owner:** eskyfun
- **Scope:** 全新 Flutter 项目初始架构骨架 + 核心流程跑通

## 1. 项目概述 (Overview)

Kids TV 是一个面向儿童的视频播放应用，核心差异化是 **节目单排播系统**：像电视台一样为孩子安排"什么时间看什么"，引导观看节奏而非无限制点播。

### 1.1 目标平台

- **移动端**（iOS + Android）：触控交互
- **电视端**（Apple TV / Android TV / Fire TV）：遥控器 D-pad，需焦点导航
- **桌面端**（macOS / Windows）：鼠标 + 键盘

所有平台共享同一套业务逻辑（Controller / Repository），仅 UI 交互层按平台分支。

### 1.2 内容来源

**本地/内置视频**。初期使用 Mock 数据（占位图 + 空视频文件）跑通全部流程，实际内容后续填充到 `assets/content/`。

### 1.3 用户模型

**单孩子、无账号**。打开即用，家长区通过 PIN 进入。架构预留多孩子档案扩展性（数据模型带 `profileId` 字段，但当前固定为单一默认值）。

## 2. 核心功能 (Features)

| 功能 | 说明 | 初始范围 |
|------|------|---------|
| 节目单排播 | 三种模式：严格时间表 / 每日计划 / 混合型；可切换 | 骨架 + 只读展示 |
| 视频播放 | 本地 mp4 播放（media_kit） | ✅ 完整 |
| 播放进度记忆 | 记录每集观看位置，下次续看 | ✅ 完整 |
| 分类与节目集合 | 按节目系列/分类浏览 | 只读展示 |
| 收藏 | 收藏喜欢的视频 | ⏸️ 后续迭代 |
| 家长控制 | PIN 锁、每日时长限制、节目属性配置 | PIN + 时长统计（只读） |

### 2.1 排播模式（核心差异化）

排播系统支持三种模式，**家长可在家长区切换全局模式**：

- **strict（严格时间表）**：到指定时间才能看对应集；错过则需等待重播或次日。强仪式感。
- **daily（每日计划）**：今日计划 N 集，何时看由孩子决定；节目单是"今日安排"指引。
- **hybrid（混合型）**：有建议时段（如 18:30-19:00），时段内可随时开始/暂停/回看；错过时段当天仍可补看，次日解锁下一批。

排播配置由**预设模板（开箱即用）+ 家长自定义**结合：模板按年龄/节目类型预设，家长可微调或完全自定义。

### 2.2 排播数据模型

```dart
enum ScheduleMode { strict, daily, hybrid }

// 全局排播配置
class ScheduleConfig {
  ScheduleMode mode;
  List<ScheduleSlot> slots;      // 排播时段列表
  bool useTemplate;              // 是否使用预设模板
  String? templateId;            // 模板 ID
}

// 单个排播时段/规则
class ScheduleSlot {
  int dayOfWeek;                 // 0-6（周一到周日）
  TimeOfDay? startTime;          // strict/hybrid 用；daily 为 null
  TimeOfDay? endTime;            // hybrid 用
  String episodeId;              // 要播的集
  SkipPolicy skipPolicy;         // 片头/广告是否可跳过
}
```

## 3. 架构设计 (Architecture)

### 3.1 架构风格

**Feature-first 分层架构**：按业务功能切分模块，每模块内部按 data / domain / app 三层组织。GetX 提供状态管理、路由、依赖注入、国际化。

### 3.2 目录结构

```
lib/
├── main.dart                      # 入口：初始化 MediaKit/GetStorage/GetX
├── app/
│   ├── app.dart                   # MaterialApp.router 配置
│   ├── routes.dart                # GetX 路由表
│   ├── theme/                     # 主题（儿童友好配色/字体/大按钮）
│   ├── bindings/                  # 全局 binding（依赖初始化）
│   └── translations.dart          # 国际化（zh/en）
├── core/
│   ├── constants/                 # 应用常量
│   ├── errors/                    # 异常体系
│   ├── utils/                     # 工具（时间、时长格式化）
│   └── extensions/                # Dart 扩展
├── shared/
│   ├── widgets/                   # 复用组件（大按钮、卡片、焦点框）
│   └── services/                  # 跨模块服务（PIN、定时器、存储）
├── features/
│   ├── home/                      # 首页：今日排播总览入口
│   ├── schedule/                  # ★ 节目单排播系统（核心）
│   ├── player/                    # 视频播放（media_kit）
│   ├── catalog/                   # 节目库/分类/节目集合
│   ├── favorites/                 # 收藏
│   ├── progress/                  # 观看进度记忆
│   └── parental/                  # 家长区（PIN/时长/配置）
└── data/
    ├── models/                    # 共享数据模型
    ├── repositories/              # 仓储（本地 JSON / GetStorage）
    └── seed/                      # Mock 数据种子（内容后填）
```

### 3.3 功能模块内部结构（以 schedule 为例）

```
features/schedule/
├── schedule_controller.dart       # GetxController：状态 + 业务逻辑
├── schedule_view.dart             # UI（页面/widget）
├── widgets/                       # 模块专属组件
├── models/
│   ├── schedule_mode.dart         # enum: strict | daily | hybrid
│   ├── schedule_config.dart       # 排播配置实体
│   └── schedule_slot.dart         # 单个排播时段
└── schedule_repository.dart       # 数据读写
```

### 3.4 核心数据模型（data/models）

| 模型 | 说明 |
|------|------|
| `Show` | 节目系列（id, title, cover, ageRange, episodes[], attributes） |
| `Episode` | 单集（id, showId, index, title, assetPath, duration, attributes） |
| `Category` | 分类（id, name, icon, showIds[]） |
| `ScheduleConfig` | 全局排播配置（mode, slots, useTemplate） |
| `ScheduleSlot` | 排播时段（dayOfWeek, startTime?, endTime?, episodeId, skipPolicy） |
| `WatchProgress` | 观看进度（profileId, episodeId, position, completedAt） |
| `Favorite` | 收藏（profileId, episodeId/showId, addedAt） |
| `ParentalSettings` | 家长设置（pinHash, dailyLimitMinutes, contentFilter） |
| `WatchSession` | 当日观看会话（profileId, date, totalSeconds, sessions[]） |

> `profileId` 字段为多孩子档案预留扩展，当前固定为默认值 `"default"`。

### 3.5 数据流

```
UI (View)
  ↕ GetX 响应式（Rx / Obx）
Controller (业务状态 + 逻辑)
  ↕ 调用
Repository
  ↕ 读写
GetStorage（设置/进度/收藏）+ 本地 JSON（节目元数据/排播配置）
  ↕ 加载
assets/content/（mock 内容种子，后续替换）
```

### 3.6 平台适配策略

- **交互层分支**：用 `Get.platform.isTV` / `isDesktop` / `isMobile` 在 View 层选择不同的交互组件，共享同一套 Controller。
- **焦点导航**：`shared/widgets/focusable.dart` 提供 TV 端可聚焦组件，统一焦点框视觉。移动/桌面端该组件退化为普通可点击组件。
- **播放器**：media_kit 自身处理跨平台解码，无需平台分支。

## 4. 技术栈 (Tech Stack)

| 包 | 用途 |
|----|------|
| `get` | 状态管理 / 路由 / 依赖注入 / 国际化 |
| `media_kit` + `media_kit_video` + `media_kit_libs_*` | 视频播放（全平台） |
| `get_storage` | 轻量本地存储（设置/进度/收藏） |
| `freezed` + `json_serializable` | 不可变数据模型 + JSON 解析 |
| `flutter_svg` | 矢量图标 |
| `google_fonts`（或本地字体） | 儿童友好字体 |

构建工具：`build_runner`（生成 freezed/json 代码）。

## 5. 初始实现范围 (Initial Scope — YAGNI)

**目标：跑通从打开 App → 看到今日排播 → 播放视频 → 记住进度 → 家长区查看 的完整闭环。**

### 5.1 第一期（本次实现）

1. **项目骨架**：Flutter 工程 + 全平台构建配置 + 路由 + 主题 + 全局 binding
2. **数据层**：Mock 内容种子（占位图 + 空视频）+ 全部数据模型 + Repository
3. **首页**：今日排播总览（只读）
4. **播放器**：本地 mp4 播放 + 进度记忆
5. **节目单排播**：三模式骨架 + 只读展示（配置 UI 在家长区二期）
6. **家长区**：PIN 进入 + 当日观看时长统计（只读）

### 5.2 明确排除（后续迭代）

- 收藏功能完整 UI
- 家长区配置 UI（编辑排播、设时长上限、内容过滤）
- 片头/广告策略的完整实现（数据模型已预留 `skipPolicy`）
- 多孩子档案 UI
- 实际节目内容填充

## 6. 非功能考量 (Non-Functional)

- **可测试性**：Controller 与 Repository 分离，Repository 接口可 mock，便于单元测试排播逻辑。
- **可扩展性**：`profileId`、`skipPolicy`、`ScheduleMode` 为后续功能预留；数据层抽象允许后续替换为后端 API。
- **儿童友好 UI**：大字体、大点击区、明亮配色、最少文字、图标驱动。
- **离线优先**：全部内容本地化，无网络依赖。

## 7. 风险与待决项 (Risks / Open Items)

| 项 | 说明 | 处理 |
|----|------|------|
| Mock 内容的"空视频" | 需要一个最小可播放的 mp4 用于调试 | 生成一个几秒的纯色 mp4 放 assets |
| TV 平台焦点导航复杂度 | Flutter TV 焦点生态不成熟 | 抽象 `focusable.dart`，初期手动管理焦点 |
| media_kit 桌面端打包 | 各平台需额外配置 native libs | 按 media_kit 官方文档逐平台配置 |

## 8. 验收标准 (Acceptance)

第一期完成的标志：

- [ ] `flutter run` 能在 macOS 桌面端启动并显示首页
- [ ] 首页展示今日排播（基于 Mock 数据）
- [ ] 点击排播项可进入播放器播放本地视频
- [ ] 退出播放器后再次进入，从上次位置续播
- [ ] 家长区可通过 PIN 进入，显示当日累计观看时长
- [ ] 排播模式（strict/daily/hybrid）可在数据层切换并影响首页展示
