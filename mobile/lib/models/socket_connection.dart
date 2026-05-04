import 'package:freezed_annotation/freezed_annotation.dart';

part 'socket_connection.freezed.dart';

/// Socket connection states with connection lifecycle tracking
@freezed
class SocketConnectionState with _$SocketConnectionState {
  const SocketConnectionState._();

  const factory SocketConnectionState.connected() = _SocketConnectionStateConnected;

  const factory SocketConnectionState.disconnected({String? reason}) =
      _SocketConnectionStateDisconnected;

  const factory SocketConnectionState.connecting() =
      _SocketConnectionStateConnecting;

  const factory SocketConnectionState.reconnecting({
    required int attempt,
    required Duration nextRetryIn,
  }) = _SocketConnectionStateReconnecting;

  const factory SocketConnectionState.error(String message) =
      _SocketConnectionStateError;

  /// Check if socket is actively connected
  bool get isConnected =>
      maybeWhen(
        connected: () => true,
        orElse: () => false,
      );

  /// Check if socket is attempting initial connection
  bool get isConnecting =>
      maybeWhen(
        connecting: () => true,
        orElse: () => false,
      );

  /// Check if socket is reconnecting after interruption
  bool get isReconnecting =>
      maybeWhen(
        reconnecting: (_, __) => true,
        orElse: () => false,
      );

  /// Check if socket is in error state
  bool get hasError =>
      maybeWhen(
        error: (_) => true,
        orElse: () => false,
      );

  /// Check if socket is disconnected (user or network initiated)
  bool get isDisconnected =>
      maybeWhen(
        disconnected: (_) => true,
        orElse: () => false,
      );

  /// Convenience: socket is in a stable connected or connecting state
  bool get isStable => isConnected || isConnecting;

  /// Convenience: socket is in an active state (not disconnected by user)
  bool get isActive => isConnected || isConnecting || isReconnecting;
}
