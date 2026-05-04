import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../models/playback.dart';
import 'audio_player_port.dart';
import 'socket_service.dart';

/// Playback service managing real-time playback state.
class PlaybackService extends StateNotifier<PlaybackState> {
  final SocketService socketService;
  final AudioPlayerPort _trackPlayer;
  final AudioPlayerPort _commentaryPlayer;
  final AudioPlayerPort _preloadPlayer;

  String? _currentStationId;
  String? _currentUserId;
  String? _currentReconnectToken;
  DateTime? _lastPositionEmitAt;

  String? _queuedTrackId;
  String? _queuedTrackUrl;
  String? _queuedTrackName;
  List<String>? _queuedTrackArtists;
  String? _queuedTrackImageUrl;

  String? _currentTrackName;
  List<String>? _currentTrackArtists;
  String? _currentTrackImageUrl;

  String? _preloadedTrackUrl;
  String? _currentTrackUrl;
  int? _currentTrackDurationMs;
  String? _playbackWarningMessage;

  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<PlayerState>? _trackPlayerStateSubscription;
  StreamSubscription<PlayerState>? _commentaryPlayerStateSubscription;

  _ActiveAudioKind _activeAudioKind = _ActiveAudioKind.none;
  bool _resumeTrackAfterCommentary = false;

  PlaybackService({
    required this.socketService,
    AudioPlayerPort? trackPlayer,
    AudioPlayerPort? commentaryPlayer,
    AudioPlayerPort? preloadPlayer,
  })  : _trackPlayer = trackPlayer ?? JustAudioPlayerPort(),
        _commentaryPlayer = commentaryPlayer ?? JustAudioPlayerPort(),
        _preloadPlayer = preloadPlayer ?? JustAudioPlayerPort(),
        super(const PlaybackState.initial()) {
    _bindAudioPlayerStreams();
  }

  Future<void> joinStation({
    required String userId,
    required String stationId,
  }) async {
    try {
      _currentUserId = userId;
      _currentStationId = stationId;

      _setupSocketListeners();
      socketService.setReconnectCallback(() {
        unawaited(attemptReconnect());
      });

      socketService.emit('join:station', {
        'userId': userId,
        'stationId': stationId,
      });

      state = const PlaybackState.loading();
    } catch (e) {
      state = PlaybackState.error(message: e.toString());
    }
  }

  Future<void> leaveStation() async {
    try {
      if (_currentUserId != null && _currentStationId != null) {
        socketService.emit('leave:station', {
          'userId': _currentUserId,
          'stationId': _currentStationId,
        });
      }

      await _resetPlaybackState();
    } catch (e) {
      state = PlaybackState.error(message: e.toString());
    }
  }

  Future<void> attemptReconnect() async {
    if (_currentReconnectToken == null) {
      return;
    }

    socketService.emit('reconnect:attempt', {
      'reconnectToken': _currentReconnectToken,
    });
  }

  Future<void> pauseActiveAudio() async {
    try {
      if (_activeAudioKind == _ActiveAudioKind.commentary) {
        await _commentaryPlayer.pause();
        return;
      }

      await _trackPlayer.pause();
    } catch (_) {
      // Best effort pause during interruption/noisy events.
    }
  }

  Future<void> resumeActiveAudio() async {
    try {
      if (_activeAudioKind == _ActiveAudioKind.commentary) {
        await _commentaryPlayer.play();
        return;
      }

      await _trackPlayer.play();
    } catch (_) {
      // Best effort resume after interruption end.
    }
  }

  Future<void> playTrackUrl({
    required String trackId,
    required String audioUrl,
    int initialPositionMs = 0,
    String? trackName,
    List<String>? artists,
    String? artworkUrl,
  }) async {
    Object? lastError;

    for (final delayMs in const [0, 300, 900]) {
      if (delayMs > 0) {
        await Future<void>.delayed(Duration(milliseconds: delayMs));
      }

      try {
        _activeAudioKind = _ActiveAudioKind.track;
        await _trackPlayer.setUrl(
          audioUrl,
          mediaId: 'track:$trackId',
          title: trackName ?? trackId,
          artist: artists == null || artists.isEmpty ? 'WannaBeats' : artists.join(', '),
          album: 'WannaBeats Radio',
          artUri: artworkUrl,
        );

        if (initialPositionMs > 0) {
          await _trackPlayer.seek(Duration(milliseconds: initialPositionMs));
        }

        await _trackPlayer.play();
        _currentTrackName = trackName;
        _currentTrackArtists = artists;
        _currentTrackImageUrl = artworkUrl;
        _currentTrackUrl = audioUrl;
        _currentTrackDurationMs = _trackPlayer.duration?.inMilliseconds;
        _playbackWarningMessage = null;

        state = state.maybeMap(
          connected: (c) => c.copyWith(
            trackId: trackId,
            positionMs: initialPositionMs,
            trackName: _currentTrackName,
            trackArtists: _currentTrackArtists,
            trackImageUrl: _currentTrackImageUrl,
          ),
          orElse: () => state,
        );

        return;
      } catch (e) {
        lastError = e;
      }
    }

    _playbackWarningMessage = 'Track playback failed after retries.';
    state = PlaybackState.error(message: 'Failed to start track playback: $lastError');
  }

