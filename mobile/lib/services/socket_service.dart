import 'package:logger/logger.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_config.dart';
import 'api_client.dart';

final _log = Logger();

/// Socket.IO WebSocket service
class SocketService {
  late io.Socket socket;
  final ApiClient apiClient;
  bool _isConnected = false;
  String? _currentUserId;
  Function? _onReconnectCallback;

  SocketService({required this.apiClient});

  /// Connect to WebSocket server with optional user ID
  /// If userId is null, reconnects with previously stored userId
  Future<void> connect([String? userId]) async {
    // Store or reuse userId
    if (userId != null) {
      _currentUserId = userId;
    } else if (_currentUserId == null) {
      throw Exception('Socket connect requires userId or previous connection');
    }

    try {
      socket = io.io(
        AppConfig.getSocketBaseUrl(),
        io.OptionBuilder()
            .setTransports(['websocket'])
            .disableAutoConnect()
            .build(),
      );

      // Connection event handlers
      socket.onConnect((_) {
        _isConnected = true;
        _log.i('[Socket] Connected');
      });

      socket.onConnectError((error) {
        _log.w('[Socket] Connection error: $error');
      });

      socket.onError((error) {
        _log.e('[Socket] Error: $error');
      });

      socket.onDisconnect((_) {
        _isConnected = false;
        _log.i('[Socket] Disconnected');
      });

      // Auto-reconnect with exponential backoff
      socket.onReconnect((_) {
        _log.i('[Socket] Reconnected');
        // Call reconnect callback if registered (e.g., for playback service to attempt recovery)
        _onReconnectCallback?.call();
      });

      socket.onReconnectError((error) {
        _log.w('[Socket] Reconnect error: $error');
      });

      socket.connect();
    } catch (e) {
      _log.e('[Socket] Connection failed: $e');
      rethrow;
    }
  }

  /// Register callback to be called when socket reconnects
  void setReconnectCallback(Function callback) {
    _onReconnectCallback = callback;
  }

  /// Clear reconnect callback
  void clearReconnectCallback() {
    _onReconnectCallback = null;
  }

  /// Disconnect from WebSocket server
  Future<void> disconnect() async {
    if (_isConnected) {
      socket.disconnect();
      _isConnected = false;
    }
  }

  /// Emit event to server
  void emit(String event, [dynamic data]) {
    if (_isConnected) {
      socket.emit(event, data);
    }
  }

  /// Listen to server event
  void on(String event, Function(dynamic) callback) {
    socket.on(event, callback);
  }

  /// Stop listening to server event
  void off(String event) {
    socket.off(event);
  }

  /// Check if connected
  bool get isConnected => _isConnected;
}

/// Riverpod provider for socket service
final socketServiceProvider = Provider<SocketService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return SocketService(apiClient: apiClient);
});
