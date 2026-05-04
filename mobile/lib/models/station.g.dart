// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'station.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$HostImpl _$$HostImplFromJson(Map<String, dynamic> json) => _$HostImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      personality: json['personality'] as String,
      voiceProfileId: json['voiceProfileId'] as String?,
      imageUrl: json['imageUrl'] as String?,
    );

Map<String, dynamic> _$$HostImplToJson(_$HostImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'personality': instance.personality,
      'voiceProfileId': instance.voiceProfileId,
      'imageUrl': instance.imageUrl,
    };

_$StationImpl _$$StationImplFromJson(Map<String, dynamic> json) =>
    _$StationImpl(
      id: json['id'] as String,
      userId: json['userId'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      genre: json['genre'] as String,
      vibe: json['vibe'] as String,
      mood: json['mood'] as String,
      hosts: (json['hosts'] as List<dynamic>)
          .map((e) => Host.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isFollowed: json['isFollowed'] as bool? ?? false,
      followerCount: (json['followerCount'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$StationImplToJson(_$StationImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'name': instance.name,
      'description': instance.description,
      'genre': instance.genre,
      'vibe': instance.vibe,
      'mood': instance.mood,
      'hosts': instance.hosts,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'isFollowed': instance.isFollowed,
      'followerCount': instance.followerCount,
    };

_$StationsResponseImpl _$$StationsResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$StationsResponseImpl(
      data: (json['data'] as List<dynamic>)
          .map((e) => Station.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination:
          PaginationInfo.fromJson(json['pagination'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$StationsResponseImplToJson(
        _$StationsResponseImpl instance) =>
    <String, dynamic>{
      'data': instance.data,
      'pagination': instance.pagination,
    };

_$PaginationInfoImpl _$$PaginationInfoImplFromJson(Map<String, dynamic> json) =>
    _$PaginationInfoImpl(
      total: (json['total'] as num).toInt(),
      limit: (json['limit'] as num).toInt(),
      offset: (json['offset'] as num).toInt(),
    );

Map<String, dynamic> _$$PaginationInfoImplToJson(
        _$PaginationInfoImpl instance) =>
    <String, dynamic>{
      'total': instance.total,
      'limit': instance.limit,
      'offset': instance.offset,
    };
