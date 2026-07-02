import 'package:freezed_annotation/freezed_annotation.dart';

part 'ad_break_type.freezed.dart';
part 'ad_break_type.g.dart';

/// 广告插入点。
enum AdBreakType {
  preroll, // 片头：开播前
  midroll, // 片中：按 intervalMinutes 或 progressPercent 触发
  interroll, // 集间：两集之间
  postroll, // 片尾循环：计划集数播完后循环
}

/// 某插入点的广告规则（挂在 ScheduleRuleSet.adRules 里）。
///
/// 循环控制（loopEnabled）对所有 4 个插入点通用。
/// 编排逻辑（AdBreakPlanner）在 Phase 2 实现，本期只建数据模型。
@freezed
abstract class AdBreakRule with _$AdBreakRule {
  const factory AdBreakRule({
    required AdBreakType type,
    @Default(false) bool enabled,
    String? collectionId, // enabled=true 时必填，引用 AdCollection（Phase 2）
    @Default(1) int count, // 每轮插几条
    @Default(0) int intervalMinutes, // 片中：每 N 分钟触发一次
    @Default(0) int progressPercent, // 片中：到 X% 触发
    @Default(false) bool loopEnabled, // 是否循环
    @Default(0) int loopIntervalMinutes, // 循环时每轮间隔（分钟）
  }) = _AdBreakRule;

  factory AdBreakRule.fromJson(Map<String, dynamic> json) =>
      _$AdBreakRuleFromJson(json);
}
