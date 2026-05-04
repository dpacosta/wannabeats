// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playback.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TrackImpl _$$TrackImplFromJson(Map<String, dynamic> json) => _$TrackImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      artists:
          (json['artists'] as List<dynamic>).map((e) => e as String).toList(),
      durationMs: (json['durationMs'] as num).toInt(),
      imageUrl: json['imageUrl'] as String?,
    );

Map<String, dynamic> _$$TrackImplToJson(_$TrackImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'artists': instance.artists,
      'durationMs': instance.durationMs,
      'imageUrl': instance.imageUrl,
    };

_$SessionStateImpl _$$SessionStateImplFromJson(Map<String, dynamic> json) =>
    _$SessionStateImpl(
      sessionId: json['sessionId'] as String,
      reconnectToken: json['reconnectToken'] as String,
      hostId: json['hostId'] as String,
      trackId: json['trackId'] as String,
      positionMs: (json['positionMs'] as num).toInt(),
    );

Map<String, dynamic> _$$SessionStateImplToJson(_$SessionStateImpl instance) =>
    <String, dynamic>{
      'sessionId': instance.sessionId,
      'reconnectToken': instance.reconnectToken,
      'hostId': instance.hostId,
      'trackId': instance.trackId,
      'positionMs': instance.positionMs,
    };

_$HostChangePayloadImpl _$$HostChangePayloadImplFromJson(
        Map<String, dynamic> json) =>
    _$HostChangePayloadImpl(
      fromHostId: json['fromHostId'] as String?,
      toHostId: json['toHostId'] as String,
      transitionMs: (json['transitionMs'] as num).toInt(),
      commentaryUrl: json['commentaryUrl'] as String?,
      commentaryDurationMs: (json['commentaryDurationMs'] as num?)?.toInt(),
    );

Map<String, dynamic> _$$HostChangePayloadImplToJson(
        _$HostChangePayloadImpl instance) =>
    <String, dynamic>{
      'fromHostId': instance.fromHostId,
      'toHostId': instance.toHostId,
      'transitionMs': instance.transitionMs,
      'commentaryUrl': instance.commentaryUrl,
      'commentaryDurationMs': instance.commentaryDurationMs,
    };

_$TrackUpcomingPayloadImpl _$$TrackUpcomingPayloadImplFromJson(
        Map<String, dynamic> json) =>
    _$TrackUpcomingPayloadImpl(
      trackId: json['trackId'] as String,
      trackName: json['trackName'] as String,
      artists:
          (json['artists'] as List<dynamic>).map((e) => e as String).toList(),
      durationMs: (json['durationMs'] as num).toInt(),
      imageUrl: json['imageUrl'] as String?,
      upcomingInMs: (json['upcomingInMs'] as num).toInt(),
      commentaryUrl: json['commentaryUrl'] as String?,
    );

Map<String, dynamic> _$$TrackUpcomingPayloadImplToJson(
        _$TrackUpcomingPayloadImpl instance) =>
    <String, dynamic>{
      'trackId': instance.trackId,
      'trackName': instance.trackName,
      'artists': instance.artists,
      'durationMs': instance.durationMs,
      'imageUrl': instance.imageUrl,
      'upcomingInMs': instance.upcomingInMs,
      'commentaryUrl': instance.commentaryUrl,
    };
