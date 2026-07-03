import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:kids_tv/shared/services/parental_service.dart';

void main() {
  const testBox = 'kids_tv_parental_test';
  late GetStorage box;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async {
      final dir = await Directory.systemTemp.createTemp('gs_parental_test_');
      return dir.path;
    });
    await GetStorage.init(testBox);
    box = GetStorage(testBox);
    await box.erase();
  });

  tearDown(() async => box.erase());

  group('ParentalService', () {
    test('无存储时默认 PIN 为 0000', () {
      expect(ParentalService(box).verify('0000'), true);
    });

    test('setPin 后 verify 用新 PIN 通过', () async {
      final svc = ParentalService(box);
      await svc.setPin('1234');
      expect(svc.verify('1234'), true);
      expect(svc.verify('0000'), false);
    });

    test('错误 PIN 校验失败', () async {
      final svc = ParentalService(box);
      await svc.setPin('9999');
      expect(svc.verify('0000'), false);
    });

    test('重启模拟（新实例同容器）PIN 持久', () async {
      await ParentalService(box).setPin('5678');
      expect(ParentalService(box).verify('5678'), true);
    });

    test('setPin 后存储的不是明文（hash 化）', () async {
      final svc = ParentalService(box);
      await svc.setPin('1234');
      // 直接读存储键，确认不是明文 1234
      final stored = box.read<String>('parental_pin');
      expect(stored, isNot('1234'));
      expect(stored?.length, greaterThan(20)); // hex 较长
    });

    test('verify 对同一 PIN 多次结果一致', () async {
      final svc = ParentalService(box);
      await svc.setPin('abcd');
      expect(svc.verify('abcd'), true);
      expect(svc.verify('abcd'), true); // 重复 verify 稳定
    });

    test('明文旧数据自动迁移为 hash', () async {
      // 模拟旧版本存的明文
      await box.write('parental_pin', '9999');
      final svc = ParentalService(box);
      expect(svc.verify('9999'), true);
      // 迁移后存储不再是明文
      expect(box.read<String>('parental_pin'), isNot('9999'));
    });

    test('changePin 验证旧 PIN 后设新', () async {
      final svc = ParentalService(box);
      await svc.setPin('1111');
      expect(await svc.changePin('0000', '2222'), false); // 旧 PIN 错
      expect(await svc.changePin('1111', '2222'), true);
      expect(svc.verify('2222'), true);
      expect(svc.verify('1111'), false);
    });
  });
}
