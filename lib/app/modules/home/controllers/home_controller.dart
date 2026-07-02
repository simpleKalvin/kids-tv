import 'package:get/get.dart';
import '../../../data/video_model.dart';

/// 首页控制器。
class HomeController extends GetxController {
  /// 媒体库视频列表。
  final videos = <VideoModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadMock();
  }

  /// 加载示例数据（后续替换为真实数据源）。
  void _loadMock() {
    videos.value = const [
      VideoModel(
        id: 'v1',
        title: '小星星',
        assetPath: '',
      ),
      VideoModel(
        id: 'v2',
        title: '两只老虎',
        assetPath: '',
      ),
    ];
  }

  /// 跳转到播放页。
  void openPlayer(VideoModel video) {
    Get.toNamed('/player', arguments: video);
  }
}
