import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/models/ad_break_type.dart';
import 'package:kids_tv/data/models/date_range.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/holiday_templates.dart';
import 'package:kids_tv/data/models/schedule_config.dart';
import 'package:kids_tv/data/models/schedule_mode.dart';
import 'package:kids_tv/data/models/schedule_rule_set.dart';
import 'package:kids_tv/data/models/show_plan.dart';

void main() {
  group('AdBreakRule', () {
    test('fromJson 解析正确', () {
      final json = {
        'type': 'midroll',
        'enabled': true,
        'collectionId': 'col_1',
        'count': 2,
        'intervalMinutes': 10,
        'progressPercent': 0,
        'loopEnabled': false,
        'loopIntervalMinutes': 0,
      };
      final r = AdBreakRule.fromJson(json);
      expect(r.type, AdBreakType.midroll);
      expect(r.enabled, true);
      expect(r.count, 2);
      expect(r.intervalMinutes, 10);
    });

    test('toJson 往返一致', () {
      const r = AdBreakRule(type: AdBreakType.preroll, enabled: true, count: 3);
      final rt = AdBreakRule.fromJson(r.toJson());
      expect(rt, r);
    });
  });

  group('ShowPlan', () {
    test('默认 mode 为 daily', () {
      const p = ShowPlan(showId: 'show_1', episodeCount: 2);
      expect(p.mode, ScheduleMode.daily);
      expect(p.episodeIds, isEmpty);
      expect(p.startMinutes, 0);
    });

    test('strict 模式带时段往返一致', () {
      const p = ShowPlan(
        showId: 'show_1',
        episodeCount: 1,
        mode: ScheduleMode.strict,
        startMinutes: 1080,
      );
      final rt = ShowPlan.fromJson(p.toJson());
      expect(rt, p);
      expect(rt.mode, ScheduleMode.strict);
      expect(rt.startMinutes, 1080);
    });
  });

  group('ScheduleRuleSet', () {
    test('含 adRules 的 Map 往返一致', () {
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        dailyLimitMinutes: 30,
        adRules: {
          AdBreakType.preroll: AdBreakRule(type: AdBreakType.preroll, count: 1),
          AdBreakType.interroll:
              AdBreakRule(type: AdBreakType.interroll, count: 2),
        },
        dailyShowPlan: [ShowPlan(showId: 'show_1', episodeCount: 3)],
      );
      final rt = ScheduleRuleSet.fromJson(rule.toJson());
      expect(rt, rule);
      expect(rt.adRules.length, 2);
      expect(rt.adRules[AdBreakType.preroll]?.count, 1);
    });
  });

  group('HolidayTemplates', () {
    test('解析 annualRange 与 fixedDates', () {
      final json = {
        'templates': [
          {
            'type': 'summerHoliday',
            'name': '暑假',
            'kind': 'annualRange',
            'start': '07-01',
            'end': '08-31',
          },
          {
            'type': 'publicHoliday',
            'name': '法定节假日',
            'kind': 'fixedDates',
            'dates': ['2026-01-01', '2026-05-01'],
          },
        ],
      };
      final t = HolidayTemplates.fromJson(json);
      expect(t.templates.length, 2);
      expect(t.templates[0].type, DateType.summerHoliday);
      expect(t.templates[0].start, '07-01');
      expect(t.templates[1].dates, ['2026-01-01', '2026-05-01']);
    });
  });

  group('ScheduleConfig', () {
    test('默认值正确', () {
      const c = ScheduleConfig();
      expect(c.ruleSets, isEmpty);
      expect(c.customRanges, isEmpty);
      expect(c.holidayTemplates.templates, isEmpty);
    });

    test('含 ruleSets 的 Map 往返一致', () {
      const c = ScheduleConfig(
        ruleSets: {
          DateType.weekday: ScheduleRuleSet(
            dateType: DateType.weekday,
            dailyLimitMinutes: 30,
          ),
        },
      );
      final rt = ScheduleConfig.fromJson(c.toJson());
      expect(rt, c);
      expect(rt.ruleSets[DateType.weekday]?.dailyLimitMinutes, 30);
    });
  });

  group('DateRange', () {
    test('toJson/fromJson 往返一致', () {
      final r = DateRange(
        start: DateTime(2026, 7, 1),
        end: DateTime(2026, 8, 31),
      );
      final rt = DateRange.fromJson(r.toJson());
      expect(rt, r);
    });
  });
}
