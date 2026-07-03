import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/data/ad/ad_repository.dart';
import 'package:kids_tv/data/ad/end_screen_resolver.dart';
import 'package:kids_tv/data/models/ad_break_type.dart';
import 'package:kids_tv/data/models/ad_collection.dart';
import 'package:kids_tv/data/models/ad_creative.dart';
import 'package:kids_tv/data/models/date_type.dart';
import 'package:kids_tv/data/models/media_segment.dart';
import 'package:kids_tv/data/models/schedule_rule_set.dart';

void main() {
  group('EndScreenResolver', () {
    test('有 postroll 配置（enabled + collectionId）→ 用集合内广告', () {
      final repo = InMemoryAdRepository(
        creatives: const [
          AdCreative(id: 'e1', title: 'E1', assetPath: 'ad/e1.mp4'),
          AdCreative(id: 'e2', title: 'E2', assetPath: 'ad/e2.mp4'),
        ],
        collections: const [
          AdCollection(id: 'col_end', name: '片尾', creativeIds: ['e1', 'e2']),
        ],
      );
      final resolver = EndScreenResolver(adRepository: repo);
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.postroll: AdBreakRule(
            type: AdBreakType.postroll,
            enabled: true,
            collectionId: 'col_end',
          ),
        },
      );
      final segs = resolver.resolve(rule);
      expect(segs.length, 2);
      expect(segs.every((s) => s.kind == SegmentKind.ad), true);
    });

    test('无 postroll 配置 → 花屏兜底（单片段 isLooping=true）', () {
      final repo = InMemoryAdRepository(creatives: const [], collections: const []);
      final resolver = EndScreenResolver(adRepository: repo);
      const rule = ScheduleRuleSet(dateType: DateType.weekday);
      final segs = resolver.resolve(rule);
      expect(segs.length, 1);
      expect(segs.single.kind, SegmentKind.endScreen);
      expect(segs.single.isLooping, true);
      expect(segs.single.assetPath, 'assets/videos/snow_fallback.mp4');
    });

    test('postroll disabled → 花屏兜底', () {
      final repo = InMemoryAdRepository(
        creatives: const [AdCreative(id: 'e1', title: 'E1', assetPath: 'p')],
        collections: const [AdCollection(id: 'c', name: 'n', creativeIds: ['e1'])],
      );
      final resolver = EndScreenResolver(adRepository: repo);
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.postroll: AdBreakRule(
            type: AdBreakType.postroll,
            enabled: false, // 禁用
            collectionId: 'c',
          ),
        },
      );
      final segs = resolver.resolve(rule);
      expect(segs.single.kind, SegmentKind.endScreen);
      expect(segs.single.assetPath, 'assets/videos/snow_fallback.mp4');
    });

    test('postroll enabled 但 collectionId 为空 → 花屏兜底', () {
      final repo = InMemoryAdRepository(creatives: const [], collections: const []);
      final resolver = EndScreenResolver(adRepository: repo);
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.postroll: AdBreakRule(
            type: AdBreakType.postroll,
            enabled: true,
            // collectionId 为空
          ),
        },
      );
      final segs = resolver.resolve(rule);
      expect(segs.single.kind, SegmentKind.endScreen);
    });

    test('postroll 集合无素材 → 花屏兜底', () {
      final repo = InMemoryAdRepository(
        creatives: const [],
        collections: const [AdCollection(id: 'empty', name: '空')],
      );
      final resolver = EndScreenResolver(adRepository: repo);
      const rule = ScheduleRuleSet(
        dateType: DateType.weekday,
        adRules: {
          AdBreakType.postroll: AdBreakRule(
            type: AdBreakType.postroll,
            enabled: true,
            collectionId: 'empty',
          ),
        },
      );
      final segs = resolver.resolve(rule);
      expect(segs.single.kind, SegmentKind.endScreen);
    });
  });
}
