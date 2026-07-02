import 'package:freezed_annotation/freezed_annotation.dart';

part 'date_range.freezed.dart';
part 'date_range.g.dart';

/// 日期范围（含首尾当天）。
///
/// - annualRange 场景：start/end 仅用 MM-DD，年份忽略（存每年重复范围）。
/// - fixedRange 场景：start/end 为完整 yyyy-MM-dd。
@freezed
abstract class DateRange with _$DateRange {
  const factory DateRange({
    required DateTime start,
    required DateTime end,
  }) = _DateRange;

  factory DateRange.fromJson(Map<String, dynamic> json) =>
      _$DateRangeFromJson(json);
}
