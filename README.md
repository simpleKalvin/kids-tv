# Kids TV

> 一个面向儿童的跨平台视频播放应用，支持 macOS 与 Android。

## 技术栈

| 能力 | 方案 |
| --- | --- |
| 状态管理 / 路由 / 依赖注入 | [GetX](https://pub.dev/packages/get) |
| 本地存储 | [GetStorage](https://pub.dev/packages/get_storage) |
| 视频播放 | [media_kit](https://pub.dev/packages/media_kit) |

## 目录结构

```
lib/
├── main.dart                         # 入口：初始化 GetMaterialApp / GetStorage / MediaKit
└── app/
    ├── core/                         # 常量、主题颜色等
    │   ├── app_constants.dart
    │   ├── app_colors.dart
    │   └── app_theme.dart
    ├── data/                         # 数据模型
    │   ├── video_model.dart
    │   └── playlist_model.dart
    └── modules/                      # 按模块划分
        ├── home/                     # 首页媒体库
        │   ├── bindings/
        │   ├── controllers/
        │   └── views/
        └── player/                   # 视频播放页
            ├── bindings/
            ├── controllers/
            └── views/
```

## 开始使用

### 环境要求

- Flutter ≥ 3.24（开发使用 3.44.4）
- Dart ≥ 3.12
- macOS 11.0+（桌面端）/ Android（移动端）

### 运行

```bash
# 安装依赖
flutter pub get

# macOS 桌面端
flutter run -d macos

# Android
flutter run -d android
```

## 开源协议

本项目基于 [GNU General Public License v3.0](LICENSE) 开源。
