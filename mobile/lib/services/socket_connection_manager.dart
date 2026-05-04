import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import 'dart:async';
import '../models/socket_connection.dart';
import 'socket_service.dart';

final _log = Logger();

/// Manages WebSocket connection state independently from playback state
/// Handles reconnection backoff, error recovery, and connection lifecycle
class SocketConnectionManager extends StateNotifier<SocketConnectionState> {
  final SocketService socketService;
  
  // Reconnect backoff configuration
  static const Duration _initialBackoff = Duration(milliseconds: 500);
  static const Duration _maxBackoff = Duration(seconds: 30);
  static const double _backoffMultiplier = 1.5;
  
  int _reconnectAttempts = 0;
  Timer? _reconnectTimer;
  Duration _currentBackoff = const Duration(milliseconds: 500);

  SocketConnectionManager({
    required this.socketService,
  }) : super(const SocketConnectionState.disconnected());

  /// Connect to WebSocket and setup connection handling
  Future<void> connect({required String userId}) async {
    if (state.isConnected) {
      _log.w('[SocketConnectionManager] Already connected, ignoring connect request');
      return;
    }

    state = const SocketConnectionState.connecting();
    _log.i('[SocketConnectionManager] Initiating connection...');

    try {
      await socketService.connect(userId);
      
      // Setup connection listeners
      _setupConnectionListeners();
      
      state = const SocketConnectionState.connected();
      _reconnectAttempts = 0;
      _currentBackoff = _initialBackoff;
      
      _log.i('[SocketConnectionManager] Connected successfully');
    } catch (e) {
      _log.e('[SocketConnectionManager] Connection failed: $e');
      state = SocketConnectionState.error('Failed to connect: $e');
      
      // Start reconnection attempts
      _scheduleReconnect();
    }
  }

  /// Disconnect from WebSocket
  Future<void> disconnect() async {
    _log.i('[SocketConnectionManager] Disconnecting...');
    _cancelReconnectTimer();
    await socketService.disconnect();
    state = const SocketConnectionState.disconnected();
    _reconnectAttempts = 0;
    _currentBackoff = _initialBackoff;
  }

  /// Setup socket event listeners for connection management
  void _setupConnectionListeners() {
    // Socket disconnect event
    socketService.on('disconnect', (reason) {
      _log.w('[SocketConnectionManager] Disconnected: $reason');
      state = SocketConnectionState.disconnected(reason: reason as String?);
      _scheduleReconnect();
    });

    // Socket error event
    socketService.on('error', (data) {
      final error = (data as Map)['message'] ?? 'Unknown error';
      _log.e('[SocketConnectionManager] Socket error: $error');
      
      // Don't update state if already trying to reconnect
      if (!state.isReconnecting) {
        state = SocketConnectionState.error(error);
      }
      _scheduleReconnect();
    });

    // Socket reconnect attempt
    socketService.on('reconnect', (_) {
      _log.i('[SocketConnectionManager] Reconnect successful');
      state = const SocketConnectionState.connected();
      _reconnectAttempts = 0;
      _currentBackoff = _initialBackoff;
    });

    // Socket reconnect error
    socketService.on('reconnect_error', (data) {
      final error =
          (data is Map<String, dynamic> ? data['message'] : null) ??
              'Reconnect failed';
      _log.w('[SocketConnectionManager] Reconnect error: $error');
      _scheduleReconnect();
    });
  }

  /// Schedule reconnection with exponential backoff
  void _scheduleReconnect() {
    if (state.isDisconnected && _reconnectAttempts > 0) {
      // User intentionally disconnected, don't auto-reconnect
      return;
    }

    _cancelReconnectTimer();
    
    _reconnectAttempts++;
    
    // Calculate backoff duration with exponential falloff
    final backoffMs = (_initialBackoff.inMilliseconds * 
        (pow(_backoffMultiplier, _reconnectAttempts - 1))).toInt();
    _currentBackoff = Duration(
      milliseconds: backoffMs > _maxBackoff.inMilliseconds 
        ? _maxBackoff.inMilliseconds 
        : backoffMs
    );

    _log.i('[SocketConnectionManager] Scheduling reconnect attempt $_reconnectAttempts '
        'in ${_currentBackoff.inSeconds}s');
    
    state = SocketConnectionState.reconnecting(
      attempt: _reconnectAttempts,
      nextRetryIn: _currentBackoff,
    );

    _reconnectTimer = Timer(_currentBackoff, () {
      _log.i('[SocketConnectionManager] Attempting reconnect #$_reconnectAttempts');
      socketService.connect().catchError((e) {
        _log.e('[SocketConnectionManager] Reconnect attempt failed: $e');
        _scheduleReconnect();
      });
    });
  }

  /// Cancel any pending reconnect timer
  void _cancelReconnectTimer() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
  }

  @override
  void dispose() {
    _cancelReconnectTimer();
    super.dispose();
  }
}

// Helper to compute power for backoff
double pow(double base, int exponent) {
  double result = 1;
  for (int i = 0; i < exponent; i++) {
    result *= base;
  }
  return result;
}

/// Riverpod provider for socket connection manager
final socketConnectionManagerProvider =
    StateNotifierProvider<SocketConnectionManager, SocketConnectionState>((ref) {
  final socketService = ref.watch(socketServiceProvider);
  return SocketConnectionManager(socketService: socketService);
});

/// Convenience provider: is socket connected?
final socketIsConnectedProvider = Provider<bool>((ref) {
  final state = ref.watch(socketConnectionManagerProvider);
  return state.isConnected;
});

/// Convenience provider: is socket reconnecting?
final socketIsReconnectingProvider = Provider<bool>((ref) {
  final state = ref.watch(socketConnectionManagerProvider);
  return state.isReconnecting;
});

/// Convenience provider: socket connection state for UI display
final socketStatusProvider = Provider<String>((ref) {
  final state = ref.watch(socketConnectionManagerProvider);
  
  return state.maybeWhen(
    connected: () => 'Connected',
    disconnected: (reason) => reason != null ? 'Disconnected: $reason' : 'Disconnected',
    connecting: () => 'Connecting...',
    reconnecting: (attempt, nextRetryIn) =>
        'Reconnecting (attempt $attempt, retry in ${nextRetryIn.inSeconds}s)',
    error: (message) => 'Connection Error: $message',
    orElse: () => 'Disconnected',
  );
});
