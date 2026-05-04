import 'package:freezed_annotation/freezed_annotation.dart';

part 'playback.freezed.dart';
part 'playback.g.dart';

/// Track model
@freezed
class Track with _$Track {
  const factory Track({
    required String id,
    required String name,
    required List<String> artists,
    required int durationMs,
    String? imageUrl,
  }) = _Track;

  factory Track.fromJson(Map<String, dynamic> json) => _$TrackFromJson(json);
}

/// Session state from socket connection
@freezed
class SessionState with _$SessionState {
  const factory SessionState({
    required String sessionId,
    required String reconnectToken,
    required String hostId,
    required String trackId,
    required int positionMs,
  }) = _SessionState;

  factory SessionState.fromJson(Map<String, dynamic> json) =>
      _$SessionStateFromJson(json);
}

/// Host transition payload from socket event
@freezed
class HostChangePayload with _$HostChangePayload {
  const factory HostChangePayload({
    String? fromHostId,
    required String toHostId,
    required int transitionMs,
    String? commentaryUrl,
    int? commentaryDurationMs,
  }) = _HostChangePayload;

  factory HostChangePayload.fromJson(Map<String, dynamic> json) =>
      _$HostChangePayloadFromJson(json);
}

/// Upcoming track notification from socket event
@freezed
class TrackUpcomingPayload with _$TrackUpcomingPayload {
  const factory TrackUpcomingPayload({
    required String trackId,
    required String trackName,
    required List<String> artists,
    required int durationMs,
    String? imageUrl,
    required int upcomingInMs,
    String? commentaryUrl,
  }) = _TrackUpcomingPayload;

  factory TrackUpcomingPayload.fromJson(Map<String, dynamic> json) =>
      _$TrackUpcomingPayloadFromJson(json);
}

/// Playback state
@freezed
class PlaybackState with _$PlaybackState {
  const factory PlaybackState.initial() = _PlaybackStateInitial;

  const factory PlaybackState.connected({
    required String sessionId,
    required String reconnectToken,
    required String hostId,
    required String trackId,
    required int positionMs,
    Track? upcomingTrack,
    String? commentaryUrl,
    String? trackName,
    List<String>? trackArtists,
    String? trackImageUrl,
  }) = _PlaybackStateConnected;

  const factory PlaybackState.loading() = _PlaybackStateLoading;

  const factory PlaybackState.error({required String message}) =
      _PlaybackStateError;
}
