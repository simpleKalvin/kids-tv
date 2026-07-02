### Task 1: 工程初始化与依赖配置

**Files:**
- Create: `pubspec.yaml`
- Create: `.gitignore`
- Create: `analysis_options.yaml`

**Interfaces:**
- Produces: 一个可被后续所有 task 依赖的、含全部依赖的 Flutter 工程根目录。

- [ ] **Step 1: 用 flutter create 生成工程骨架（覆盖当前空目录）**

```bash
cd /Users/eskyfun/develop/private_project
rm -rf kids-tv
flutter create --org com.kidstv --project-name kids_tv --platforms=macos,ios,android,windows kids-tv
cd kids-tv
```

> 说明：`flutter create` 不支持 linux/web 之外的 TV 平台；TV 适配在本期靠焦点层抽象，不走 platform channel。`--platforms` 显式列出本期需要的平台。

- [ ] **Step 2: 覆写 pubspec.yaml，写入全部依赖与资源声明**

把 `pubspec.yaml` 整体替换为：

```yaml
name: kids_tv
description: Kids TV — 儿童视频播放应用，含节目单排播系统
publish_to: 'none'
version: 0.1.0+1

environment:
  sdk: ^3.12.0
  flutter: ">=3.24.0"

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8

  # 状态管理 / 路由 / DI / 国际化
  get: 4.7.3

  # 本地存储
  get_storage: 2.1.1

  # 视频播放（全平台）
  media_kit: 1.2.6
  media_kit_video: 2.0.1
  media_kit_libs_video: 1.0.7

  # 数据模型
  freezed_annotation: 3.0.0
  json_annotation: 4.9.0

  # 工具
  collection: 1.19.1
  uuid: 4.5.3
  path_provider: 2.1.6

  # UI
  google_fonts: 8.1.0
  flutter_svg: 2.3.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: 5.0.0

  # 代码生成
  build_runner: 2.15.0
  freezed: 3.2.5
  json_serializable: 6.14.0

flutter:
  uses-material-design: true

  assets:
    - assets/content/
    - assets/videos/
    - assets/images/
```

- [ ] **Step 3: 创建分析规则文件**

`analysis_options.yaml`：

```yaml
include: package:flutter_lints/flutter.yaml

linter:
  rules:
    prefer_const_constructors: true
    prefer_const_literals_to_create_immutables: true
    avoid_print: true

analyzer:
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
```

- [ ] **Step 4: 写 .gitignore（Flutter 标准 + macOS）**

`.gitignore`：

```
# Flutter / Dart
.dart_tool/
.flutter-plugins
.flutter-plugins-dependencies
.packages
.pub-cache/
.pub/
build/
.fvm/

# IDE
.idea/
.vscode/
*.iml
*.ipr
*.iws

# macOS
.DS_Store

# Generated
*.freezed.dart
*.g.dart
!lib/**/*.freezed.dart
!lib/**/*.g.dart
```

- [ ] **Step 5: 创建资源目录占位**

```bash
mkdir -p assets/content assets/videos assets/images
touch assets/content/.gitkeep assets/videos/.gitkeep assets/images/.gitkeep
```

- [ ] **Step 6: 拉依赖并验证能生成默认工程**

```bash
flutter pub get
```

Expected: `Got dependencies!` 末行。若失败，检查版本号拼写。

- [ ] **Step 7: 初始化 git 并首次提交**

```bash
cd /Users/eskyfun/develop/private_project/kids-tv
git init
git add -A
git commit -m "chore: 初始化 Flutter 工程与依赖配置"
```

---

