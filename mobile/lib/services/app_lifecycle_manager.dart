import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import 'socket_connection_manager.dart';
import 'playback_session_recovery.dart';

final _log = Logger();

/// Manages app lifecycle events (foreground/background/resumed/paused)
/// and orchestrates socket connection and playback recovery accordingly
class AppLifecycleManager extends WidgetsBindingObserver {
  final Ref ref;
  AppLifecycleState? _lastState;
  String? _currentUserId;

  AppLifecycleManager({required this.ref});

  /// Initialize lifecycle management with current user info
  void initialize({required String userId}) {
    _currentUserId = userId;
    WidgetsBinding.instance.addObserver(this);
    _log.i('[AppLifecycleManager] Initialized with userId: $userId');
  }

  void register() {
    WidgetsBinding.instance.addObserver(this);
    _log.i('[AppLifecycleManager] Registered observer');
  }

  void unregister() {
    WidgetsBinding.instance.removeObserver(this);
    _log.i('[AppLifecycleManager] Unregistered observer');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _log.i('[AppLifecycleManager] State transition: $_lastState -> $state');
    _lastState = state;

    switch (state) {
      case AppLifecycleState.resumed:
        _handleAppResumed();
        break;
      case AppLifecycleState.paused:
        _handleAppPaused();
        break;
      case AppLifecycleState.detached:
        _handleAppDetached();
        break;
      case AppLifecycleState.hidden:
        // Handle application hidden (new state in recent Flutter versions)
        _handleAppPaused();
        break;
      case AppLifecycleState.inactive:
        // Transitional state, no action needed for socket
        break;
    }
  }

  void _handleAppResumed() {
    _log.i('[AppLifecycleManager] App resumed - checking socket and playback recovery');

    // Check if socket needs reconnection
    final connectionManager = ref.read(socketConnectionManagerProvider.notifier);
    final connectionState = ref.read(socketConnectionManagerProvider);
    
    if (!connectionState.isConnected && !connectionState.isConnecting) {
      _log.i('[AppLifecycleManager] Socket not connected, attempting to reconnect');
      if (_currentUserId != null) {
        connectionManager.connect(userId: _currentUserId!).catchError((e) {
          _log.e('[AppLifecycleManager] Reconnect failed: $e');
        });
      }
    }

    // Trigger playback session recovery if needed
    final recoveryManager = ref.read(playbackSessionRecoveryProvider.notifier);
    final recoveryState = ref.read(playbackSessionRecoveryProvider);
    
    if (recoveryState.isActiveSession && connectionState.isConnected) {
      _log.i('[AppLifecycleManager] Active playback session found, attempting recovery');
      recoveryManager.attemptRecovery();
    }
  }

  void _handleAppPaused() {
    _log.i('[AppLifecycleManager] App paused - keeping socket connected for events');
    // Keep socket connection alive; don't disconnect on pause
    // This allows receiving real-time updates even when app is backgrounded
    // On some platforms, long-lived sockets may use battery; this is acceptable
    // for a music/social app's real-time behavior
  }

  void _handleAppDetached() {
    _log.i('[AppLifecycleManager] App detached - closing connections');
    final connectionManager = ref.read(socketConnectionManagerProvider.notifier);
    connectionManager.disconnect();
  }
}

/// Riverpod provider for app lifecycle manager (singleton)
final appLifecycleManagerProvider = Provider<AppLifecycleManager>((ref) {
  return AppLifecycleManager(ref: ref);
});

/// Initialize app lifecycle management with user ID
/// Call this in main.dart or when user logs in
Future<void> initializeAppLifecycle(WidgetRef ref, String? userId) async {
  final manager = ref.read(appLifecycleManagerProvider);
  if (userId != null) {
    manager.initialize(userId: userId);
  }
  manager.register();
  _log.i('[initializeAppLifecycle] App lifecycle monitoring started');
}

/// Cleanup app lifecycle management - call in dispose if needed
void disposeAppLifecycle(WidgetRef ref) {
  final manager = ref.read(appLifecycleManagerProvider);
  manager.unregister();
  _log.i('[disposeAppLifecycle] App lifecycle monitoring stopped');
}
