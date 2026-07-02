import 'package:freezed_annotation/freezed_annotation.dart';

import 'schedule_mode.dart';

part 'show_plan.freezed.dart';
part 'show_plan.g.dart';

/// 单个节目的今日播放计划。
///
/// showId + episodeCount 表达"播什么、几集"（daily 模式只需这两项）；
/// mode + startMinutes/endMinutes 表达"何时播"（strict/hybrid 用）。
@freezed
abstract class ShowPlan with _$ShowPlan {
  const factory ShowPlan({
    required String showId,
    required int episodeCount, // 今天播几集
    @Default(<String>[]) List<String> episodeIds, // 可选：指定具体集；空=按顺序取
    @Default(ScheduleMode.daily) ScheduleMode mode, // 该节目的排播模式
    @Default(0) int startMinutes, // strict/hybrid 用：当天 0 点起的分钟数（1080=18:00）
    @Default(0) int endMinutes, // hybrid 用：0 表示无结束时间
  }) = _ShowPlan;

  factory ShowPlan.fromJson(Map<String, dynamic> json) =>
      _$ShowPlanFromJson(json);
}
