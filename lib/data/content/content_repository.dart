import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/episode.dart';
import '../models/show.dart';

/// 节目内容仓储：唯一访问 Show/Episode 的出口。
///
/// 从 assets/content/shows.json 加载（带内存缓存）。
class ContentRepository {
  List<Show>? _showsCache;

  /// 加载全部节目（首次读 assets，后续返回缓存）。
  Future<List<Show>> loadShows() async {
    _showsCache ??= await _loadFromAssets();
    return _showsCache!;
  }

  /// 按 id 查单集。
  Future<Episode?> findEpisode(String id) async {
    final shows = await loadShows();
    for (final s in shows) {
      final ep = s.episodes.where((e) => e.id == id).firstOrNull;
      if (ep != null) return ep;
    }
    return null;
  }

  /// 取某节目的全部集（按 index 排序）。
  Future<List<Episode>> episodesForShow(String showId) async {
    final shows = await loadShows();
    final s = shows.where((e) => e.id == showId).firstOrNull;
    if (s == null) return <Episode>[];
    return [...s.episodes]..sort((a, b) => a.index.compareTo(b.index));
  }

  /// 按 ShowPlan 组装今日要播的集列表。
  ///
  /// episodeIds 非空时按指定顺序取；否则按 index 顺序取前 episodeCount 集。
  Future<List<Episode>> collectForPlan({
    required String showId,
    required int episodeCount,
    List<String> episodeIds = const [],
  }) async {
    final all = await episodesForShow(showId);
    if (episodeIds.isNotEmpty) {
      final byId = {for (final e in all) e.id: e};
      return episodeIds.where((id) => byId.containsKey(id)).map((id) => byId[id]!).toList();
    }
    return all.take(episodeCount).toList();
  }

  Future<List<Show>> _loadFromAssets() async {
    final raw = await rootBundle.loadString('assets/content/shows.json');
    final list = jsonDecode(raw)['shows'] as List;
    return list.map((e) => Show.fromJson(e as Map<String, dynamic>)).toList();
  }
}