  void updatePlaybackPosition(int positionMs) {
    if (_currentUserId != null && _currentStationId != null) {
      socketService.emit('playback:position', {
        'userId': _currentUserId,
        'stationId': _currentStationId,
        'positionMs': positionMs,
      });
    }
  }

  void trackChanged({
    required String trackId,
    String? previousTrackId,
  }) {
    if (_currentUserId != null && _currentStationId != null) {
      socketService.emit('playback:trackchange', {
        'userId': _currentUserId,
        'stationId': _currentStationId,
        'trackId': trackId,
        if (previousTrackId != null) 'previousTrackId': previousTrackId,
      });
    }
  }

  void _setupSocketListeners() {
    socketService.off('session:established');
    socketService.off('session:restored');
    socketService.off('track:upcoming');
    socketService.off('host:changed');
    socketService.off('error');

    socketService.on('session:established', (data) {
      final payload = data as Map<String, dynamic>;
      final session = SessionState.fromJson(payload);
      _currentReconnectToken = session.reconnectToken;

      state = PlaybackState.connected(
        sessionId: session.sessionId,
        reconnectToken: session.reconnectToken,
        hostId: session.hostId,
        trackId: session.trackId,
        positionMs: session.positionMs,
      );

      final playableUrl = payload['playableUrl'] as String?;
      if (playableUrl != null && playableUrl.isNotEmpty) {
        _currentTrackUrl = playableUrl;
        unawaited(
          playTrackUrl(
            trackId: session.trackId,
            audioUrl: playableUrl,
            initialPositionMs: session.positionMs,
          ),
        );
      } else {
        _playbackWarningMessage = 'Current track has no playable source from backend.';
      }
    });

    socketService.on('session:restored', (data) {
      final payload = data as Map<String, dynamic>;
      final session = SessionState.fromJson(payload);
      _currentReconnectToken = session.reconnectToken;

      state = PlaybackState.connected(
        sessionId: session.sessionId,
        reconnectToken: session.reconnectToken,
        hostId: session.hostId,
        trackId: session.trackId,
        positionMs: session.positionMs,
      );

      final playableUrl = payload['playableUrl'] as String?;
      if (playableUrl != null && playableUrl.isNotEmpty) {
        _currentTrackUrl = playableUrl;
        unawaited(
          playTrackUrl(
            trackId: session.trackId,
            audioUrl: playableUrl,
            initialPositionMs: session.positionMs,
          ),
        );
      } else {
        _playbackWarningMessage = 'Current track has no playable source from backend.';
      }
    });

    socketService.on('track:upcoming', (data) {
      final payload = data as Map<String, dynamic>;
      final upcoming = TrackUpcomingPayload.fromJson(payload);

      final track = Track(
        id: upcoming.trackId,
        name: upcoming.trackName,
        artists: upcoming.artists,
        durationMs: upcoming.durationMs,
        imageUrl: upcoming.imageUrl,
      );

      _queuedTrackId = upcoming.trackId;
      _queuedTrackName = upcoming.trackName;
      _queuedTrackArtists = upcoming.artists;
      _queuedTrackImageUrl = upcoming.imageUrl;

      final playableUrl = payload['playableUrl'] as String?;
      _queuedTrackUrl =
          (playableUrl != null && playableUrl.isNotEmpty) ? playableUrl : null;

      if (_queuedTrackUrl != null) {
        unawaited(_prebufferUpcomingTrack(_queuedTrackUrl!));
      } else {
        _playbackWarningMessage =
            'Upcoming track has no playable source; fallback will be used.';
      }

      state = state.maybeMap(
        connected: (c) => c.copyWith(
          upcomingTrack: track,
          commentaryUrl: upcoming.commentaryUrl,
        ),
        orElse: () => state,
      );
    });

    socketService.on('host:changed', (data) {
      final hostChange = HostChangePayload.fromJson(data as Map<String, dynamic>);

      if (hostChange.commentaryUrl != null) {
        unawaited(
          _playCommentary(
            hostId: hostChange.toHostId,
            audioUrl: hostChange.commentaryUrl!,
          ),
        );
      }

      state = state.maybeMap(
        connected: (c) => c.copyWith(
          hostId: hostChange.toHostId,
          commentaryUrl: hostChange.commentaryUrl,
        ),
        orElse: () => state,
      );
    });

    socketService.on('error', (data) {
      final message = (data as Map)['message'] ?? 'Unknown error';
      state = PlaybackState.error(message: message as String);
    });
  }

