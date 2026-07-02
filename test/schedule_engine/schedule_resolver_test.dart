import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/schedule_config.dart';
import 'package:kids_tv/data/models/schedule_rule_set.dart';
import 'package:kids_tv/data/models/show_plan.dart';
import 'package:kids_tv/data/schedule/schedule_resolver.dart';

void main() {
  group('ScheduleResolver', () {
    test('返回已配置的规则集', () {
      const weekdayRule = ScheduleRuleSet(
        dateType: DateType.weekday,
        dailyLimitMinutes: 30,
        dailyShowPlan: [ShowPlan(showId: 'show_1', episodeCount: 2)],
      );
      const config = ScheduleConfig(
        ruleSets: {DateType.weekday: weekdayRule},
      );
      const resolver = ScheduleResolver(config);
      expect(resolver.resolve(DateType.weekday), weekdayRule);
    });

    test('未配置的类型返回该类型的空默认规则集', () {
      const config = ScheduleConfig(); // 空
      const resolver = ScheduleResolver(config);
      final result = resolver.resolve(DateType.summerHoliday);
      expect(result.dateType, DateType.summerHoliday);
      expect(result.dailyShowPlan, isEmpty);
      expect(result.dailyLimitMinutes, 0);
      expect(result.adRules, isEmpty);
    });

    test('每个 DateType 都能取到默认值（不抛异常）', () {
      const config = ScheduleConfig();
      const resolver = ScheduleResolver(config);
      for (final type in DateType.values) {
        final r = resolver.resolve(type);
        expect(r.dateType, type);
      }
    });
  });
}
