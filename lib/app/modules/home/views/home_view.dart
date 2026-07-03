import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../../core/app_colors.dart';
import '../../../data/video_model.dart';
import '../controllers/home_controller.dart';

/// 首页媒体库视图（儿童友好入口）。
///
/// 顶部一个大号「开始观看」按钮进入今日播放编排页 `/playback`；
/// 下方是更大的卡片网格展示媒体库；家长区入口为右上小锁图标。
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kids TV'),
        actions: [
          IconButton(
            icon: const Icon(Icons.lock_outline),
            tooltip: '家长区',
            onPressed: () => Get.toNamed('/parental'),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.videos.isEmpty) {
          return const Center(child: Text('暂无内容'));
        }
        final videos = controller.videos;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            // —— 开始观看（今日播放编排入口）——
            _StartWatchingButton(
              onTap: () => Get.toNamed('/playback'),
              // 今日可选节目数：简化为媒体库条目数。
              available: videos.length,
            ),
            const SizedBox(height: 24),
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 12),
              child: Text(
                '选个节目',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
            ),
            // —— 媒体库卡片网格（大卡片，儿童友好）——
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: videos.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.92,
              ),
              itemBuilder: (_, index) {
                return _VideoCard(
                  video: videos[index],
                  colorIndex: index,
                  onTap: () => controller.openPlayer(videos[index]),
                );
              },
            ),
          ],
        );
      }),
    );
  }
}

/// 「开始观看」大按钮：进入今日播放编排页。
class _StartWatchingButton extends StatelessWidget {
  const _StartWatchingButton({required this.onTap, required this.available});

  final VoidCallback onTap;
  final int available;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
          child: Row(
            children: [
              const Icon(Icons.play_circle_fill,
                  size: 56, color: Colors.white),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '开始观看',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '今日 $available 个节目',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios,
                  color: Colors.white, size: 22),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 250.ms)
        .slideY(begin: -0.08);
  }
}

/// 单个节目卡片：大图标封面 + 标题。
class _VideoCard extends StatelessWidget {
  const _VideoCard({
    required this.video,
    required this.colorIndex,
    required this.onTap,
  });

  final VideoModel video;
  final int colorIndex;
  final VoidCallback onTap;

  static const List<Color> _colors = [
    AppColors.secondary,
    AppColors.accent,
    AppColors.primary,
    Color(0xFF7E57C2),
  ];

  @override
  Widget build(BuildContext context) {
    final color = _colors[colorIndex % _colors.length];
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 封面区：渐变色块 + 大图标（无真实 cover 时的友好占位）
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [color, color.withValues(alpha: 0.7)],
                  ),
                ),
                child: Center(
                  child: Icon(Icons.smart_display_rounded,
                      size: 56, color: Colors.white.withValues(alpha: 0.92)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      video.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(Icons.play_arrow_rounded, color: color, size: 28),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
