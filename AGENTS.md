# AGENTS.md — Kids TV

面向未来 ZCode Agent 的项目工作指引。先读本文，再动手。

## 开发流程要求（强制）

- **TDD 优先**：所有功能开发与缺陷修复**必须采用 TDD（测试驱动开发）**——先写失败测试，再写实现使其通过，最后重构。任何"先实现后补测试"的做法都不被接受。涉及排播逻辑、Repository、进度记忆等业务核心尤其严格。
- **删除需授权**：任何**删除操作**（删除文件、目录、代码块、资源、配置或 git 历史）**必须先征得用户（eskyfun）明确同意**，不得自行决定。包括但不限于：移除依赖、删测试、清空已有实现、覆盖既有文件。删除前先说明动机与影响范围，等待确认。
- **良好工程思维**：改动要考虑可维护性、可读性、可测试性与扩展性，避免临时凑数或重复代码；遵循单一职责、依赖倒置、接口隔离等基础原则，跨层数据流清晰、边界明确。
- **开闭原则（OCP）**：对扩展开放、对修改关闭。新增功能优先通过**扩展**（新模块、新子类、新策略实现、新 Repository 实现）完成，而非改动既有稳定代码；需求变更时用策略/工厂等模式隔离变化点，避免散落各处的 `if/else` 分支。
- **适当使用设计模式**：在变化点、复用点、复杂协作处合理运用设计模式（如 Repository 抽象数据源、Strategy 实现排播三模式切换、Factory 构建不同平台的交互组件、Observer/Rx 处理状态）。**反对滥用**——简单逻辑保持直白，勿为模式而模式；选用前说明它解决了什么问题。
- **代码即文档**：所有公开 API、Controller、Repository、模型、复杂业务方法必须有中文文档注释（`///`），说明用途、参数、返回值与边界行为；复杂逻辑在实现处补充说明"为什么这么做"。视图层关键交互与自定义 Widget 也应注明用途。生成文件（`*.g.dart` / `*.freezed.dart`）除外。

## 项目简介

Kids TV 是一个面向儿童的跨平台视频播放应用（Flutter），核心差异化是**节目单排播系统**：像电视台一样为孩子安排"什么时间看什么"，引导观看节奏而非无限制点播。

- **目标平台**：当前可运行 macOS + Android；架构预留 iOS / TV（Apple TV / Android TV / Fire TV）/ Windows。
- **内容来源**：本地内置视频（初期为 Mock 占位数据，后续填入 `assets/content/`）。
- **用户模型**：单孩子、无账号；家长区通过 PIN 进入。
- **协议**：GPL-3.0。

## 常用命令

```bash
flutter pub get                       # 安装依赖
flutter run -d macos                  # 桌面端运行（首选开发平台）
flutter run -d <android-device>       # Android 运行
flutter analyze                       # 静态分析 / lint（CI 前必过）
flutter test                          # 全量测试
flutter test test/widget_test.dart    # 单文件测试
dart run build_runner build --delete-conflicting-outputs   # 生成 freezed / *.g.dart 代码
```

> 修改了带 `@freezed` / `@JsonSerializable` 注解的模型后，必须重新跑 `build_runner`。

## 架构与分层

**Feature-first 分层架构 + GetX**（状态管理 / 路由 / 依赖注入 / 国际化）。

- 完整目标架构见 `docs/superpowers/specs/2026-07-02-kids-tv-initial-architecture-design.md`，**改动目录结构或新增模块前必读**。
- 当前实现处于"初始骨架"阶段，目录与目标架构有差异：
  - 现状：`lib/app/{core,data,modules/{home,player}}`（见 `README.md`）。
  - 目标：`lib/{app,core,shared,features,data}`，按 `features/<name>/{controller,view,widgets,models,repository}` 组织。
- **数据流**：`View ↔ Controller (Rx/Obx) ↔ Repository ↔ GetStorage + 本地 JSON ↔ assets/content/`。View 不直接访问 Repository；Controller 不直接持有 Widget。
- **平台适配**：交互层用 `Get.platform.isTV / isDesktop / isMobile` 分支，Controller / Repository 全平台共享。
- **排播三模式**（核心）：`strict`（严格时间表）/ `daily`（每日计划）/ `hybrid`（混合型），家长区可切换全局模式。

## 代码约定

- **lint**：`analysis_options.yaml` 启用 `prefer_const_constructors`、`prefer_const_literals_to_create_immutables`、`avoid_print`。
  - 禁止 `print()` —— 需要日志时使用 GetX 的日志或 `debugPrint`（注意 `avoid_print` 对 `debugPrint` 不报错）。
  - 能用 `const` 构造的一律加 `const`。
- **生成文件**：`*.g.dart`、`*.freezed.dart` 由 `build_runner` 生成，已在 analyzer 中排除，**不要手改**。
- **模型**：目标用 `freezed` + `json_serializable` 做不可变模型；当前 `lib/app/data/*.dart` 仍是手写可变类，新增共享模型时改用 freezed。
- **导入**：相对路径优先（当前代码风格），包内导入避免冗余 `package:kids_tv/...`。
- **注释/文档**：现有代码用中文文档注释（`///`），保持一致。
- **存储**：GetStorage 容器名固定为 `kids_tv`（见 `app_constants.dart` 的 `storageBox`），不要新建其它容器。

## 关键约束 / 易错点

- **MediaKit**：必须在创建任何 `Player` 前调用 `MediaKit.ensureInitialized()`（已在 `main.dart` 完成）。删除/调整 `main.dart` 初始化顺序时务必保留。
- **视频资源**：通过 `asset://<path>` scheme 打开；新增视频需同时在 `pubspec.yaml` 的 `assets:` 下声明目录。
- **播放进度记忆**：依赖 GetStorage 持久化，`profileId` 字段当前固定 `"default"`（多孩子档案为预留扩展）。
- **桌面端打包**：media_kit 桌面端各平台需额外 native libs 配置，改动构建配置前参考 media_kit 官方文档。
- **儿童友好 UI**：大字体、大点击区、明亮配色、图标驱动、最少文字；主题见 `lib/app/core/app_theme.dart`。

## 文档导航

| 文件 | 用途 |
| --- | --- |
| `README.md` | 项目概览、当前目录结构、运行方式 |
| `docs/superpowers/specs/2026-07-02-kids-tv-initial-architecture-design.md` | 目标架构、数据模型、排播系统设计（改动架构前必读） |
| `docs/superpowers/plans/2026-07-02-kids-tv-initial-scaffold.md` | 初始骨架实现计划 |
| `LICENSE` | GPL-3.0 全文 |
