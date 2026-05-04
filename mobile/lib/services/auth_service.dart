import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import '../models/auth.dart';
import '../config/app_config.dart';
import 'api_client.dart';

/// Auth service notifier using Riverpod
class AuthService extends StateNotifier<AuthState> {
  final ApiClient apiClient;

  AuthService({required this.apiClient}) : super(const AuthState.initial());

  /// Initiate Spotify OAuth login flow
  Future<void> loginWithSpotify() async {
    state = const AuthState.loading();
    try {
      // Call backend to get OAuth URL
      final response = await apiClient.get('/api/v1/auth/login');
      if (response.statusCode != 200) {
        throw Exception('Failed to get auth URL: ${response.body}');
      }

      final loginUrlResponse = LoginUrlResponse.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );

      // Launch WebView for Spotify OAuth
      final result = await FlutterWebAuth2.authenticate(
        url: loginUrlResponse.authUrl,
        callbackUrlScheme: Uri.parse(AppConfig.spotifyRedirectUri).scheme,
      );

      // Parse the callback URL to extract code and state
      final uri = Uri.parse(result);
      final code = uri.queryParameters['code'];
      final queryState = uri.queryParameters['state'];

      if (code == null || queryState == null) {
        throw Exception('Missing code or state from callback');
      }

      // Exchange code for JWT token
      final callbackResponse = await apiClient.post(
        '/api/v1/auth/callback',
        body: {
          'code': code,
          'state': queryState,
        },
      );

      if (callbackResponse.statusCode != 200) {
        throw Exception('Auth callback failed: ${callbackResponse.body}');
      }

      final callbackJson = jsonDecode(callbackResponse.body) as Map<String, dynamic>;
      final authResponse = AuthResponse.fromJson(callbackJson);

      // Store token and update state
      await apiClient.setToken(authResponse.accessToken);
      state = AuthState.authenticated(
        accessToken: authResponse.accessToken,
        userId: authResponse.userId,
        externalProfile: authResponse.externalProfile,
        spotifyProfile: authResponse.spotifyProfile,
        provider: authResponse.provider,
        monetization: authResponse.monetization,
      );
    } catch (e) {
      state = AuthState.error(message: e.toString());
    }
  }

  /// Refresh JWT token
  Future<void> refreshToken() async {
    try {
      final response = await apiClient.post('/api/v1/auth/refresh', body: {});

      if (response.statusCode != 200) {
        throw Exception('Token refresh failed: ${response.body}');
      }

      final refreshJson = jsonDecode(response.body) as Map<String, dynamic>;
      final refreshResponse = RefreshAuthResponse.fromJson(refreshJson);

      await apiClient.setToken(refreshResponse.accessToken);

      // Update state with new token
      state = state.maybeWhen(
        authenticated: (_, userId, externalProfile, spotifyProfile, provider, monetization) => AuthState.authenticated(
          accessToken: refreshResponse.accessToken,
          userId: userId,
          externalProfile: externalProfile,
          spotifyProfile: spotifyProfile,
          provider: provider,
          monetization: refreshResponse.monetization ?? monetization,
        ),
        orElse: () => state,
      );
    } catch (e) {
      state = AuthState.error(message: e.toString());
    }
  }

  /// Logout and clear stored token
  Future<void> logout() async {
    try {
      await apiClient.post('/api/v1/auth/logout', body: {});
      await apiClient.clearToken();
      state = const AuthState.initial();
    } catch (e) {
      state = AuthState.error(message: e.toString());
    }
  }
}

/// Riverpod StateNotifier provider for auth service
final authServiceProvider =
    StateNotifierProvider<AuthService, AuthState>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthService(apiClient: apiClient);
});

/// Convenience selector for auth state
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authServiceProvider);
  return authState.maybeWhen(authenticated: (_, __, ___, ____, _____, ______) => true, orElse: () => false);
});

/// Convenience selector for current user ID
final userIdProvider = Provider<String?>((ref) {
  final authState = ref.watch(authServiceProvider);
  return authState.maybeWhen(authenticated: (_, userId, ___, ____, _____, ______) => userId, orElse: () => null);
});

/// Convenience selector for external profile (provider-neutral)
final externalProfileProvider = Provider<ExternalProfile?>((ref) {
  final authState = ref.watch(authServiceProvider);
  return authState.maybeWhen(
    authenticated: (_, __, externalProfile, spotifyProfile, ___, ____) => externalProfile ?? 
        (spotifyProfile != null ? ExternalProfile(
          id: spotifyProfile.id,
          displayName: spotifyProfile.displayName,
          email: spotifyProfile.email,
          country: spotifyProfile.country,
          externalUrls: spotifyProfile.externalUrls,
        ) : null),
    orElse: () => null,
  );
});

/// Hidden monetization metadata from backend (no current UI exposure)
final monetizationContextProvider = Provider<MonetizationContext?>((ref) {
  final authState = ref.watch(authServiceProvider);
  return authState.maybeWhen(authenticated: (_, __, ___, ____, _____, monetization) => monetization, orElse: () => null);
});
