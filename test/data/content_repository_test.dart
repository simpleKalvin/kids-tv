import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/content/content_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ContentRepository', () {
    test('loadShows 加载 2 个节目', () async {
      final repo = ContentRepository();
      final shows = await repo.loadShows();
      expect(shows.length, 2);
      expect(shows.any((s) => s.id == 'show_babybus'), true);
    });

    test('episodesForShow 按集数排序', () async {
      final repo = ContentRepository();
      final eps = await repo.episodesForShow('show_english');
      expect(eps.length, 3);
      expect(eps.map((e) => e.index), [1, 2, 3]);
    });

    test('collectForPlan 按 index 取前 N 集', () async {
      final repo = ContentRepository();
      final eps = await repo.collectForPlan(showId: 'show_babybus', episodeCount: 2);
      expect(eps.length, 2);
      expect(eps.map((e) => e.index), [1, 2]);
    });

    test('collectForPlan 指定 episodeIds 按序取', () async {
      final repo = ContentRepository();
      final eps = await repo.collectForPlan(
        showId: 'show_babybus',
        episodeCount: 3,
        episodeIds: ['ep_babybus_3', 'ep_babybus_1'],
      );
      expect(eps.map((e) => e.index), [3, 1]);
    });

    test('findEpisode 跨节目查找', () async {
      final repo = ContentRepository();
      final ep = await repo.findEpisode('ep_english_2');
      expect(ep?.title, '数字 123');
    });

    test('未知节目返回空', () async {
      final repo = ContentRepository();
      expect(await repo.episodesForShow('nope'), isEmpty);
    });
  });
}
