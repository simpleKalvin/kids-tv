import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import '../../../data/video_model.dart';

/// 视频播放页控制器。
class PlayerController extends GetxController {
  late final Player player;

  /// 当前播放的视频。
  final currentVideo = Rx<VideoModel?>(null);

  /// 播放位置（秒）。
  final position = 0.obs;

  /// 视频总时长（秒）。
  final duration = 0.obs;

  /// 是否正在播放。
  final isPlaying = false.obs;

  @override
  void onInit() {
    super.onInit();
    currentVideo.value = Get.arguments as VideoModel?;

    player = Player();
    player.stream.position.listen((p) => position.value = p.inSeconds);
    player.stream.duration.listen((d) => duration.value = d.inSeconds);
    player.stream.playing.listen((p) => isPlaying.value = p);

    _open();
  }

  Future<void> _open() async {
    final video = currentVideo.value;
    if (video == null || video.assetPath.isEmpty) return;
    await player.open(Media('asset://${video.assetPath}'));
  }

  Future<void> togglePlay() async {
    if (isPlaying.value) {
      await player.pause();
    } else {
      await player.play();
    }
  }

  @override
  void onClose() {
    player.dispose();
    super.onClose();
  }
}
