import 'package:get/get.dart';

import '../../data/ad/ad_repository.dart';
import '../../data/ad/get_storage_ad_repository.dart';
import '../../data/models/ad_collection.dart';
import '../../data/models/ad_creative.dart';
import '../../data/models/date_type.dart';
import '../../data/models/holiday_templates.dart';
import '../../data/models/schedule_config.dart';
import '../../data/models/schedule_rule_set.dart';
import '../../data/schedule/schedule_repository.dart';
import '../../shared/services/parental_service.dart';

/// 家长区控制器：PIN 校验 + 4 类配置对象的 CRUD 协调。
///
/// View 通过 Obx 读 unlocked/creatives/collections/scheduleConfig 等响应式状态，
/// 调用 CRUD 方法触发仓储写入后自动刷新列表。
///
/// 架构说明：[AdRepository]（Phase 2 抽象）只暴露 read/pick 方法，CRUD 仅存在于
/// 具体实现 [GetStorageAdRepository]。故 controller 用 `adRepository is
/// GetStorageAdRepository` 做类型分支调用 CRUD——这是有意为之，不把 CRUD
/// 放进抽象接口，以保持编排层（AdBreakPlanner 等）对存储实现的依赖最小。
class ParentalController extends GetxController {
  ParentalController({
    required this.parentalService,
    required this.adRepository,
    required this.scheduleRepository,
  });

  final ParentalService parentalService;
  final AdRepository adRepository;
  final ScheduleRepository scheduleRepository;

  // —— 响应式状态 ——
  final RxBool unlocked = false.obs;
  final RxList<AdCreative> creatives = <AdCreative>[].obs;
  final RxList<AdCollection> collections = <AdCollection>[].obs;
  final Rx<ScheduleConfig> scheduleConfig = const ScheduleConfig().obs;

  /// PIN 解锁；成功后 reload 全部配置。
  Future<bool> unlock(String pin) async {
    unlocked.value = parentalService.verify(pin);
    if (unlocked.value) await reloadAll();
    return unlocked.value;
  }

  /// 锁定（退出家长区）。
  void lock() => unlocked.value = false;

  /// 从仓储重载全部配置到响应式状态。
  Future<void> reloadAll() async {
    creatives.assignAll(_readCreatives());
    collections.assignAll(_readCollections());
    scheduleConfig.value = scheduleRepository.getConfig();
  }

  List<AdCreative> _readCreatives() {
    final repo = adRepository;
    if (repo is GetStorageAdRepository) return repo.getCreatives();
    return const [];
  }

  List<AdCollection> _readCollections() {
    final repo = adRepository;
    if (repo is GetStorageAdRepository) return repo.getCollections();
    return const [];
  }

  // —— 广告素材 CRUD ——
  Future<void> addCreative(AdCreative c) async {
    final repo = adRepository;
    if (repo is GetStorageAdRepository) {
      await repo.addCreative(c);
      creatives.assignAll(repo.getCreatives());
    }
  }

  Future<void> updateCreative(AdCreative c) async {
    final repo = adRepository;
    if (repo is GetStorageAdRepository) {
      await repo.updateCreative(c);
      creatives.assignAll(repo.getCreatives());
    }
  }

  /// 删除素材。返回是否被引用阻断（true=已删除，false=被引用）。
  /// 引用检查：该素材被某集合引用时阻断（Task 8 widget 弹确认）。
  Future<bool> removeCreative(String id) async {
    if (_isCreativeReferenced(id)) return false;
    final repo = adRepository;
    if (repo is GetStorageAdRepository) {
      await repo.removeCreative(id);
      creatives.assignAll(repo.getCreatives());
    }
    return true;
  }

  bool _isCreativeReferenced(String creativeId) {
    for (final col in collections) {
      if (col.creativeIds.contains(creativeId)) return true;
    }
    return false;
  }

  // —— 广告集合 CRUD ——
  Future<void> saveCollection(AdCollection c) async {
    final repo = adRepository;
    if (repo is GetStorageAdRepository) {
      await repo.saveCollection(c);
      collections.assignAll(repo.getCollections());
    }
  }

  /// 删除集合。返回是否被引用阻断。
  Future<bool> removeCollection(String id) async {
    if (_isCollectionReferenced(id)) return false;
    final repo = adRepository;
    if (repo is GetStorageAdRepository) {
      await repo.removeCollection(id);
      collections.assignAll(repo.getCollections());
    }
    return true;
  }

  bool _isCollectionReferenced(String collectionId) {
    for (final rule in scheduleConfig.value.ruleSets.values) {
      for (final adRule in rule.adRules.values) {
        if (adRule.collectionId == collectionId) return true;
      }
    }
    return false;
  }

  // —— 排播规则集 ——
  ScheduleRuleSet getRuleSet(DateType type) {
    return scheduleConfig.value.ruleSets[type] ?? ScheduleRuleSet(dateType: type);
  }

  Future<void> saveRuleSet(DateType type, ScheduleRuleSet rule) async {
    final cfg = scheduleConfig.value;
    final newRuleSets = Map<DateType, ScheduleRuleSet>.from(cfg.ruleSets);
    newRuleSets[type] = rule;
    scheduleConfig.value = cfg.copyWith(ruleSets: newRuleSets);
    await scheduleRepository.saveConfig(scheduleConfig.value);
  }

  // —— 假期模板 ——
  Future<void> enableTemplate(HolidayTemplate t) async {
    final cfg = scheduleConfig.value;
    final templates = [...cfg.holidayTemplates.templates, t];
    scheduleConfig.value = cfg.copyWith(
      holidayTemplates: cfg.holidayTemplates.copyWith(templates: templates),
    );
    await scheduleRepository.saveConfig(scheduleConfig.value);
  }

  Future<void> disableTemplate(DateType type) async {
    final cfg = scheduleConfig.value;
    final templates = cfg.holidayTemplates.templates.where((t) => t.type != type).toList();
    scheduleConfig.value = cfg.copyWith(
      holidayTemplates: cfg.holidayTemplates.copyWith(templates: templates),
    );
    await scheduleRepository.saveConfig(scheduleConfig.value);
  }

  Future<void> updateTemplateDates(DateType type, List<String> dates) async {
    final cfg = scheduleConfig.value;
    final templates = cfg.holidayTemplates.templates.map((t) {
      if (t.type == type) return t.copyWith(dates: dates);
      return t;
    }).toList();
    scheduleConfig.value = cfg.copyWith(
      holidayTemplates: cfg.holidayTemplates.copyWith(templates: templates),
    );
    await scheduleRepository.saveConfig(scheduleConfig.value);
  }

  /// 按 type 替换假期模板（用于微调日期）。
  ///
  /// 比 [updateTemplateDates] 更通用：可同时改 start/end/dates，annualRange 与
  /// fixedDates 的日期微调 UI 都用它。
  Future<void> updateTemplate(HolidayTemplate updated) async {
    final cfg = scheduleConfig.value;
    final templates =
        cfg.holidayTemplates.templates.map((t) => t.type == updated.type ? updated : t).toList();
    scheduleConfig.value = cfg.copyWith(
      holidayTemplates: cfg.holidayTemplates.copyWith(templates: templates),
    );
    await scheduleRepository.saveConfig(scheduleConfig.value);
  }
}
