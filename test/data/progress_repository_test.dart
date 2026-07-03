import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:kids_tv/data/models/watch_progress.dart';
import 'package:kids_tv/data/progress/progress_repository.dart';

void main() {
  const testBox = 'kids_tv_progress_test';
  late GetStorage box;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async {
      final dir = await Directory.systemTemp.createTemp('gs_progress_test_');
      return dir.path;
    });
    await GetStorage.init(testBox);
    box = GetStorage(testBox);
    await box.erase();
  });

  tearDown(() async => box.erase());

  group('ProgressRepository', () {
    test('save 后 get 返回该进度', () async {
      final repo = GetStorageProgressRepository(box);
      final p = WatchProgress(episodeId: 'ep1', positionSeconds: 30, updatedAt: DateTime(2026, 7, 3));
      await repo.save(p);
      final got = repo.get('ep1');
      expect(got?.positionSeconds, 30);
      expect(got?.episodeId, 'ep1');
    });

    test('无记录返回 null', () {
      expect(GetStorageProgressRepository(box).get('nope'), isNull);
    });

    test('clear 后 get 返回 null', () async {
      final repo = GetStorageProgressRepository(box);
      await repo.save(const WatchProgress(episodeId: 'ep1', positionSeconds: 5));
      await repo.clear('ep1');
      expect(repo.get('ep1'), isNull);
    });

    test('重启模拟（新实例）数据持久', () async {
      await GetStorageProgressRepository(box).save(const WatchProgress(episodeId: 'ep1', positionSeconds: 99));
      expect(GetStorageProgressRepository(box).get('ep1')?.positionSeconds, 99);
    });
  });
}
