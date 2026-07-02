import 'package:freezed_annotation/freezed_annotation.dart';

import 'ad_break_type.dart';
import 'date_type.dart';
import 'show_plan.dart';

part 'schedule_rule_set.freezed.dart';
part 'schedule_rule_set.g.dart';

/// 某日期类型的完整排播规则。三维度全部挂在此：
/// ① 今日播什么（dailyShowPlan）
/// ② 每日总时长上限（dailyLimitMinutes）
/// ③ 广告规则（adRules，按插入点索引）
@freezed
abstract class ScheduleRuleSet with _$ScheduleRuleSet {
  const factory ScheduleRuleSet({
    required DateType dateType,
    @Default(<ShowPlan>[]) List<ShowPlan> dailyShowPlan,
    @Default(0) int dailyLimitMinutes, // 0=不限
    @Default(<AdBreakType, AdBreakRule>{}) Map<AdBreakType, AdBreakRule> adRules,
  }) = _ScheduleRuleSet;

  factory ScheduleRuleSet.fromJson(Map<String, dynamic> json) =>
      _$ScheduleRuleSetFromJson(json);
}