  Future<void> _playCommentary({
    required String hostId,
    required String audioUrl,
  }) async {
    try {
      _resumeTrackAfterCommentary = _activeAudioKind == _ActiveAudioKind.track;
      if (_resumeTrackAfterCommentary) {
        await _trackPlayer.pause();
      }

      _activeAudioKind = _ActiveAudioKind.commentary;
      await _commentaryPlayer.setUrl(
        audioUrl,
        mediaId: 'commentary:$hostId:${DateTime.now().millisecondsSinceEpoch}',
        title: 'Host Commentary',
        artist: hostId,
        album: 'WannaBeats Radio',
      );
      await _commentaryPlayer.play();
    } catch (e) {
      state = PlaybackState.error(message: 'Failed to play commentary audio: $e');
    }
  }

  Future<void> _prebufferUpcomingTrack(String audioUrl) async {
    try {
      await _preloadPlayer.setUrl(
        audioUrl,
        mediaId: 'preload:${DateTime.now().millisecondsSinceEpoch}',
        title: _queuedTrackName ?? _queuedTrackId ?? 'Upcoming Track',
        artist: _queuedTrackArtists == null || _queuedTrackArtists!.isEmpty
            ? 'WannaBeats'
            : _queuedTrackArtists!.join(', '),
          album: 'WannaBeats Radio',
        artUri: _queuedTrackImageUrl,
      );
      _preloadedTrackUrl = audioUrl;
    } catch (_) {
      _preloadedTrackUrl = null;
    }
  }

  void _bindAudioPlayerStreams() {
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _trackPlayerStateSubscription?.cancel();
    _commentaryPlayerStateSubscription?.cancel();

    _positionSubscription = _trackPlayer.positionStream.listen((position) {
      final now = DateTime.now();

      if (_lastPositionEmitAt == null ||
          now.difference(_lastPositionEmitAt!).inMilliseconds >= 1000) {
        updatePlaybackPosition(position.inMilliseconds);
        _lastPositionEmitAt = now;
      }

      state = state.maybeMap(
        connected: (c) => c.copyWith(
          positionMs: position.inMilliseconds,
        ),
        orElse: () => state,
      );
    });

    _durationSubscription = _trackPlayer.durationStream.listen((duration) {
      _currentTrackDurationMs = duration?.inMilliseconds;
    });

    _trackPlayerStateSubscription =
        _trackPlayer.playerStateStream.listen((playerState) {
      if (_activeAudioKind != _ActiveAudioKind.track) {
        return;
      }

      if (playerState.processingState == ProcessingState.completed) {
        unawaited(_advanceToQueuedTrack());
      }
    });

    _commentaryPlayerStateSubscription =
        _commentaryPlayer.playerStateStream.listen((playerState) {
      if (_activeAudioKind != _ActiveAudioKind.commentary) {
        return;
      }

      if (playerState.processingState == ProcessingState.completed) {
        _activeAudioKind = _ActiveAudioKind.track;
        if (_resumeTrackAfterCommentary) {
          _resumeTrackAfterCommentary = false;
          unawaited(_trackPlayer.play());
        }
      }
    });
  }

