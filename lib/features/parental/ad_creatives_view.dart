import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../data/models/ad_creative.dart';
import '../../shared/widgets/empty_state.dart';
import 'parental_controller.dart';
import 'widgets/delete_confirm_dialog.dart';

/// 广告素材管理页。
class AdCreativesView extends StatelessWidget {
  const AdCreativesView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ParentalController>();
    return Scaffold(
      appBar: AppBar(title: const Text('广告素材')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditor(context, controller),
        child: const Icon(Icons.add),
      ),
      body: Obx(() => controller.creatives.isEmpty
          ? EmptyState(
              icon: Icons.movie_outlined,
              title: '暂无素材',
              subtitle: '点右下角 + 添加广告素材',
              actionLabel: '添加',
              onAction: () => _showEditor(context, controller),
            )
          : ListView.builder(
              itemCount: controller.creatives.length,
              itemBuilder: (_, i) {
                final c = controller.creatives[i];
                return ListTile(
                  leading: const Icon(Icons.movie),
                  title: Text(c.title),
                  subtitle: Text('${c.id} · ${c.assetPath}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: c.enabled,
                        onChanged: (v) => controller.updateCreative(c.copyWith(enabled: v)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _confirmDelete(context, controller, c),
                      ),
                    ],
                  ),
                  onTap: () => _showEditor(context, controller, existing: c),
                )
                    .animate()
                    .fadeIn(duration: 200.ms)
                    .slideY(begin: 0.1);
              },
            )),
    );
  }

  Future<void> _showEditor(BuildContext context, ParentalController controller, {AdCreative? existing}) async {
    // 简易表单：id/title/assetPath 三个 TextField
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final assetCtrl = TextEditingController(text: existing?.assetPath ?? '');
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<AdCreative>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(existing == null ? '新增素材' : '编辑素材'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(controller: titleCtrl, decoration: const InputDecoration(labelText: '标题'), validator: (v) => (v == null || v.isEmpty) ? '必填' : null),
              TextFormField(controller: assetCtrl, decoration: const InputDecoration(labelText: 'assetPath（如 assets/ads/x.mp4）'), validator: (v) => (v == null || v.isEmpty) ? '必填' : null),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('取消')),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Get.back(result: existing != null
                    ? existing.copyWith(title: titleCtrl.text, assetPath: assetCtrl.text)
                    : AdCreative(
                        id: 'ad_${DateTime.now().millisecondsSinceEpoch}',
                        title: titleCtrl.text,
                        assetPath: assetCtrl.text,
                      ));
              }
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
    if (result == null) return;
    if (existing == null) {
      await controller.addCreative(result);
    } else {
      await controller.updateCreative(result);
    }
  }

  Future<void> _confirmDelete(BuildContext context, ParentalController controller, AdCreative c) async {
    final ok = await showDeleteConfirmDialog(
      context,
      title: '删除素材',
      content: '确定删除「${c.title}」？该素材若被广告集合引用将被阻断。',
    );
    if (ok != true) return;
    final deleted = await controller.removeCreative(c.id);
    if (!deleted) Get.snackbar('阻断', '该素材被广告集合引用，无法删除');
  }
}
