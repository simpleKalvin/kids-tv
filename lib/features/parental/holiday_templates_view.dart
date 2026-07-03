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
                  return SwitchListTile(
                    title: Text(t.name),
                    subtitle: Text(_desc(t)),
                    value: isEnabled,
                    onChanged: (v) async {
                      if (v) {
                        await controller.enableTemplate(t);
                      } else {
                        await controller.disableTemplate(t.type);
                      }
                    },
                  );
                }).toList(),
              );
            }),
    );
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
