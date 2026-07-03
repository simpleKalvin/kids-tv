import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:kids_tv/data/ad/ad_repository.dart';
import 'package:kids_tv/data/ad/get_storage_ad_repository.dart';
import 'package:kids_tv/data/models/ad_collection.dart';
import 'package:kids_tv/data/models/ad_creative.dart';

void main() {
  /// 构造含 3 条素材（1 条禁用）、1 个集合引用其中 2 条启用素材的仓储。
  InMemoryAdRepository buildRepo() {
    return InMemoryAdRepository(
      creatives: const [
        AdCreative(id: 'a1', title: 'A1', assetPath: 'p1'),
        AdCreative(id: 'a2', title: 'A2', assetPath: 'p2'),
        AdCreative(id: 'a3', title: 'A3', assetPath: 'p3', enabled: false),
      ],
      collections: const [
        AdCollection(id: 'col', name: 'C', creativeIds: ['a1', 'a2', 'a3']),
      ],
    );
  }

  group('InMemoryAdRepository.pick', () {
    test('loop=false 取 min(count, 可用数)', () {
      final repo = buildRepo();
      // 集合引用 3 个但 a3 禁用 → 启用 2 条；要 5 条但 loop=false → 只返 2
      final picked = repo.pick('col', 5, false);
      expect(picked.length, 2);
      expect(picked.map((c) => c.id), ['a1', 'a2']);
    });

    test('loop=true 不足则从头循环取满', () {
      final repo = buildRepo();
      // 启用 2 条，要 5 条 loop=true → [a1, a2, a1, a2, a1]
      final picked = repo.pick('col', 5, true);
      expect(picked.length, 5);
      expect(picked.map((c) => c.id), ['a1', 'a2', 'a1', 'a2', 'a1']);
    });

    test('count=0 返回空', () {
      expect(buildRepo().pick('col', 0, true), isEmpty);
    });

    test('集合不存在返回空', () {
      expect(buildRepo().pick('nope', 3, true), isEmpty);
    });

    test('跳过禁用素材', () {
      final repo = buildRepo();
      // 集合引用 a3 但 a3 禁用，pick 结果不应含 a3
      final picked = repo.pick('col', 10, true);
      expect(picked.any((c) => c.id == 'a3'), false);
    });
  });

  group('InMemoryAdRepository.getByCollection', () {
    test('返回集合下全部已启用素材', () {
      final all = buildRepo().getByCollection('col');
      expect(all.length, 2);
      expect(all.map((c) => c.id), ['a1', 'a2']);
    });

    test('集合不存在返回空', () {
      expect(buildRepo().getByCollection('nope'), isEmpty);
    });
  });

  group('GetStorageAdRepository', () {
    const testBox = 'kids_tv_ad_test';
    late GetStorage box;

    setUp(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      // mock path_provider channel（与 Phase 1 Task 6 同款）。
      // 注意：本 Flutter 版本无顶层 setMockMethodCallHandler，须走
      // TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger（与
      // schedule_repository_test.dart 同款）。
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async {
          final dir = await Directory.systemTemp.createTemp('gs_ad_test_');
          return dir.path;
        },
      );
      await GetStorage.init(testBox);
      box = GetStorage(testBox);
      await box.erase();
    });

    tearDown(() async {
      await box.erase();
    });

    test('addCreative 后 getCreatives 返回该素材', () async {
      final repo = GetStorageAdRepository(box);
      const c = AdCreative(id: 'ad_1', title: 'T', assetPath: 'p', durationSeconds: 10);
      await repo.addCreative(c);
      final all = repo.getCreatives();
      expect(all.length, 1);
      expect(all.first.id, 'ad_1');
      expect(all.first.durationSeconds, 10);
    });

    test('saveCollection 后 pick 能取到素材', () async {
      final repo = GetStorageAdRepository(box);
      await repo.addCreative(const AdCreative(id: 'a1', title: 'A1', assetPath: 'p1'));
      await repo.addCreative(const AdCreative(id: 'a2', title: 'A2', assetPath: 'p2'));
      await repo.saveCollection(const AdCollection(id: 'col', name: 'C', creativeIds: ['a1', 'a2']));
      final picked = repo.pick('col', 2, false);
      expect(picked.length, 2);
      expect(picked.map((c) => c.id), ['a1', 'a2']);
    });

    test('removeCreative 后 getCreatives 不含该素材', () async {
      final repo = GetStorageAdRepository(box);
      await repo.addCreative(const AdCreative(id: 'a1', title: 'A1', assetPath: 'p1'));
      await repo.addCreative(const AdCreative(id: 'a2', title: 'A2', assetPath: 'p2'));
      await repo.removeCreative('a1');
      final all = repo.getCreatives();
      expect(all.length, 1);
      expect(all.first.id, 'a2');
    });

    test('重启模拟（新实例读同一容器）数据持久', () async {
      final repo1 = GetStorageAdRepository(box);
      await repo1.addCreative(const AdCreative(id: 'a1', title: 'A1', assetPath: 'p1'));
      // 模拟重启：用同一容器名新实例
      final repo2 = GetStorageAdRepository(box);
      expect(repo2.getCreatives().length, 1);
    });

    test('pick 集合不存在返回空', () {
      expect(GetStorageAdRepository(box).pick('nope', 3, true), isEmpty);
    });
  });
}
