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
import 'data/ad/ad_break_planner.dart';
import 'data/ad/end_screen_resolver.dart';
import 'data/ad/get_storage_ad_repository.dart';
import 'data/content/content_repository.dart';
import 'data/progress/progress_repository.dart';
import 'data/schedule/schedule_repository.dart';
import 'features/parental/parental_controller.dart';
import 'features/parental/parental_view.dart';
import 'features/player/media_player.dart';
import 'features/player/playback_controller.dart';
import 'features/player/playback_view.dart';
import 'shared/services/parental_service.dart';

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
        GetPage(
          name: '/playback',
          page: () => const PlaybackView(),
          binding: BindingsBuilder(() {
            // 同一 kids_tv 容器：先取一次实例，注入给需要它的仓储。
            final box = GetStorage(AppConstants.storageBox);
            Get.lazyPut<MediaPlayer>(() => MediaKitPlayer());
            Get.lazyPut<ContentRepository>(() => ContentRepository());
            Get.lazyPut<ScheduleRepository>(() => ScheduleRepository(box));
            Get.put<ProgressRepository>(
                GetStorageProgressRepository(box),
                permanent: false);
            Get.put<GetStorageAdRepository>(GetStorageAdRepository(box),
                permanent: false);
            Get.lazyPut<PlaybackController>(() => PlaybackController(
                  player: Get.find<MediaPlayer>(),
                  adBreakPlanner: DefaultAdBreakPlanner(
                      adRepository: Get.find<GetStorageAdRepository>()),
                  endScreenResolver: EndScreenResolver(
                      adRepository: Get.find<GetStorageAdRepository>()),
                  progressRepository: Get.find<ProgressRepository>(),
                ));
          }),
        ),
        GetPage(
          name: '/parental',
          page: () => const ParentalView(),
          binding: BindingsBuilder(() {
            // 同一 kids_tv 容器：PIN 服务永久常驻，controller 懒加载。
            final box = GetStorage(AppConstants.storageBox);
            if (!Get.isRegistered<ContentRepository>()) {
              Get.put(ContentRepository());
            }
            Get.put(ParentalService(box), permanent: true);
            Get.lazyPut<ParentalController>(() => ParentalController(
                  parentalService: Get.find(),
                  adRepository: GetStorageAdRepository(box),
                  scheduleRepository: ScheduleRepository(box),
                ));
          }),
        ),
      ],
    );
  }
}
