import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../data/models/playback_context.dart';
import 'media_player.dart';
import 'playback_controller.dart';

/// 播放页视图。Obx 读 PlaybackController 状态。
class PlaybackView extends StatelessWidget {
  const PlaybackView({super.key});

  @override
  Widget build(BuildContext context) {
    // PlaybackController 在路由 binding 注入（这里 Get.find）
    final controller = Get.find<PlaybackController>();
    final player = Get.find<MediaPlayer>() as MediaKitPlayer;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // 片段切换淡入：以 current 的 assetPath 为 key，
            // 切换片段时整个 Video 区域淡入，过渡更自然。
            Obx(() {
              final key = controller.current.value?.assetPath;
              return KeyedSubtree(
                key: ValueKey(key),
                child: Center(
                  child: Video(controller: VideoController(player.kitPlayer)),
                ),
              )
                  .animate(key: ValueKey(key))
                  .fadeIn(duration: 300.ms);
            }),
            // 关闭按钮
            Positioned(
              top: 16,
              left: 16,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 32),
                onPressed: () => Get.back(),
              ),
            ),
            // 状态指示（验收用，正式 UI 在 Phase 4）
            Positioned(
              top: 16,
              right: 16,
              child: Obx(() => _PhaseChip(phase: controller.phase.value)),
            ),
            // 跳过按钮（家长用）
            Positioned(
              bottom: 24,
              right: 24,
              child: Obx(() => controller.current.value == null
                  ? const SizedBox.shrink()
                  : FloatingActionButton(
                      onPressed: controller.skipCurrent,
                      child: const Icon(Icons.skip_next),
                    )),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhaseChip extends StatelessWidget {
  const _PhaseChip({required this.phase});
  final PlaybackPhase phase;

  @override
  Widget build(BuildContext context) {
    const labels = {
      PlaybackPhase.preroll: '片头广告',
      PlaybackPhase.inEpisode: '正片',
      PlaybackPhase.betweenEpisodes: '集间',
      PlaybackPhase.allCompleted: '已播完',
      PlaybackPhase.postroll: '片尾循环',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        labels[phase] ?? phase.name,
        style: const TextStyle(color: Colors.white, fontSize: 14),
      ),
    );
  }
}
