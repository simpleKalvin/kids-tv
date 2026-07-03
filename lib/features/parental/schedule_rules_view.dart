import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/date_type.dart';
import 'widgets/rule_set_editor.dart';

/// 排播规则管理页：列出 6 个 DateType，点击编辑对应规则集。
class ScheduleRulesView extends StatelessWidget {
  const ScheduleRulesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('排播规则')),
      body: ListView(
        children: DateType.values.map((t) {
          const labels = {
            DateType.weekday: '工作日',
            DateType.weekend: '周末',
            DateType.summerHoliday: '暑假',
            DateType.winterHoliday: '寒假',
            DateType.publicHoliday: '法定假日',
            DateType.customRange: '自定义范围',
          };
          return ListTile(
            leading: const Icon(Icons.schedule),
            title: Text(labels[t] ?? t.name),
            onTap: () => Get.to(() => RuleSetEditor(dateType: t)),
          );
        }).toList(),
      ),
    );
  }
}
