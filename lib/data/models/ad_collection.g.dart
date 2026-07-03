// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ad_collection.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AdCollection _$AdCollectionFromJson(Map<String, dynamic> json) =>
    _AdCollection(
      id: json['id'] as String,
      name: json['name'] as String,
      creativeIds:
          (json['creativeIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      maxDurationMinutes: (json['maxDurationMinutes'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$AdCollectionToJson(_AdCollection instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'creativeIds': instance.creativeIds,
      'maxDurationMinutes': instance.maxDurationMinutes,
    };
