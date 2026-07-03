import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/models/category.dart';
import 'package:kids_tv/data/models/episode.dart';
import 'package:kids_tv/data/models/show.dart';

void main() {
  group('Episode', () {
    test('fromJson 解析', () {
      final ep = Episode.fromJson(const {
        'id': 'ep_1',
        'showId': 'show_1',
        'index': 1,
        'title': '测试集',
        'assetPath': 'assets/videos/sample.mp4',
        'durationSeconds': 10,
      });
      expect(ep.id, 'ep_1');
      expect(ep.durationSeconds, 10);
    });

    test('往返一致', () {
      const ep = Episode(
        id: 'ep_1', showId: 'show_1', index: 1,
        title: 't', assetPath: 'p', durationSeconds: 5,
      );
      expect(Episode.fromJson(ep.toJson()), ep);
    });
  });

  group('Show', () {
    test('含 nested episodes 与 attributes', () {
      final s = Show.fromJson(const {
        'id': 'show_1', 'title': '节目', 'cover': 'c', 'ageRange': '2-4',
        'attributes': {'skippableIntro': true, 'adsEnabled': false},
        'episodes': [
          {'id': 'ep_1', 'showId': 'show_1', 'index': 1, 'title': 't',
           'assetPath': 'p', 'durationSeconds': 10},
        ],
      });
      expect(s.episodes.length, 1);
      expect(s.attributes.skippableIntro, true);
    });

    test('往返一致（含 nested）', () {
      const s = Show(
        id: 's1', title: 'T', cover: 'c', ageRange: '2-4',
        episodes: [Episode(id: 'e1', showId: 's1', index: 1, title: 't', assetPath: 'p')],
      );
      final rt = Show.fromJson(s.toJson());
      expect(rt, s);
      expect(rt.episodes.first.id, 'e1');
    });
  });

  group('Category', () {
    test('往返一致', () {
      const c = Category(id: 'cat', name: '儿歌', icon: '🎵', showIds: ['s1', 's2']);
      expect(Category.fromJson(c.toJson()), c);
    });
  });
}
