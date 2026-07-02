import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/holiday_templates.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('holiday_templates.json 能加载并解析为 HolidayTemplates', () async {
    final raw =
        await rootBundle.loadString('assets/content/holiday_templates.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final templates = HolidayTemplates.fromJson(decoded);

    expect(templates.templates, isNotEmpty);

    // 暑假模板存在且是 annualRange
    final summer = templates.templates.firstWhere(
      (t) => t.type == DateType.summerHoliday,
    );
    expect(summer.kind, RecurrenceKind.annualRange);
    expect(summer.start, '07-01');
    expect(summer.end, '08-31');

    // 至少有一个法定假日模板
    final hasPublic = templates.templates.any(
      (t) => t.type == DateType.publicHoliday,
    );
    expect(hasPublic, true);
  });
}
