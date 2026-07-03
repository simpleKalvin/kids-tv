import 'dart:convert';

import 'package:get_storage/get_storage.dart';

import '../models/watch_progress.dart';

/// 观看进度仓储接口。
abstract class ProgressRepository {
  WatchProgress? get(String episodeId);
  Future<void> save(WatchProgress p);
  Future<void> clear(String episodeId);
}

/// GetStorage 实现（生产用 `kids_tv` 容器）。
class GetStorageProgressRepository implements ProgressRepository {
  GetStorageProgressRepository(this.box);

  final GetStorage box;

  static const String _prefix = 'progress_';

  @override
  WatchProgress? get(String episodeId) {
    final raw = box.read<String>('$_prefix$episodeId');
    if (raw == null) return null;
    return WatchProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> save(WatchProgress p) async {
    await box.write('$_prefix${p.episodeId}', jsonEncode(p.toJson()));
  }

  @override
  Future<void> clear(String episodeId) async => box.remove('$_prefix$episodeId');
}
