import 'package:get/get.dart';
import '../controllers/player_controller.dart';

/// 视频播放页依赖绑定。
class PlayerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PlayerController>(() => PlayerController());
  }
}
