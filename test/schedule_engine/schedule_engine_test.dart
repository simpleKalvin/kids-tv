import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/holiday_templates.dart';
import 'package:kids_tv/data/models/schedule_config.dart';
import 'package:kids_tv/data/models/schedule_rule_set.dart';
import 'package:kids_tv/data/schedule/date_type_classifier.dart';
import 'package:kids_tv/data/schedule/schedule_resolver.dart';
import 'package:kids_tv/features/schedule/schedule_engine.dart';

void main() {
  /// 构造含暑假模板 + weekday/summerHoliday 规则的引擎。
  ScheduleEngine buildEngine() {
    const classifier = DefaultDateTypeClassifier(
      customRanges: [],
      holidayTemplates: HolidayTemplates(
        templates: [
          HolidayTemplate(
            type: DateType.summerHoliday,
            name: '暑假',
            kind: RecurrenceKind.annualRange,
            start: '07-01',
            end: '08-31',
          ),
        ],
      ),
    );
    const config = ScheduleConfig(
      ruleSets: {
        DateType.weekday: ScheduleRuleSet(
          dateType: DateType.weekday,
          dailyLimitMinutes: 30,
        ),
        DateType.summerHoliday: ScheduleRuleSet(
          dateType: DateType.summerHoliday,
          dailyLimitMinutes: 120,
        ),
      },
    );
    return const ScheduleEngine(
      classifier: classifier,
      resolver: ScheduleResolver(config),
    );
  }

  group('ScheduleEngine', () {
    test('typeOf 暑假日期返回 summerHoliday', () {
      final engine = buildEngine();
      expect(engine.typeOf(DateTime(2026, 7, 20)), DateType.summerHoliday);
    });

    test('ruleFor 暑假日期返回暑假规则集（dailyLimit=120）', () {
      final engine = buildEngine();
      final rule = engine.ruleFor(DateTime(2026, 7, 20));
      expect(rule.dateType, DateType.summerHoliday);
      expect(rule.dailyLimitMinutes, 120);
    });

    test('ruleFor 普通工作日返回 weekday 规则集（dailyLimit=30）', () {
      final engine = buildEngine();
      // 2026-09-16 周三，非假期
      final rule = engine.ruleFor(DateTime(2026, 9, 16));
      expect(rule.dateType, DateType.weekday);
      expect(rule.dailyLimitMinutes, 30);
    });

    test('ruleFor 未配置的 DateType 返回空默认', () {
      final engine = buildEngine();
      // 2026-09-19 周六，非假期 → weekend（未配置规则集）
      final rule = engine.ruleFor(DateTime(2026, 9, 19));
      expect(rule.dateType, DateType.weekend);
      expect(rule.dailyShowPlan, isEmpty);
      expect(rule.dailyLimitMinutes, 0);
    });
  });
}
