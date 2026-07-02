import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:media_kit/media_kit.dart';

import 'app/core/app_constants.dart';
import 'app/core/app_theme.dart';
import 'app/modules/home/bindings/home_binding.dart';
import 'app/modules/home/views/home_view.dart';
import 'app/modules/player/bindings/player_binding.dart';
import 'app/modules/player/views/player_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. 初始化本地存储
  await GetStorage.init(AppConstants.storageBox);

  // 2. 初始化视频播放引擎（必须在使用 Player 之前调用）
  MediaKit.ensureInitialized();

  runApp(const KidsTvApp());
}

/// 应用根 Widget。
class KidsTvApp extends StatelessWidget {
  const KidsTvApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: '/',
      getPages: [
        GetPage(
          name: '/',
          page: () => const HomeView(),
          binding: HomeBinding(),
        ),
        GetPage(
          name: '/player',
          page: () => const PlayerView(),
          binding: PlayerBinding(),
        ),
      ],
    );
  }
}
