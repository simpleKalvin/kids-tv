import '../models/date_range.dart';
import '../models/date_type.dart';
import '../models/holiday_templates.dart';

/// 判定日期属于哪种 [DateType]。纯函数，无 Flutter 依赖。
///
/// 新增日期类型 = 扩展 [DateType] 枚举 + 在实现里加判定分支（OCP）。
abstract class DateTypeClassifier {
  /// 判定 [date] 属于哪种日期类型。
  DateType classify(DateTime date);
}

/// 默认实现：按优先级链式判定。
///
/// 优先级（高→低）：
/// 1. customRange（家长自定义范围）
/// 2. publicHoliday（法定节假日具体日期——聚合所有同类型模板的日期）
/// 3. summerHoliday / winterHoliday（annualRange 月日范围——遍历所有同类型模板，首个命中胜出）
/// 4. weekend（周六/周日）
/// 5. weekday（默认）
class DefaultDateTypeClassifier implements DateTypeClassifier {
  /// 构造。
  const DefaultDateTypeClassifier({
    required this.customRanges,
    required this.holidayTemplates,
  });

  /// 家长自定义日期范围（优先级最高）。
  final List<DateRange> customRanges;

  /// 内置 + 家长微调后的假期模板。
  final HolidayTemplates holidayTemplates;

  @override
  DateType classify(DateTime date) {
    // 1. customRange（按具体日期匹配，含首尾）
    for (final r in customRanges) {
      if (!_dateOnly(date).isBefore(_dateOnly(r.start)) &&
          !_dateOnly(date).isAfter(_dateOnly(r.end))) {
        return DateType.customRange;
      }
    }

    // 2. publicHoliday（fixedDates：聚合所有同类型模板的具体 yyyy-MM-dd）
    //    种子含 7 个 publicHoliday 模板（元旦/春节/清明/.../国庆），
    //    必须聚合而非取最后一个，否则 6/7 法定假日会漏判。
    final ymd = _ymd(date);
    for (final t in holidayTemplates.templates) {
      if (t.type == DateType.publicHoliday &&
          t.kind == RecurrenceKind.fixedDates &&
          t.dates.contains(ymd)) {
        return DateType.publicHoliday;
      }
    }

    // 3. annualRange（寒暑假：MM-DD 范围，每年重复）
    //    遍历所有同类型模板，首个命中即返回（支持同类型多段范围）。
    for (final type in const [DateType.summerHoliday, DateType.winterHoliday]) {
      for (final t in holidayTemplates.templates) {
        if (t.type == type &&
            t.kind == RecurrenceKind.annualRange &&
            t.start != null &&
            t.end != null &&
            _isInAnnualRange(date, t.start!, t.end!)) {
          return type;
        }
      }
    }

    // 4. weekend / 5. weekday
    final w = date.weekday; // DateTime.monday=1 ... sunday=7
    return (w == DateTime.saturday || w == DateTime.sunday)
        ? DateType.weekend
        : DateType.weekday;
  }

  /// 把日期截断到 0 点，便于范围比较。
  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// 格式化为 yyyy-MM-dd。
  String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// 判定 date 的 MM-DD 是否落在 [start, end]（含首尾，支持跨年）。
  ///
  /// start/end 格式 "MM-DD"。跨年场景（如 12-01~01-31）需特殊处理。
  bool _isInAnnualRange(DateTime date, String start, String end) {
    final cur = _md(date); // "MM-DD"
    final s = _normalizeMd(start);
    final e = _normalizeMd(end);
    if (s.compareTo(e) <= 0) {
      // 不跨年：start <= cur <= end
      return cur.compareTo(s) >= 0 && cur.compareTo(e) <= 0;
    }
    // 跨年：cur >= start 或 cur <= end
    return cur.compareTo(s) >= 0 || cur.compareTo(e) <= 0;
  }

  /// 格式化为 MM-DD（补零）。
  String _md(DateTime d) =>
      '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// 规范化 MM-DD（补零），容忍输入 "7-1"。
  String _normalizeMd(String md) {
    final parts = md.split('-');
    if (parts.length != 2) return md;
    final m = parts[0].padLeft(2, '0');
    final d = parts[1].padLeft(2, '0');
    return '$m-$d';
  }
}
