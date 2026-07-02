import '../../data/models/date_type.dart';
import '../../data/models/schedule_rule_set.dart';
import '../../data/schedule/date_type_classifier.dart';
import '../../data/schedule/schedule_resolver.dart';

/// 排播判定门面：组合 [DateTypeClassifier] + [ScheduleResolver]，
/// 提供"给定日期 → 今日规则集"的一站式入口。
///
/// 未来 [ScheduleController]（首页）调 `ruleFor(DateTime.now())` 取今日规则。
class ScheduleEngine {
  /// 构造。
  const ScheduleEngine({
    required this.classifier,
    required this.resolver,
  });

  /// 日期类型判定器。
  final DateTypeClassifier classifier;

  /// 规则集解析器。
  final ScheduleResolver resolver;

  /// 判定 [date] 的日期类型。
  DateType typeOf(DateTime date) => classifier.classify(date);

  /// 判定 [date] 的日期类型并返回对应规则集。
  ScheduleRuleSet ruleFor(DateTime date) => resolver.resolve(typeOf(date));
}
