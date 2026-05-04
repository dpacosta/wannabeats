import 'package:flutter/foundation.dart'
  show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'environment.dart';

/// Platform-aware URL configuration for local development
class AppConfig {
  static String getApiBaseUrl() {
    if (Environment.apiBaseUrl != 'http://localhost:3000') {
      return Environment.apiBaseUrl;
    }

    if (kIsWeb) {
      return 'http://localhost:3000';
    }

    // Map localhost to platform-specific addresses for local development
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000'; // Android emulator mapping
    }

    // iOS simulator and other local platforms use localhost directly
    return 'http://localhost:3000';
  }

  static String getSocketBaseUrl() {
    if (Environment.socketBaseUrl != 'ws://localhost:3000') {
      return Environment.socketBaseUrl;
    }

    if (kIsWeb) {
      return 'ws://localhost:3000';
    }

    // Map localhost to platform-specific addresses for local development
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'ws://10.0.2.2:3000'; // Android emulator mapping
    }

    // iOS simulator and other local platforms use localhost directly
    return 'ws://localhost:3000';
  }

  static String get spotifyRedirectUri {
    if (kIsWeb) {
      return '${Uri.base.origin}/callback.html';
    }
    return 'com.wannabeats.app://oauth-callback';
  }

  static const String appName = 'WannaBeats';
  static const String appVersion = '0.1.0';
}
