import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/models/ad_collection.dart';
import 'package:kids_tv/data/models/ad_creative.dart';
import 'package:kids_tv/data/models/media_segment.dart';
import 'package:kids_tv/data/models/playback_context.dart';

void main() {
  group('AdCreative', () {
    test('fromJson 解析正确', () {
      final c = AdCreative.fromJson(const {
        'id': 'ad_1',
        'title': '教育广告',
        'assetPath': 'assets/ads/edu.mp4',
        'durationSeconds': 15,
        'enabled': true,
      });
      expect(c.id, 'ad_1');
      expect(c.durationSeconds, 15);
      expect(c.enabled, true);
    });

    test('默认值：durationSeconds=0 enabled=true', () {
      const c = AdCreative(id: 'ad_2', title: 't', assetPath: 'p');
      expect(c.durationSeconds, 0);
      expect(c.enabled, true);
    });

    test('toJson 往返一致', () {
      const c = AdCreative(
        id: 'ad_3',
        title: '健康提示',
        assetPath: 'p',
        durationSeconds: 10,
      );
      expect(AdCreative.fromJson(c.toJson()), c);
    });
  });

  group('AdCollection', () {
    test('往返一致', () {
      const c = AdCollection(
        id: 'col_1',
        name: '教育广告',
        creativeIds: ['ad_1', 'ad_2'],
        maxDurationMinutes: 5,
      );
      expect(AdCollection.fromJson(c.toJson()), c);
    });

    test('默认空 creativeIds', () {
      const c = AdCollection(id: 'col_2', name: 'n');
      expect(c.creativeIds, isEmpty);
      expect(c.maxDurationMinutes, 0);
    });
  });

  group('MediaSegment', () {
    test('广告片段往返一致', () {
      const s = MediaSegment(
        assetPath: 'assets/ads/x.mp4',
        kind: SegmentKind.ad,
        adCreativeId: 'ad_1',
      );
      final rt = MediaSegment.fromJson(s.toJson());
      expect(rt, s);
      expect(rt.kind, SegmentKind.ad);
      expect(rt.adCreativeId, 'ad_1');
      expect(rt.isLooping, false);
    });

    test('花屏兜底片段 isLooping=true', () {
      const s = MediaSegment(
        assetPath: 'assets/videos/snow_fallback.mp4',
        kind: SegmentKind.endScreen,
        isLooping: true,
      );
      expect(s.isLooping, true);
      expect(s.kind, SegmentKind.endScreen);
    });
  });

  group('PlaybackContext', () {
    test('往返一致', () {
      final ctx = PlaybackContext(
        currentEpisodeId: 'ep_1',
        episodeIndex: 0,
        plannedEpisodeCount: 3,
        positionInEpisode: const Duration(minutes: 5),
        progressFraction: 0.5,
        phase: PlaybackPhase.inEpisode,
      );
      final rt = PlaybackContext.fromJson(ctx.toJson());
      expect(rt, ctx);
      expect(rt.phase, PlaybackPhase.inEpisode);
      expect(rt.progressFraction, 0.5);
    });
  });
}
