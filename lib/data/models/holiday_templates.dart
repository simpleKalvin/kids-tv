import 'package:freezed_annotation/freezed_annotation.dart';

import 'date_type.dart';

part 'holiday_templates.freezed.dart';
part 'holiday_templates.g.dart';

/// 单个假期模板定义。
///
/// - annualRange：start/end 用 "MM-DD"（每年重复，如暑假 07-01~08-31）
/// - fixedDates：dates 用完整 "yyyy-MM-dd"（法定假日，每年需维护）
@freezed
abstract class HolidayTemplate with _$HolidayTemplate {
  const factory HolidayTemplate({
    required DateType type,
    required String name,
    required RecurrenceKind kind,
    String? start, // "MM-DD"（annualRange 用）
    String? end, // "MM-DD"（annualRange 用）
    @Default(<String>[]) List<String> dates, // "yyyy-MM-dd" 列表（fixedDates 用）
  }) = _HolidayTemplate;

  factory HolidayTemplate.fromJson(Map<String, dynamic> json) =>
      _$HolidayTemplateFromJson(json);
}

/// 全部假期模板集合（内置 + 家长微调覆盖）。
@freezed
abstract class HolidayTemplates with _$HolidayTemplates {
  const factory HolidayTemplates({
    @Default(<HolidayTemplate>[]) List<HolidayTemplate> templates,
  }) = _HolidayTemplates;

  factory HolidayTemplates.fromJson(Map<String, dynamic> json) =>
      _$HolidayTemplatesFromJson(json);
}
