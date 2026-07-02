/// 日期类型。家长面对的"可命名概念"，而非具体日期。
///
/// 新增类型（如节日特播）= 扩展此枚举 + 对应 Classifier 判定分支。
enum DateType {
  weekday, // 工作日（周一至周五）
  weekend, // 周末（周六、周日）
  summerHoliday, // 暑假
  winterHoliday, // 寒假
  publicHoliday, // 法定节假日（内置表，需维护具体日期）
  customRange, // 家长自定义日期范围
}

/// 规律类型——决定 DateTypeClassifier 如何判定命中。
enum RecurrenceKind {
  weekdayRule, // 看 weekday：weekday / weekend
  annualRange, // 看 MM-DD：summerHoliday / winterHoliday
  fixedDates, // 看具体 yyyy-MM-dd：publicHoliday
  fixedRange, // 看具体日期范围：customRange
}
