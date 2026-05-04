import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

/// Lightweight abstraction over audio playback so service logic can be unit-tested.
abstract class AudioPlayerPort {
  Stream<Duration> get positionStream;
  Stream<Duration?> get durationStream;
  Stream<PlayerState> get playerStateStream;

  Duration? get duration;

  Future<Duration?> setUrl(
    String url, {
    required String mediaId,
    required String title,
    String? artist,
    String? album,
    String? artUri,
  });
  Future<void> seek(Duration position);
  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> dispose();
}

class JustAudioPlayerPort implements AudioPlayerPort {
  final AudioPlayer _player;

  JustAudioPlayerPort([AudioPlayer? player]) : _player = player ?? AudioPlayer();

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Stream<Duration?> get durationStream => _player.durationStream;

  @override
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;

  @override
  Duration? get duration => _player.duration;

  @override
  Future<Duration?> setUrl(
    String url, {
    required String mediaId,
    required String title,
    String? artist,
    String? album,
    String? artUri,
  }) {
    return _player.setAudioSource(
      AudioSource.uri(
        Uri.parse(url),
        tag: MediaItem(
          id: mediaId,
          title: title,
          artist: artist,
          album: album,
          artUri: artUri == null ? null : Uri.tryParse(artUri),
        ),
      ),
    );
  }

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}
