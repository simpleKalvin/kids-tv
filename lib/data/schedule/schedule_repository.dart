import 'dart:convert';

import 'package:get_storage/get_storage.dart';

import '../models/date_type.dart';
import '../models/schedule_config.dart';
import '../models/schedule_rule_set.dart';

/// 排播配置仓储：用 GetStorage 持久化 [ScheduleConfig]。
///
/// 唯一读写排播配置的出口。构造接收 [GetStorage] 实例，
/// 便于测试注入独立容器（生产用 `kids_tv` 容器）。
class ScheduleRepository {
  /// 构造。
  ///
  /// [box] 为已初始化的 GetStorage 容器。生产环境传 `GetStorage('kids_tv')`。
  ScheduleRepository(this.box);

  final GetStorage box;

  /// GetStorage 存储键。
  static const String _key = 'schedule_config';

  /// 读取全局配置；无数据返回空默认。
  ScheduleConfig getConfig() {
    final raw = box.read<String>(_key);
    if (raw == null) return const ScheduleConfig();
    return ScheduleConfig.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  /// 保存全局配置（JSON 序列化）。
  Future<void> saveConfig(ScheduleConfig config) async {
    await box.write(_key, jsonEncode(config.toJson()));
  }

  /// 便捷读：取 [type] 的规则集；未配置返回空默认。
  ScheduleRuleSet getRuleSet(DateType type) {
    return getConfig().ruleSets[type] ?? ScheduleRuleSet(dateType: type);
  }
}
