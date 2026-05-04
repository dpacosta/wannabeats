import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:wannabeats_mobile/models/playback.dart';
import 'package:wannabeats_mobile/services/api_client.dart';
import 'package:wannabeats_mobile/services/audio_player_port.dart';
import 'package:wannabeats_mobile/services/playback_service.dart';
import 'package:wannabeats_mobile/services/socket_service.dart';

class _FakeAudioPlayerPort implements AudioPlayerPort {
  final StreamController<Duration> _positionController =
      StreamController<Duration>.broadcast();
  final StreamController<Duration?> _durationController =
      StreamController<Duration?>.broadcast();
  final StreamController<PlayerState> _playerStateController =
      StreamController<PlayerState>.broadcast();

  Duration? _duration;

  @override
  Stream<Duration> get positionStream => _positionController.stream;

  @override
  Stream<Duration?> get durationStream => _durationController.stream;

  @override
  Stream<PlayerState> get playerStateStream => _playerStateController.stream;

  @override
  Duration? get duration => _duration;

  @override
  Future<Duration?> setUrl(
    String url, {
    required String mediaId,
    required String title,
    String? artist,
    String? album,
    String? artUri,
  }) async {
    _duration ??= const Duration(minutes: 3);
    _durationController.add(_duration);
    return _duration;
  }

  @override
  Future<void> seek(Duration position) async {}

  @override
  Future<void> play() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {
    await _positionController.close();
    await _durationController.close();
    await _playerStateController.close();
  }

  void emitPosition(Duration value) {
    _positionController.add(value);
  }

  void emitPlayerState(PlayerState value) {
    _playerStateController.add(value);
  }
}

class _TestSocketService extends SocketService {
  _TestSocketService() : super(apiClient: ApiClient());

  final List<Map<String, dynamic>> emitted = [];
  final Map<String, void Function(dynamic)> handlers = {};

  @override
  void emit(String event, [dynamic data]) {
    emitted.add({'event': event, 'data': data});
  }

  @override
  void on(String event, Function(dynamic) callback) {
    handlers[event] = callback;
  }

  @override
  void off(String event) {
    handlers.remove(event);
  }

  void dispatch(String event, dynamic payload) {
    final handler = handlers[event];
    if (handler != null) {
      handler(payload);
    }
  }
}

void main() {
  group('PlaybackService', () {
    late _TestSocketService socket;
    late _FakeAudioPlayerPort trackPlayer;
    late _FakeAudioPlayerPort commentaryPlayer;
    late _FakeAudioPlayerPort preloadPlayer;
    late PlaybackService service;

    setUp(() {
      socket = _TestSocketService();
      trackPlayer = _FakeAudioPlayerPort();
      commentaryPlayer = _FakeAudioPlayerPort();
      preloadPlayer = _FakeAudioPlayerPort();
      service = PlaybackService(
        socketService: socket,
        trackPlayer: trackPlayer,
        commentaryPlayer: commentaryPlayer,
        preloadPlayer: preloadPlayer,
      );
    });

    tearDown(() async {
      service.dispose();
    });

    test('emits playback:position from player position updates', () async {
      await service.joinStation(userId: 'user-1', stationId: 'station-1');

      socket.dispatch('session:established', {
        'sessionId': 'session-1',
        'reconnectToken': 'token-1',
        'hostId': 'host-1',
        'trackId': 'track-1',
        'positionMs': 0,
        'playableUrl': 'https://audio.test/track-1.mp3',
      });

      trackPlayer.emitPosition(const Duration(milliseconds: 1250));
      await Future<void>.delayed(Duration.zero);

      final positionEmit = socket.emitted.where((e) => e['event'] == 'playback:position').toList();
      expect(positionEmit, isNotEmpty);
      expect(positionEmit.last['data'], {
        'userId': 'user-1',
        'stationId': 'station-1',
        'positionMs': 1250,
      });
    });

    test('emits playback:trackchange on completion when queued URL exists', () async {
      await service.joinStation(userId: 'user-1', stationId: 'station-1');

      socket.dispatch('session:established', {
        'sessionId': 'session-1',
        'reconnectToken': 'token-1',
        'hostId': 'host-1',
        'trackId': 'track-1',
        'positionMs': 0,
        'playableUrl': 'https://audio.test/track-1.mp3',
      });

      socket.dispatch('track:upcoming', {
        'trackId': 'track-2',
        'trackName': 'Track Two',
        'artists': ['Artist B'],
        'durationMs': 180000,
        'upcomingInMs': 5000,
        'playableUrl': 'https://audio.test/track-2.mp3',
      });

      trackPlayer.emitPlayerState(
        PlayerState(true, ProcessingState.completed),
      );
      await Future<void>.delayed(Duration.zero);

      final trackChangeEmit = socket.emitted.where((e) => e['event'] == 'playback:trackchange').toList();
      expect(trackChangeEmit, isNotEmpty);
      expect(trackChangeEmit.last['data'], {
        'userId': 'user-1',
        'stationId': 'station-1',
        'trackId': 'track-2',
        'previousTrackId': 'track-1',
      });
    });

    test('falls back to current track when queued URL is missing', () async {
      await service.joinStation(userId: 'user-1', stationId: 'station-1');

      socket.dispatch('session:established', {
        'sessionId': 'session-1',
        'reconnectToken': 'token-1',
        'hostId': 'host-1',
        'trackId': 'track-1',
        'positionMs': 0,
        'playableUrl': 'https://audio.test/track-1.mp3',
      });

      socket.dispatch('track:upcoming', {
        'trackId': 'track-2',
        'trackName': 'Track Two',
        'artists': ['Artist B'],
        'durationMs': 180000,
        'upcomingInMs': 5000,
      });

      trackPlayer.emitPlayerState(
        PlayerState(true, ProcessingState.completed),
      );
      await Future<void>.delayed(Duration.zero);

      final trackChangeEmit = socket.emitted.where((e) => e['event'] == 'playback:trackchange').toList();
      expect(trackChangeEmit, isEmpty);

      final state = service.state;
      expect(
        state,
        const PlaybackState.connected(
          sessionId: 'session-1',
          reconnectToken: 'token-1',
          hostId: 'host-1',
          trackId: 'track-1',
          positionMs: 0,
          upcomingTrack: null,
          commentaryUrl: null,
        ),
      );
    });
  });
}
