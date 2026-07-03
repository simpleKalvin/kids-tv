import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../data/models/ad_collection.dart';
import '../../shared/widgets/empty_state.dart';
import 'parental_controller.dart';
import 'widgets/delete_confirm_dialog.dart';

/// 广告集合管理页。
class AdCollectionsView extends StatelessWidget {
  const AdCollectionsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ParentalController>();
    return Scaffold(
      appBar: AppBar(title: const Text('广告集合')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditor(context, controller),
        child: const Icon(Icons.add),
      ),
      body: Obx(() => controller.collections.isEmpty
          ? EmptyState(
              icon: Icons.create_new_folder_outlined,
              title: '暂无集合',
              subtitle: '点右下角 + 添加广告集合',
              actionLabel: '添加',
              onAction: () => _showEditor(context, controller),
            )
          : ListView.builder(
              itemCount: controller.collections.length,
              itemBuilder: (_, i) {
                final c = controller.collections[i];
                return ListTile(
                  leading: const Icon(Icons.folder),
                  title: Text(c.name),
                  subtitle: Text('${c.id} · ${c.creativeIds.length} 条素材'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _confirmDelete(context, controller, c),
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

  Future<void> _showEditor(BuildContext context, ParentalController controller, {AdCollection? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    // 多选素材
    final selected = <String>{...(existing?.creativeIds ?? const [])};
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<AdCollection>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(existing == null ? '新增集合' : '编辑集合'),
        content: SizedBox(
          width: double.maxFinite,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(controller: nameCtrl, decoration: const InputDecoration(labelText: '集合名称'), validator: (v) => (v == null || v.isEmpty) ? '必填' : null),
                const SizedBox(height: 12),
                const Text('选择素材：'),
                ...controller.creatives.map((c) => StatefulBuilder(
                      builder: (_, setStat) => CheckboxListTile(
                        value: selected.contains(c.id),
                        title: Text('${c.title} (${c.id})'),
                        onChanged: (v) => setStat(() {
                          if (v == true) { selected.add(c.id); } else { selected.remove(c.id); }
                        }),
                      ),
                    )),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('取消')),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Get.back(result: AdCollection(
                  id: existing?.id ?? 'col_${DateTime.now().millisecondsSinceEpoch}',
                  name: nameCtrl.text,
                  creativeIds: selected.toList(),
                ));
              }
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
    if (result == null) return;
    await controller.saveCollection(result);
  }

  Future<void> _confirmDelete(BuildContext context, ParentalController controller, AdCollection c) async {
    final ok = await showDeleteConfirmDialog(
      context,
      title: '删除集合',
      content: '确定删除「${c.name}」？该集合若被排播规则引用将被阻断。',
    );
    if (ok != true) return;
    final deleted = await controller.removeCollection(c.id);
    if (!deleted) Get.snackbar('阻断', '该集合被排播规则引用，无法删除');
  }
}
