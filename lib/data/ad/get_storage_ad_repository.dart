import 'dart:convert';

import 'package:get_storage/get_storage.dart';

import '../models/ad_collection.dart';
import '../models/ad_creative.dart';
import 'ad_repository.dart';

/// AdRepository 的 GetStorage 实现（生产用容器 `kids_tv`）。
///
/// 素材与集合分别用 `ad_creatives` / `ad_collections` 键存储，
/// JSON 列表序列化。CRUD 写入后立即持久化。
class GetStorageAdRepository implements AdRepository {
  /// 构造。box 为已初始化的 GetStorage 容器。
  GetStorageAdRepository(this.box);

  final GetStorage box;

  static const String _creativesKey = 'ad_creatives';
  static const String _collectionsKey = 'ad_collections';

  // —— AdCreative CRUD ——
  @override
  List<AdCreative> getCreatives() {
    final raw = box.read<String>(_creativesKey);
    if (raw == null) return <AdCreative>[];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => AdCreative.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// 新增素材。
  Future<void> addCreative(AdCreative c) async {
    final all = getCreatives()..add(c);
    await _writeCreatives(all);
  }

  /// 更新素材（按 id 替换）。
  Future<void> updateCreative(AdCreative c) async {
    final all = getCreatives();
    final i = all.indexWhere((e) => e.id == c.id);
    if (i >= 0) all[i] = c;
    await _writeCreatives(all);
  }

  /// 删除素材（按 id）。⚠️ 删除前应检查引用（家长区 UI 在 Phase 4 处理）。
  Future<void> removeCreative(String id) async {
    final all = getCreatives().where((e) => e.id != id).toList();
    await _writeCreatives(all);
  }

  // —— AdCollection CRUD ——
  @override
  List<AdCollection> getCollections() {
    final raw = box.read<String>(_collectionsKey);
    if (raw == null) return <AdCollection>[];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => AdCollection.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// 保存集合（新增或按 id 替换）。
  Future<void> saveCollection(AdCollection c) async {
    final all = getCollections();
    final i = all.indexWhere((e) => e.id == c.id);
    if (i >= 0) {
      all[i] = c;
    } else {
      all.add(c);
    }
    await _writeCollections(all);
  }

  /// 删除集合（按 id）。
  Future<void> removeCollection(String id) async {
    final all = getCollections().where((e) => e.id != id).toList();
    await _writeCollections(all);
  }

  // —— pick / getByCollection（复用内存逻辑）——
  @override
  List<AdCreative> pick(String collectionId, int count, bool loop) {
    final all = _enabledByCollection(collectionId);
    if (all.isEmpty || count <= 0) return <AdCreative>[];
    if (!loop) return all.take(count).toList();
    final result = <AdCreative>[];
    var i = 0;
    while (result.length < count) {
      result.add(all[i % all.length]);
      i++;
    }
    return result;
  }

  @override
  List<AdCreative> getByCollection(String collectionId) =>
      _enabledByCollection(collectionId);

  // —— 内部 ——
  List<AdCreative> _enabledByCollection(String collectionId) {
    final col = getCollections().where((c) => c.id == collectionId).firstOrNull;
    if (col == null) return <AdCreative>[];
    final byId = {for (final c in getCreatives()) c.id: c};
    return col.creativeIds
        .where((id) => byId[id]?.enabled ?? false)
        .map((id) => byId[id]!)
        .toList();
  }

  Future<void> _writeCreatives(List<AdCreative> all) async {
    await box.write(
      _creativesKey,
      jsonEncode(all.map((c) => c.toJson()).toList()),
    );
  }

  Future<void> _writeCollections(List<AdCollection> all) async {
    await box.write(
      _collectionsKey,
      jsonEncode(all.map((c) => c.toJson()).toList()),
    );
  }
}
