import 'dart:convert';

import 'package:get_storage/get_storage.dart';

import '../models/watch_progress.dart';

/// 观看进度仓储：用 GetStorage 持久化每集进度。
///
/// 构造接收 GetStorage 实例便于测试注入（生产用 `kids_tv` 容器）。
class ProgressRepository {
  ProgressRepository(this.box);

  final GetStorage box;

  static const String _prefix = 'progress_';

  /// 取某集进度；无记录返回 null。
  WatchProgress? get(String episodeId) {
    final raw = box.read<String>('$_prefix$episodeId');
    if (raw == null) return null;
    return WatchProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// 保存进度。
  Future<void> save(WatchProgress p) async {
    await box.write('$_prefix${p.episodeId}', jsonEncode(p.toJson()));
  }

  /// 清除某集进度。
  Future<void> clear(String episodeId) async {
    await box.remove('$_prefix$episodeId');
  }
}
