import 'package:freezed_annotation/freezed_annotation.dart';

import 'episode.dart';

part 'show.freezed.dart';
part 'show.g.dart';

/// 节目属性。
@freezed
abstract class ShowAttributes with _$ShowAttributes {
  const factory ShowAttributes({
    @Default(true) bool skippableIntro,
    @Default(false) bool adsEnabled,
  }) = _ShowAttributes;

  factory ShowAttributes.fromJson(Map<String, dynamic> json) =>
      _$ShowAttributesFromJson(json);
}

/// 节目系列（含多集）。
@freezed
abstract class Show with _$Show {
  const factory Show({
    required String id,
    required String title,
    required String cover,
    required String ageRange,
    @Default(ShowAttributes()) ShowAttributes attributes,
    @Default(<Episode>[]) List<Episode> episodes,
  }) = _Show;

  factory Show.fromJson(Map<String, dynamic> json) => _$ShowFromJson(json);
}
