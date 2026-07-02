import '../models/date_type.dart';
import '../models/schedule_config.dart';
import '../models/schedule_rule_set.dart';

/// 按 [DateType] 取今日排播规则集。纯函数，无 Flutter 依赖。
///
/// 给定 [DateType]，从 [ScheduleConfig.ruleSets] 查对应规则集；
/// 未配置则返回该类型的空默认规则集（dailyShowPlan 空、dailyLimitMinutes 0）。
class ScheduleResolver {
  /// 构造。
  const ScheduleResolver(this.config);

  /// 全局排播配置。
  final ScheduleConfig config;

  /// 取 [type] 对应的规则集；未配置返回空默认。
  ScheduleRuleSet resolve(DateType type) {
    return config.ruleSets[type] ?? ScheduleRuleSet(dateType: type);
  }
}
