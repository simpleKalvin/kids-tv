import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';

/// 首页媒体库视图。
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kids TV'),
        // 验收用：进入今日播放页 + 家长区入口
        actions: [
          IconButton(
            icon: const Icon(Icons.play_circle_fill),
            tooltip: '今日播放',
            onPressed: () => Get.toNamed('/playback'),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: '家长区',
            onPressed: () => Get.toNamed('/parental'),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.videos.isEmpty) {
          return const Center(child: Text('暂无内容'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.videos.length,
          itemBuilder: (_, index) {
            final video = controller.videos[index];
            return Card(
              child: ListTile(
                leading: const Icon(Icons.play_circle_fill, size: 48),
                title: Text(video.title),
                onTap: () => controller.openPlayer(video),
              ),
            );
          },
        );
      }),
    );
  }
}
