import '../models/ad_collection.dart';
import '../models/ad_creative.dart';

/// 广告数据仓储：管理素材 + 集合。家长区 CRUD（Phase 4）的后端。
///
/// 编排层（AdBreakPlanner/EndScreenResolver）通过此接口取素材，
/// 不直接依赖 GetStorage，便于单测注入 fake。
abstract class AdRepository {
  /// 全部素材。
  List<AdCreative> getCreatives();

  /// 全部集合。
  List<AdCollection> getCollections();

  /// 按集合 id 取 count 条已启用素材。
  ///
  /// - loop=true：不足 count 则从头再来（循环取满）；
  /// - loop=false：不足 count 时只返回已有的（播完即止）。
  /// 集合不存在或无素材返回空列表。
  List<AdCreative> pick(String collectionId, int count, bool loop);

  /// 按集合 id 取该集合全部已启用素材（EndScreenResolver 用）。
  List<AdCreative> getByCollection(String collectionId);
}

/// 内存 fake 实现，供编排层单测注入。
///
/// 构造时传入预置的素材/集合；pick/getByCollection 按 collectionId 索引。
class InMemoryAdRepository implements AdRepository {
  InMemoryAdRepository({
    required this.creatives,
    required this.collections,
  });

  final List<AdCreative> creatives;
  final List<AdCollection> collections;

  @override
  List<AdCreative> getCreatives() => creatives;

  @override
  List<AdCollection> getCollections() => collections;

  @override
  List<AdCreative> pick(String collectionId, int count, bool loop) {
    final all = _enabledByCollection(collectionId);
    if (all.isEmpty || count <= 0) return <AdCreative>[];
    if (!loop) {
      return all.take(count).toList();
    }
    // loop：循环取满 count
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

  /// 取某集合下全部已启用素材，按集合 creativeIds 顺序。
  List<AdCreative> _enabledByCollection(String collectionId) {
    final col = collections.where((c) => c.id == collectionId).firstOrNull;
    if (col == null) return <AdCreative>[];
    final byId = {for (final c in creatives) c.id: c};
    return col.creativeIds
        .where((id) => byId[id]?.enabled ?? false)
        .map((id) => byId[id]!)
        .toList();
  }
}
