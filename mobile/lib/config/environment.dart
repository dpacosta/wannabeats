import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Environment configuration loaded from .env files
class Environment {
  static late final String appEnv;
  static late final String apiBaseUrl;
  static late final String socketBaseUrl;
  static late final String spotifyRedirectUri;
  static late final String logLevel;

  static Future<void> load() async {
    await dotenv.load(fileName: '.env.${_getEnv()}');

    appEnv = dotenv.env['APP_ENV'] ?? 'dev';
    apiBaseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000';
    socketBaseUrl = dotenv.env['SOCKET_BASE_URL'] ?? 'ws://localhost:3000';
    spotifyRedirectUri =
      dotenv.env['SPOTIFY_REDIRECT_URI'] ?? 'com.wannabeats.app://oauth-callback';
    logLevel = dotenv.env['LOG_LEVEL'] ?? 'debug';
  }

  static String _getEnv() {
    const String env = String.fromEnvironment('FLUTTER_APP_ENV', defaultValue: 'dev');
    return env;
  }

  static bool get isDev => appEnv == 'dev';
  static bool get isStaging => appEnv == 'staging';
  static bool get isProd => appEnv == 'prod';
}
