import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'parental_controller.dart';
import 'widgets/pin_pad.dart';

import 'ad_creatives_view.dart';
import 'ad_collections_view.dart';
import 'schedule_rules_view.dart';
import 'holiday_templates_view.dart';

/// 家长区视图：未解锁显示 PIN 键盘，解锁后显示 4 个管理入口卡片。
class ParentalView extends StatelessWidget {
  const ParentalView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ParentalController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('家长中心'),
        actions: [
          Obx(() => controller.unlocked.value
              ? TextButton(
                  onPressed: () {
                    controller.lock();
                    Get.back();
                  },
                  child: const Text('锁定',
                      style: TextStyle(color: Colors.white)),
                )
              : const SizedBox.shrink()),
        ],
      ),
      body: Obx(() => controller.unlocked.value
          ? _managementGrid(context)
          : _pinGate(controller)),
    );
  }

  Widget _pinGate(ParentalController controller) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, size: 64),
            const SizedBox(height: 16),
            const Text('请输入 PIN', style: TextStyle(fontSize: 22)),
            const SizedBox(height: 24),
            PinPad(onComplete: (pin) async {
              final ok = await controller.unlock(pin);
              if (!ok) Get.snackbar('错误', 'PIN 不正确');
            }),
          ],
        ),
      );

  Widget _managementGrid(BuildContext context) => GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        childAspectRatio: 1.4,
        children: [
          _entryCard(context, icon: Icons.movie, label: '广告素材', target: const AdCreativesView()),
          _entryCard(context, icon: Icons.folder, label: '广告集合', target: const AdCollectionsView()),
          _entryCard(context, icon: Icons.schedule, label: '排播规则', target: const ScheduleRulesView()),
          _entryCard(context, icon: Icons.event, label: '假期模板', target: const HolidayTemplatesView()),
        ],
      );

  /// 管理入口卡片：点击进入对应管理视图。
  Widget _entryCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Widget target,
  }) =>
      Card(
        child: InkWell(
          onTap: () => Get.to(() => target),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              Text(label,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
}