  Future<void> _advanceToQueuedTrack() async {
    final pendingTrackId = _queuedTrackId;
    final pendingTrackUrl = _queuedTrackUrl;

    final currentTrackId = state.maybeMap(
      connected: (c) => c.trackId,
      orElse: () => null,
    );

    if (currentTrackId == null || pendingTrackId == null) {
      return;
    }

    if (pendingTrackUrl == null) {
      await _fallbackWhenQueueUnavailable(currentTrackId: currentTrackId);
      return;
    }

    try {
      await playTrackUrl(
        trackId: pendingTrackId,
        audioUrl: pendingTrackUrl,
        trackName: _queuedTrackName,
        artists: _queuedTrackArtists,
        artworkUrl: _queuedTrackImageUrl,
      );
      trackChanged(trackId: pendingTrackId, previousTrackId: currentTrackId);

      _queuedTrackId = null;
      _queuedTrackUrl = null;
      _queuedTrackName = null;
      _queuedTrackArtists = null;
      _queuedTrackImageUrl = null;
      _preloadedTrackUrl = null;

      state = state.maybeMap(
        connected: (c) => c.copyWith(
          trackId: pendingTrackId,
          positionMs: 0,
          upcomingTrack: null,
          trackName: _currentTrackName,
          trackArtists: _currentTrackArtists,
          trackImageUrl: _currentTrackImageUrl,
        ),
        orElse: () => state,
      );
    } catch (_) {
      await _fallbackWhenQueueUnavailable(currentTrackId: currentTrackId);
    }
  }

  Future<void> _fallbackWhenQueueUnavailable({required String currentTrackId}) async {
    _queuedTrackId = null;
    _queuedTrackUrl = null;
    _queuedTrackName = null;
    _queuedTrackArtists = null;
    _queuedTrackImageUrl = null;
    _preloadedTrackUrl = null;

    final fallbackUrl = _currentTrackUrl;
    if (fallbackUrl == null) {
      state = const PlaybackState.error(
        message: 'Upcoming track is unavailable and there is no fallback playable source.',
      );
      return;
    }

    await playTrackUrl(trackId: currentTrackId, audioUrl: fallbackUrl, initialPositionMs: 0);

    state = state.maybeMap(
      connected: (c) => c.copyWith(upcomingTrack: null),
      orElse: () => state,
    );
  }

  Future<void> _resetPlaybackState() async {
    socketService.clearReconnectCallback();
    _currentReconnectToken = null;
    _currentStationId = null;
    _currentUserId = null;

    socketService.off('session:established');
    socketService.off('session:restored');
    socketService.off('track:upcoming');
    socketService.off('host:changed');
    socketService.off('error');

    _queuedTrackId = null;
    _queuedTrackUrl = null;
    _queuedTrackName = null;
    _queuedTrackArtists = null;
    _queuedTrackImageUrl = null;
    _preloadedTrackUrl = null;
    _currentTrackUrl = null;
    _currentTrackDurationMs = null;
    _currentTrackName = null;
    _currentTrackArtists = null;
    _currentTrackImageUrl = null;
    _activeAudioKind = _ActiveAudioKind.none;
    _lastPositionEmitAt = null;
    _playbackWarningMessage = null;
    _resumeTrackAfterCommentary = false;

    await _trackPlayer.stop();
    await _commentaryPlayer.stop();
    await _preloadPlayer.stop();

    state = const PlaybackState.initial();
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _trackPlayerStateSubscription?.cancel();
    _commentaryPlayerStateSubscription?.cancel();
    _trackPlayer.dispose();
    _commentaryPlayer.dispose();
    _preloadPlayer.dispose();
    super.dispose();
  }

  int? get currentTrackDurationMs => _currentTrackDurationMs;

  String? get playbackWarningMessage => _playbackWarningMessage;
}

enum _ActiveAudioKind {
  none,
  track,
  commentary,
}

final playbackServiceProvider =
    StateNotifierProvider<PlaybackService, PlaybackState>((ref) {
  final socketService = ref.watch(socketServiceProvider);
  return PlaybackService(socketService: socketService);
});

final isPlaybackConnectedProvider = Provider<bool>((ref) {
  final playbackState = ref.watch(playbackServiceProvider);
  return playbackState.maybeMap(
    connected: (_) => true,
    orElse: () => false,
  );
});

final currentHostIdProvider = Provider<String?>((ref) {
  final playbackState = ref.watch(playbackServiceProvider);
  return playbackState.maybeMap(
    connected: (c) => c.hostId,
    orElse: () => null,
  );
});

final currentTrackIdProvider = Provider<String?>((ref) {
  final playbackState = ref.watch(playbackServiceProvider);
  return playbackState.maybeMap(
    connected: (c) => c.trackId,
    orElse: () => null,
  );
});

final currentTrackDurationMsProvider = Provider<int?>((ref) {
  final service = ref.watch(playbackServiceProvider.notifier);
  ref.watch(playbackServiceProvider);
  return service.currentTrackDurationMs;
});

final playbackWarningMessageProvider = Provider<String?>((ref) {
  final service = ref.watch(playbackServiceProvider.notifier);
  ref.watch(playbackServiceProvider);
  return service.playbackWarningMessage;
});
