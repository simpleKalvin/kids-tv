import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/models/date_range.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/holiday_templates.dart';
import 'package:kids_tv/data/schedule/date_type_classifier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// 构造默认分类器（暑假 07-01~08-31，寒假 01-20~02-28，法定假日含 2026-01-01）。
  DefaultDateTypeClassifier buildClassifier({
    List<DateRange> customRanges = const [],
    List<HolidayTemplate> templates = const [],
  }) {
    final defaultTemplates = [
      const HolidayTemplate(
        type: DateType.summerHoliday,
        name: '暑假',
        kind: RecurrenceKind.annualRange,
        start: '07-01',
        end: '08-31',
      ),
      const HolidayTemplate(
        type: DateType.winterHoliday,
        name: '寒假',
        kind: RecurrenceKind.annualRange,
        start: '01-20',
        end: '02-28',
      ),
      const HolidayTemplate(
        type: DateType.publicHoliday,
        name: '法定节假日',
        kind: RecurrenceKind.fixedDates,
        dates: ['2026-01-01', '2026-05-01', '2026-10-01'],
      ),
    ];
    return DefaultDateTypeClassifier(
      customRanges: customRanges,
      holidayTemplates: HolidayTemplates(templates: [...defaultTemplates, ...templates]),
    );
  }

  group('DefaultDateTypeClassifier', () {
    test('暑假范围外的周三判定为 weekday', () {
      final c = buildClassifier();
      // 2026-05-13 周三，不在任何假期范围
      expect(c.classify(DateTime(2026, 5, 13)), DateType.weekday);
    });

    test('周六判定为 weekend', () {
      final c = buildClassifier();
      // 2026-09-19 周六，不在任何假期范围
      expect(c.classify(DateTime(2026, 9, 19)), DateType.weekend);
    });

    test('暑假范围内的周三判定为 summerHoliday（优先级高于 weekday）', () {
      final c = buildClassifier();
      // 2026-07-15 周三，在 07-01~08-31 内
      expect(c.classify(DateTime(2026, 7, 15)), DateType.summerHoliday);
    });

    test('暑假结束次周一判定为 weekday', () {
      final c = buildClassifier();
      // 2026-09-07 周一，暑假已结束
      expect(c.classify(DateTime(2026, 9, 7)), DateType.weekday);
    });

    test('寒假范围内判定为 winterHoliday', () {
      final c = buildClassifier();
      // 2026-02-10 在 01-20~02-28 内
      expect(c.classify(DateTime(2026, 2, 10)), DateType.winterHoliday);
    });

    test('法定节假日具体日期判定为 publicHoliday（优先级高于寒暑假）', () {
      final c = buildClassifier();
      // 2026-01-01 元旦
      expect(c.classify(DateTime(2026, 1, 1)), DateType.publicHoliday);
    });

    test('自定义范围优先级最高（覆盖法定假日）', () {
      final c = buildClassifier(
        customRanges: [
          DateRange(start: DateTime(2026, 1, 1), end: DateTime(2026, 1, 3)),
        ],
      );
      // 2026-01-01 既是法定假日又在自定义范围 → customRange 胜出
      expect(c.classify(DateTime(2026, 1, 1)), DateType.customRange);
    });

    test('暑假跨年边界：次年同月日仍命中（annualRange 每年重复）', () {
      final c = buildClassifier();
      expect(c.classify(DateTime(2027, 7, 20)), DateType.summerHoliday);
    });

    test('暑假结束当天仍命中（含首尾）', () {
      final c = buildClassifier();
      expect(c.classify(DateTime(2026, 8, 31)), DateType.summerHoliday);
      expect(c.classify(DateTime(2026, 9, 1)), DateType.weekday);
    });

    test('跨年范围（如 12-20~01-05）首尾与中间均命中，年中不命中', () {
      final c = buildClassifier(
        templates: const [
          HolidayTemplate(
            type: DateType.winterHoliday,
            name: '跨年寒假',
            kind: RecurrenceKind.annualRange,
            start: '12-20',
            end: '01-05',
          ),
        ],
      );
      // 注意：buildClassifier 已含一个 winterHoliday 模板（01-20~02-28），
      // 这里追加一个跨年 winterHoliday（12-20~01-05）。实现遍历所有同类型模板首个命中胜出，
      // 这 4 个测试日期都落在 01-20~02-28 范围外，故只命中跨年模板。
      expect(c.classify(DateTime(2025, 12, 20)), DateType.winterHoliday); // start 边界
      expect(c.classify(DateTime(2025, 12, 25)), DateType.winterHoliday); // 跨年中
      expect(c.classify(DateTime(2026, 1, 5)), DateType.winterHoliday); // end 边界
      expect(c.classify(DateTime(2026, 6, 15)), DateType.weekday); // 范围外
    });

    test('无任何模板时周六仍判为 weekend', () {
      final c = const DefaultDateTypeClassifier(
        customRanges: [],
        holidayTemplates: HolidayTemplates(templates: []),
      );
      expect(c.classify(DateTime(2026, 7, 18)), DateType.weekend);
    });

    // 回归测试：加载真实种子 holiday_templates.json（含 7 个 publicHoliday 模板），
    // 验证聚合修复——修复前 byType 后写覆盖只保留国庆，6/7 法定假日漏判。
    test('种子文件全部 7 个法定假日均判定为 publicHoliday（聚合回归）', () async {
      final raw = await rootBundle
          .loadString('assets/content/holiday_templates.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final templates = HolidayTemplates.fromJson(decoded);
      final c = DefaultDateTypeClassifier(
        customRanges: const [],
        holidayTemplates: templates,
      );

      // 每个法定假日各取一个代表日期（与种子一致）。
      final cases = <String, String>{
        '2026-01-01': '元旦',
        '2026-02-17': '春节',
        '2026-04-05': '清明',
        '2026-05-01': '劳动节',
        '2026-06-19': '端午',
        '2026-09-25': '中秋',
        '2026-10-01': '国庆',
      };
      for (final entry in cases.entries) {
        final parts = entry.key.split('-');
        final date = DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );
        expect(
          c.classify(date),
          DateType.publicHoliday,
          reason: '${entry.value}(${entry.key}) 应判定为 publicHoliday，'
              '而非 weekday/winterHoliday',
        );
      }

      // 关键：春节 2026-02-17 落在寒假范围（01-20~02-28）内，
      // 但 publicHoliday 优先级更高，必须返回 publicHoliday。
      expect(
        c.classify(DateTime(2026, 2, 17)),
        DateType.publicHoliday,
        reason: '春节与寒假重叠，publicHoliday 优先级更高',
      );
    });
  });
}
