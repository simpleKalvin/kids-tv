import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:get/get.dart';

import '../../data/models/date_type.dart';
import '../../data/models/holiday_templates.dart';
import 'parental_controller.dart';

/// 假期模板管理页：显示内置模板（assets/content/holiday_templates.json），
/// 启用/禁用开关（调 controller enable/disable）。
class HolidayTemplatesView extends StatefulWidget {
  const HolidayTemplatesView({super.key});

  @override
  State<HolidayTemplatesView> createState() => _HolidayTemplatesViewState();
}

class _HolidayTemplatesViewState extends State<HolidayTemplatesView> {
  List<HolidayTemplate> _builtin = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadBuiltin();
  }

  Future<void> _loadBuiltin() async {
    final raw = await rootBundle
        .loadString('assets/content/holiday_templates.json');
    final t = HolidayTemplates.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    setState(() {
      _builtin = t.templates;
      _loaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ParentalController>();
    return Scaffold(
      appBar: AppBar(title: const Text('假期模板')),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : Obx(() {
              final enabled =
                  controller.scheduleConfig.value.holidayTemplates.templates;
              return ListView(
                children: _builtin.map((t) {
                  final isEnabled = enabled.any((e) => e.type == t.type);
                  return ListTile(
                    title: Text(t.name),
                    subtitle: Text(_desc(t)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isEnabled)
                          IconButton(
                            icon: const Icon(Icons.edit_calendar),
                            tooltip: '编辑日期',
                            onPressed: () => _editDates(t),
                          ),
                        Switch(
                          value: isEnabled,
                          onChanged: (v) async {
                            if (v) {
                              await controller.enableTemplate(t);
                            } else {
                              await controller.disableTemplate(t.type);
                            }
                          },
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            }),
    );
  }

  Future<void> _editDates(HolidayTemplate t) async {
    if (t.kind == RecurrenceKind.annualRange) {
      await _editAnnualRange(t);
    } else if (t.kind == RecurrenceKind.fixedDates) {
      await _editFixedDates(t);
    }
  }

  Future<void> _editAnnualRange(HolidayTemplate t) async {
    final startCtrl = TextEditingController(text: t.start ?? '');
    final endCtrl = TextEditingController(text: t.end ?? '');
    final updated = await showDialog<HolidayTemplate>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('编辑 ${t.name} 日期'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: startCtrl,
              decoration: const InputDecoration(labelText: '开始（MM-DD，如 07-01）'),
            ),
            TextFormField(
              controller: endCtrl,
              decoration: const InputDecoration(labelText: '结束（MM-DD，如 08-31）'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('取消')),
          ElevatedButton(
            onPressed: () =>
                Get.back(result: t.copyWith(start: startCtrl.text, end: endCtrl.text)),
            child: const Text('保存'),
          ),
        ],
      ),
    );
    if (updated == null) return;
    await Get.find<ParentalController>().updateTemplate(updated);
  }

  Future<void> _editFixedDates(HolidayTemplate t) async {
    final datesCtrl = TextEditingController(text: t.dates.join('\n'));
    final updatedDates = await showDialog<List<String>>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('编辑 ${t.name} 日期'),
        content: SizedBox(
          width: double.maxFinite,
          child: TextFormField(
            controller: datesCtrl,
            maxLines: 8,
            decoration: const InputDecoration(
              labelText: '每行一个日期（yyyy-MM-dd）',
              alignLabelWithHint: true,
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('取消')),
          ElevatedButton(
            onPressed: () => Get.back(
              result: datesCtrl.text
                  .split('\n')
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty)
                  .toList(),
            ),
            child: const Text('保存'),
          ),
        ],
      ),
    );
    if (updatedDates == null) return;
    await Get.find<ParentalController>().updateTemplate(t.copyWith(dates: updatedDates));
  }

  String _desc(HolidayTemplate t) {
    if (t.kind == RecurrenceKind.annualRange) {
      return '每年 ${t.start} ~ ${t.end}';
    }
    if (t.kind == RecurrenceKind.fixedDates) {
      return '${t.dates.length} 天：${t.dates.first} 等';
    }
    return t.type.name;
  }
}
