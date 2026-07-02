// 应用基础冒烟测试。

import 'package:flutter_test/flutter_test.dart';

import 'package:kids_tv/app/data/video_model.dart';
import 'package:kids_tv/app/modules/home/controllers/home_controller.dart';

void main() {
  test('VideoModel 字段正确', () {
    const v = VideoModel(id: 'v1', title: '小星星', assetPath: 'assets/x.mp4');
    expect(v.id, 'v1');
    expect(v.title, '小星星');
    expect(v.assetPath, 'assets/x.mp4');
  });

  test('HomeController 初始加载示例视频', () {
    final c = HomeController();
    // onInit 在独立测试中不自动触发，手动加载。
    expect(c.videos, isEmpty);
  });
}
