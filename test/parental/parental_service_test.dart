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

    test('getPin 返回当前 PIN', () async {
      final svc = ParentalService(box);
      expect(svc.getPin(), '0000');
      await svc.setPin('4321');
      expect(svc.getPin(), '4321');
    });

    test('重启模拟（新实例同容器）PIN 持久', () async {
      await ParentalService(box).setPin('5678');
      expect(ParentalService(box).getPin(), '5678');
    });
  });
}
