import 'package:freezed_annotation/freezed_annotation.dart';

import 'date_range.dart';
import 'date_type.dart';
import 'holiday_templates.dart';
import 'schedule_rule_set.dart';

part 'schedule_config.freezed.dart';
part 'schedule_config.g.dart';

/// 全局排播配置：按日期类型分组。
///
/// 取代原架构 spec 的平铺 `List<ScheduleSlot>`。
/// DateTypeClassifier 判定今天属哪种 DateType → 从 ruleSets 取对应规则集。
@freezed
abstract class ScheduleConfig with _$ScheduleConfig {
  const factory ScheduleConfig({
    @Default(<DateType, ScheduleRuleSet>{})
    Map<DateType, ScheduleRuleSet> ruleSets, // 按 DateType 索引
    @Default(HolidayTemplates()) HolidayTemplates holidayTemplates,
    @Default(<DateRange>[]) List<DateRange> customRanges, // 家长自定义范围（优先级最高）
  }) = _ScheduleConfig;

  factory ScheduleConfig.fromJson(Map<String, dynamic> json) =>
      _$ScheduleConfigFromJson(json);
}
