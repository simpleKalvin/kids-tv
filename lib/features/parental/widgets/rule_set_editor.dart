import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/content/content_repository.dart';
import '../../../data/models/ad_break_type.dart';
import '../../../data/models/date_type.dart';
import '../../../data/models/schedule_rule_set.dart';
import '../../../data/models/show.dart';
import '../../../data/models/show_plan.dart';
import '../parental_controller.dart';
import 'show_plan_card.dart';

/// 规则集编辑器。编辑某 DateType 的 dailyShowPlan + dailyLimitMinutes + adRules。
class RuleSetEditor extends StatefulWidget {
  const RuleSetEditor({super.key, required this.dateType});

  final DateType dateType;

  @override
  State<RuleSetEditor> createState() => _RuleSetEditorState();
}

class _RuleSetEditorState extends State<RuleSetEditor> {
  late ScheduleRuleSet _rule;
  late ParentalController _controller;
  late ContentRepository _contentRepo;
  List<Show> _loadedShows = const [];

  @override
  void initState() {
    super.initState();
    _controller = Get.find<ParentalController>();
    _contentRepo = Get.find<ContentRepository>();
    _rule = _controller.getRuleSet(widget.dateType);
    _loadShows();
  }

  Future<void> _loadShows() async {
    final shows = await _contentRepo.loadShows();
    if (mounted) setState(() => _loadedShows = shows);
  }

  Future<void> _addShowPlan() async {
    // 从 ContentRepository 取节目列表
    final shows = await _contentRepo.loadShows();
    if (!mounted) return;
    final selected = await showDialog<String>(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('选择节目'),
        children: shows
            .map((s) => SimpleDialogOption(
                  onPressed: () => Get.back(result: s.id),
                  child: Text(s.title),
                ))
            .toList(),
      ),
    );
    if (selected == null) return;
    setState(() {
      _rule = _rule.copyWith(
          dailyShowPlan: [..._rule.dailyShowPlan, ShowPlan(showId: selected, episodeCount: 1)]);
    });
  }

  String _showTitle(String showId) {
    final s = _loadedShows.where((e) => e.id == showId).firstOrNull;
    return s?.title ?? showId;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('编辑 ${widget.dateType.name} 规则')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 总时长上限
          TextFormField(
            initialValue: _rule.dailyLimitMinutes == 0
                ? ''
                : _rule.dailyLimitMinutes.toString(),
            decoration: const InputDecoration(
                labelText: '每日总时长上限（分钟，0=不限）'),
            keyboardType: TextInputType.number,
            onChanged: (v) =>
                _rule = _rule.copyWith(dailyLimitMinutes: int.tryParse(v) ?? 0),
          ),
          const SizedBox(height: 16),
          // 节目计划编辑区
          const Text('今日节目',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          ..._rule.dailyShowPlan.asMap().entries.map((e) {
            final i = e.key;
            final p = e.value;
            return ShowPlanCard(
              plan: p,
              showTitle: _showTitle(p.showId),
              onChanged: (np) => setState(() {
                final list = [..._rule.dailyShowPlan];
                list[i] = np;
                _rule = _rule.copyWith(dailyShowPlan: list);
              }),
              onRemove: () => setState(() {
                final list = [..._rule.dailyShowPlan]..removeAt(i);
                _rule = _rule.copyWith(dailyShowPlan: list);
              }),
            );
          }),
          TextButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('添加节目'),
            onPressed: _addShowPlan,
          ),
          const SizedBox(height: 16),
          // 广告规则（4 个）
          const Text('广告规则',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          ...AdBreakType.values.map(_adRuleCard),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await _controller.saveRuleSet(widget.dateType, _rule);
          Get.back();
        },
        child: const Icon(Icons.check),
      ),
    );
  }

  Widget _adRuleCard(AdBreakType type) {
    var r = _rule.adRules[type] ?? AdBreakRule(type: type);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              title: Text(_breakLabel(type)),
              value: r.enabled,
              onChanged: (v) => setState(() {
                r = r.copyWith(enabled: v);
                _rule = _updateAdRule(type, r);
              }),
            ),
            if (r.enabled) ...[
              // 选集合
              DropdownButton<String>(
                value: r.collectionId,
                hint: const Text('选择广告集合'),
                items: _controller.collections
                    .map((c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(c.name),
                        ))
                    .toList(),
                onChanged: (v) => setState(() {
                  r = r.copyWith(collectionId: v);
                  _rule = _updateAdRule(type, r);
                }),
              ),
              // 每轮条数
              Row(children: [
                const Text('每轮条数'),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    initialValue: r.count.toString(),
                    keyboardType: TextInputType.number,
                    onChanged: (v) {
                      r = r.copyWith(count: int.tryParse(v) ?? 1);
                      _rule = _updateAdRule(type, r);
                    },
                  ),
                ),
              ]),
              if (type == AdBreakType.midroll) ...[
                Row(children: [
                  const Text('片中: 每 N 分钟'),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      initialValue: r.intervalMinutes.toString(),
                      keyboardType: TextInputType.number,
                      onChanged: (v) {
                        r = r.copyWith(intervalMinutes: int.tryParse(v) ?? 0);
                        _rule = _updateAdRule(type, r);
                      },
                    ),
                  ),
                ]),
                Row(children: [
                  const Text('或 到 X% 触发'),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      initialValue: r.progressPercent.toString(),
                      keyboardType: TextInputType.number,
                      onChanged: (v) {
                        r =
                            r.copyWith(progressPercent: int.tryParse(v) ?? 0);
                        _rule = _updateAdRule(type, r);
                      },
                    ),
                  ),
                ]),
              ],
              SwitchListTile(
                title: const Text('循环'),
                value: r.loopEnabled,
                onChanged: (v) => setState(() {
                  r = r.copyWith(loopEnabled: v);
                  _rule = _updateAdRule(type, r);
                }),
              ),
            ],
          ],
        ),
      ),
    );
  }

  ScheduleRuleSet _updateAdRule(AdBreakType type, AdBreakRule r) {
    final newRules = Map<AdBreakType, AdBreakRule>.from(_rule.adRules);
    newRules[type] = r;
    return _rule.copyWith(adRules: newRules);
  }

  String _breakLabel(AdBreakType t) => const {
        AdBreakType.preroll: '片头广告',
        AdBreakType.midroll: '片中广告',
        AdBreakType.interroll: '集间广告',
        AdBreakType.postroll: '片尾循环',
      }[t]!;
}
