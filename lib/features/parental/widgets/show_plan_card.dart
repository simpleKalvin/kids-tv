import 'package:flutter/material.dart';

import '../../../data/models/show_plan.dart';

/// 单条节目计划卡片：节目名 + 集数 stepper（-/+）+ 删除。
class ShowPlanCard extends StatelessWidget {
  const ShowPlanCard({
    super.key,
    required this.plan,
    required this.showTitle,
    required this.onChanged,
    required this.onRemove,
  });

  final ShowPlan plan;
  final String showTitle; // 节目标题（ShowPlan 只有 showId，标题由外部传入）
  final ValueChanged<ShowPlan> onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(showTitle,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Text('集数'),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: plan.episodeCount > 1
                          ? () => onChanged(
                              plan.copyWith(episodeCount: plan.episodeCount - 1))
                          : null,
                    ),
                    Text('${plan.episodeCount}',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () => onChanged(
                          plan.copyWith(episodeCount: plan.episodeCount + 1)),
                    ),
                  ]),
                ],
              ),
            ),
            IconButton(
                icon: const Icon(Icons.delete_outline), onPressed: onRemove),
          ],
        ),
      ),
    );
  }
}
