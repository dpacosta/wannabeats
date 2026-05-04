import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../services/socket_service.dart';

part 'playback_session_recovery.freezed.dart';

final _log = Logger();

/// State model for playback session recovery
@freezed
class PlaybackRecoveryState with _$PlaybackRecoveryState {
  const PlaybackRecoveryState._();

  const factory PlaybackRecoveryState.idle() = _PlaybackRecoveryStateIdle;

  const factory PlaybackRecoveryState.activeSession({
    required String sessionId,
    required String reconnectToken,
    required String stationId,
  }) = _PlaybackRecoveryStateActiveSession;

  const factory PlaybackRecoveryState.recovering({
    required String sessionId,
    required String reconnectToken,
    required String stationId,
  }) = _PlaybackRecoveryStateRecovering;

  const factory PlaybackRecoveryState.recoveryFailed({
    required String reason,
    required String lastSessionId,
  }) = _PlaybackRecoveryStateRecoveryFailed;

  /// Check if session is actively tracked
  bool get isActiveSession =>
      maybeWhen(
        activeSession: (_, __, ___) => true,
        orElse: () => false,
      );

  /// Check if recovery is in progress
  bool get isRecovering =>
      maybeWhen(
        recovering: (_, __, ___) => true,
        orElse: () => false,
      );

  /// Check if recovery attempted but failed
  bool get hasRecoveryFailed =>
      maybeWhen(
        recoveryFailed: (_, __) => true,
        orElse: () => false,
      );
}

/// Tracks playback session state and handles recovery logic
/// Separates playback UI state from connection recovery state
class PlaybackSessionRecovery extends StateNotifier<PlaybackRecoveryState> {
  final SocketService socketService;

  PlaybackSessionRecovery({required this.socketService})
      : super(const PlaybackRecoveryState.idle());

  /// Mark session as active and track recovery info
  void setActiveSession({
    required String sessionId,
    required String reconnectToken,
    required String stationId,
  }) {
    state = PlaybackRecoveryState.activeSession(
      sessionId: sessionId,
      reconnectToken: reconnectToken,
      stationId: stationId,
    );

    _log.i('[PlaybackSessionRecovery] Active session set: $sessionId');
  }

  /// Clear active session (user left playback)
  void clearActiveSession() {
    state = const PlaybackRecoveryState.idle();
    _log.i('[PlaybackSessionRecovery] Active session cleared');
  }

  /// Attempt to recover session after reconnection
  void attemptRecovery() {
    state.maybeWhen(
      activeSession: (sessionId, reconnectToken, stationId) {
        _log.i('[PlaybackSessionRecovery] Attempting to recover session $sessionId');
        
        socketService.emit('reconnect:attempt', {
          'reconnectToken': reconnectToken,
          'sessionId': sessionId,
          'stationId': stationId,
        });

        state = PlaybackRecoveryState.recovering(
          sessionId: sessionId,
          reconnectToken: reconnectToken,
          stationId: stationId,
        );
      },
      orElse: () {
        _log.d('[PlaybackSessionRecovery] No active session to recover');
      },
    );
  }

  /// Session successfully recovered
  void onRecoverySuccess() {
    _log.i('[PlaybackSessionRecovery] Recovery successful');
    state = state.maybeWhen(
      recovering: (sessionId, token, stationId) => PlaybackRecoveryState.activeSession(
        sessionId: sessionId,
        reconnectToken: token,
        stationId: stationId,
      ),
      orElse: () => state,
    );
  }

  /// Recovery failed
  void onRecoveryFailed(String reason) {
    _log.e('[PlaybackSessionRecovery] Recovery failed: $reason');
    state = state.maybeWhen(
      recovering: (sessionId, _, stationId) => PlaybackRecoveryState.recoveryFailed(
        reason: reason,
        lastSessionId: sessionId,
      ),
      orElse: () => state,
    );
  }
}

/// Riverpod provider for playback session recovery
final playbackSessionRecoveryProvider =
    StateNotifierProvider<PlaybackSessionRecovery, PlaybackRecoveryState>((ref) {
  final socketService = ref.watch(socketServiceProvider);
  return PlaybackSessionRecovery(socketService: socketService);
});

/// Convenience provider: is playback session active?
final isPlaybackSessionActiveProvider = Provider<bool>((ref) {
  final state = ref.watch(playbackSessionRecoveryProvider);
  return state.isActiveSession;
});

/// Convenience provider: playback recovery error message
final playbackRecoveryErrorProvider = Provider<String?>((ref) {
  final state = ref.watch(playbackSessionRecoveryProvider);
  return state.maybeWhen(
    recoveryFailed: (reason, _) => reason,
    orElse: () => null,
  );
});
