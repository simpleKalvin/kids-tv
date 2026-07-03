import 'package:freezed_annotation/freezed_annotation.dart';

part 'ad_collection.freezed.dart';
part 'ad_collection.g.dart';

/// 广告集合：一组命名的广告素材（如"教育广告""健康提示"）。
///
/// 家长先建集合，再被 ScheduleRuleSet.adRules 引用；多个 DateType 规则集可复用同一集合。
/// creativeIds 引用 AdCreative.id；maxDurationMinutes=0 表示不限单轮总时长。
@freezed
abstract class AdCollection with _$AdCollection {
  const factory AdCollection({
    required String id,
    required String name,
    @Default(<String>[]) List<String> creativeIds,
    @Default(0) int maxDurationMinutes,
  }) = _AdCollection;

  factory AdCollection.fromJson(Map<String, dynamic> json) =>
      _$AdCollectionFromJson(json);
}
