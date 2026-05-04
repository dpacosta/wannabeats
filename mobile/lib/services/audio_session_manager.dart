import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

import 'playback_service.dart';

final _log = Logger();

class AudioSessionManager {
  final Ref ref;
  bool _initialized = false;
  StreamSubscription<AudioInterruptionEvent>? _interruptionSubscription;
  StreamSubscription<void>? _becomingNoisySubscription;

  AudioSessionManager({required this.ref});

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    await session.setActive(true);

    _interruptionSubscription =
        session.interruptionEventStream.listen((event) {
      final playback = ref.read(playbackServiceProvider.notifier);

      if (event.begin) {
        _log.i('[AudioSessionManager] Audio interruption began: ${event.type}');
        playback.pauseActiveAudio();
        return;
      }

      _log.i(
        '[AudioSessionManager] Audio interruption ended: ${event.type}, shouldResume=${event.type == AudioInterruptionType.pause}',
      );

      if (event.type == AudioInterruptionType.pause) {
        playback.resumeActiveAudio();
      }
    });

    _becomingNoisySubscription =
        session.becomingNoisyEventStream.listen((_) {
      _log.i('[AudioSessionManager] Becoming noisy event, pausing audio');
      ref.read(playbackServiceProvider.notifier).pauseActiveAudio();
    });

    _initialized = true;
    _log.i('[AudioSessionManager] Audio session configured');
  }

  Future<void> dispose() async {
    await _interruptionSubscription?.cancel();
    await _becomingNoisySubscription?.cancel();
    _interruptionSubscription = null;
    _becomingNoisySubscription = null;
    _initialized = false;
  }
}

final audioSessionManagerProvider = Provider<AudioSessionManager>((ref) {
  final manager = AudioSessionManager(ref: ref);
  ref.onDispose(() {
    unawaited(manager.dispose());
  });
  return manager;
});

Future<void> initializeAudioSession(WidgetRef ref) async {
  await ref.read(audioSessionManagerProvider).initialize();
}
