import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:kids_tv/data/models/ad_break_type.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/schedule_config.dart';
import 'package:kids_tv/data/models/schedule_rule_set.dart';
import 'package:kids_tv/data/models/show_plan.dart';
import 'package:kids_tv/data/schedule/schedule_repository.dart';

void main() {
  // 用独立测试容器名，避免污染真实 kids_tv 容器。
  const testBox = 'kids_tv_schedule_test';
  late GetStorage box;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // GetStorage.init() 内部调用 path_provider 的 getApplicationDocumentsDirectory，
    // 测试环境下该 platform channel 未实现，故打桩返回系统临时目录。
    final dir = await Directory.systemTemp.createTemp('kids_tv_schedule_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (MethodCall methodCall) async {
        if (methodCall.method == 'getApplicationDocumentsDirectory') {
          return dir.path;
        }
        return null;
      },
    );
    await GetStorage.init(testBox);
    box = GetStorage(testBox);
    await box.erase();
  });

  tearDown(() async {
    await box.erase();
  });

  group('ScheduleRepository', () {
    test('首次读取返回空默认 ScheduleConfig', () {
      final repo = ScheduleRepository(box);
      final config = repo.getConfig();
      expect(config.ruleSets, isEmpty);
      expect(config.customRanges, isEmpty);
    });

    test('保存后读取往返一致（含 ruleSets Map）', () async {
      final repo = ScheduleRepository(box);
      const original = ScheduleConfig(
        ruleSets: {
          DateType.weekday: ScheduleRuleSet(
            dateType: DateType.weekday,
            dailyLimitMinutes: 45,
            dailyShowPlan: [ShowPlan(showId: 'show_1', episodeCount: 3)],
            adRules: {
              AdBreakType.preroll:
                  AdBreakRule(type: AdBreakType.preroll, enabled: true, count: 2),
            },
          ),
          DateType.weekend: ScheduleRuleSet(
            dateType: DateType.weekend,
            dailyLimitMinutes: 90,
          ),
        },
      );
      await repo.saveConfig(original);
      final loaded = repo.getConfig();
      expect(loaded, original);
      expect(loaded.ruleSets[DateType.weekday]?.dailyLimitMinutes, 45);
      expect(loaded.ruleSets[DateType.weekday]?.adRules[AdBreakType.preroll]?.count, 2);
      expect(loaded.ruleSets[DateType.weekend]?.dailyLimitMinutes, 90);
    });

    test('getRuleSet 未配置返回空默认', () {
      final repo = ScheduleRepository(box);
      final r = repo.getRuleSet(DateType.summerHoliday);
      expect(r.dateType, DateType.summerHoliday);
      expect(r.dailyShowPlan, isEmpty);
    });

    test('getRuleSet 已配置返回存储值', () async {
      final repo = ScheduleRepository(box);
      const config = ScheduleConfig(
        ruleSets: {
          DateType.weekday: ScheduleRuleSet(
            dateType: DateType.weekday,
            dailyLimitMinutes: 30,
          ),
        },
      );
      await repo.saveConfig(config);
      expect(repo.getRuleSet(DateType.weekday).dailyLimitMinutes, 30);
    });
  });
}
