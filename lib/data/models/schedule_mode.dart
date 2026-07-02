/// 排播模式（沿用初始架构 spec §2.1）。
///
/// - strict：到指定时间才能看对应集
/// - daily：今日计划 N 集，何时看由孩子决定
/// - hybrid：有建议时段，时段内可随时开始/暂停/回看
enum ScheduleMode { strict, daily, hybrid }
