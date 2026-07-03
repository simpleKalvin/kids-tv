import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:kids_tv/data/ad/get_storage_ad_repository.dart';
import 'package:kids_tv/data/models/ad_break_type.dart';
import 'package:kids_tv/data/models/ad_creative.dart';
import 'package:kids_tv/data/models/ad_collection.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/holiday_templates.dart';
import 'package:kids_tv/data/models/schedule_rule_set.dart';
import 'package:kids_tv/data/schedule/schedule_repository.dart';
import 'package:kids_tv/features/parental/parental_controller.dart';
import 'package:kids_tv/shared/services/parental_service.dart';

void main() {
  const testBox = 'kids_tv_pc_test';
  late GetStorage box;
  late ParentalController controller;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async {
      final dir = await Directory.systemTemp.createTemp('gs_pc_test_');
      return dir.path;
    });
    await GetStorage.init(testBox);
    box = GetStorage(testBox);
    await box.erase();
    controller = ParentalController(
      parentalService: ParentalService(box),
      adRepository: GetStorageAdRepository(box),
      scheduleRepository: ScheduleRepository(box),
    );
  });

  group('PIN', () {
    test('错误 PIN 不解锁', () async {
      expect(await controller.unlock('9999'), false);
      expect(controller.unlocked.value, false);
    });

    test('默认 PIN 0000 解锁并 reload', () async {
      expect(await controller.unlock('0000'), true);
      expect(controller.unlocked.value, true);
    });
  });

  group('广告素材 CRUD（真实 GetStorage 容器）', () {
    test('addCreative 后 creatives 含该素材', () async {
      await controller.unlock('0000');
      const c = AdCreative(id: 'ad1', title: 'A1', assetPath: 'ad/a1.mp4');
      await controller.addCreative(c);
      expect(controller.creatives.any((e) => e.id == 'ad1'), true);
    });

    test('removeCreative 被集合引用时阻断', () async {
      await controller.unlock('0000');
      await controller.addCreative(const AdCreative(id: 'ad1', title: 'A1', assetPath: 'p'));
      await controller.saveCollection(const AdCollection(id: 'col1', name: 'C', creativeIds: ['ad1']));
      expect(await controller.removeCreative('ad1'), false); // 被引用阻断
      expect(controller.creatives.any((e) => e.id == 'ad1'), true);
    });

    test('removeCreative 无引用时删除成功', () async {
      await controller.unlock('0000');
      await controller.addCreative(const AdCreative(id: 'ad2', title: 'A2', assetPath: 'p'));
      expect(await controller.removeCreative('ad2'), true);
      expect(controller.creatives.any((e) => e.id == 'ad2'), false);
    });
  });

  group('规则集', () {
    test('saveRuleSet 后 getRuleSet 返回该规则', () async {
      const rule = ScheduleRuleSet(dateType: DateType.weekday, dailyLimitMinutes: 45);
      await controller.saveRuleSet(DateType.weekday, rule);
      expect(controller.getRuleSet(DateType.weekday).dailyLimitMinutes, 45);
    });

    test('removeCollection 被 ruleSet 引用时阻断', () async {
      await controller.unlock('0000');
      await controller.saveCollection(const AdCollection(id: 'col1', name: 'C'));
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {AdBreakType.preroll: AdBreakRule(type: AdBreakType.preroll, enabled: true, collectionId: 'col1')},
      );
      await controller.saveRuleSet(DateType.weekday, rule);
      expect(await controller.removeCollection('col1'), false); // 被引用阻断
      expect(controller.collections.any((c) => c.id == 'col1'), true); // 未删除
    });
  });

  group('假期模板', () {
    test('enableTemplate 后 scheduleConfig 含该模板', () async {
      const t = HolidayTemplate(
        type: DateType.summerHoliday, name: '暑假',
        kind: RecurrenceKind.annualRange, start: '07-01', end: '08-31',
      );
      await controller.enableTemplate(t);
      expect(controller.scheduleConfig.value.holidayTemplates.templates.any((e) => e.type == DateType.summerHoliday), true);
    });

    test('disableTemplate 后不含该类型', () async {
      const t = HolidayTemplate(
        type: DateType.winterHoliday, name: '寒假',
        kind: RecurrenceKind.annualRange, start: '01-20', end: '02-28',
      );
      await controller.enableTemplate(t);
      await controller.disableTemplate(DateType.winterHoliday);
      expect(controller.scheduleConfig.value.holidayTemplates.templates.any((e) => e.type == DateType.winterHoliday), false);
    });
  });
}
