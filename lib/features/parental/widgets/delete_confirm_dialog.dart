import 'package:flutter/material.dart';

/// 删除确认对话框。返回 true 表示用户确认删除。
///
/// 遵循 AGENTS.md"删除需授权"：删除操作必须弹此对话框说明影响范围。
Future<bool?> showDeleteConfirmDialog(
  BuildContext context, {
  required String title,
  required String content,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Row(children: [
        const Icon(Icons.warning_amber, color: Colors.orange),
        const SizedBox(width: 8),
        Text(title),
      ]),
      content: Text(content),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('取消')),
        FilledButton.tonal(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(foregroundColor: Colors.red),
          child: const Text('删除'),
        ),
      ],
    ),
  );
}
