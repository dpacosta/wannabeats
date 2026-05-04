import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import '../services/auth_service.dart';
import '../services/api_client.dart';

final _log = Logger();

/// Auth bootstrap state for app startup
enum AuthBootstrapState {
  initial,
  checking,
  authenticated,
  unauthenticated,
  error,
}

/// Service for restoring authentication on app launch
class AuthBootstrapService extends StateNotifier<AuthBootstrapState> {
  final AuthService authService;
  final ApiClient apiClient;

  AuthBootstrapService({
    required this.authService,
    required this.apiClient,
  }) : super(AuthBootstrapState.initial);

  /// Check if stored JWT exists and is valid; restore session if so
  Future<bool> checkAndRestoreAuth() async {
    state = AuthBootstrapState.checking;

    try {
      // Try to read stored token
      final token = await apiClient.getToken();

      if (token == null) {
        _log.i('[AuthBootstrap] No stored token found');
        state = AuthBootstrapState.unauthenticated;
        return false;
      }

      _log.i('[AuthBootstrap] Found stored token, validating...');

      // Call /api/v1/auth/me to validate token and restore session
      try {
        final response = await apiClient.get('/api/v1/auth/me');

        if (response.statusCode == 200) {
          _log.i('[AuthBootstrap] Token valid, session restored');
          
          // Restore auth state from the profile response
          await authService.refreshToken();
          
          state = AuthBootstrapState.authenticated;
          return true;
        } else if (response.statusCode == 401) {
          _log.i('[AuthBootstrap] Token invalid (401), clearing storage');
          await apiClient.clearToken();
          state = AuthBootstrapState.unauthenticated;
          return false;
        } else {
          throw Exception('Unexpected status: ${response.statusCode}');
        }
      } on AuthException catch (e) {
        _log.w('[AuthBootstrap] Auth error during validation: $e');
        await apiClient.clearToken();
        state = AuthBootstrapState.unauthenticated;
        return false;
      } catch (e) {
        _log.w('[AuthBootstrap] Validation failed: $e, attempting refresh');
        
        // Try to refresh the token
        try {
          await authService.refreshToken();
          _log.i('[AuthBootstrap] Token refreshed successfully');
          state = AuthBootstrapState.authenticated;
          return true;
        } catch (refreshError) {
          _log.e('[AuthBootstrap] Refresh also failed: $refreshError');
          await apiClient.clearToken();
          state = AuthBootstrapState.unauthenticated;
          return false;
        }
      }
    } catch (e) {
      _log.e('[AuthBootstrap] Unexpected error: $e');
      state = AuthBootstrapState.error;
      return false;
    }
  }

  /// Reset bootstrap state
  void reset() {
    state = AuthBootstrapState.initial;
  }
}

/// Riverpod provider for auth bootstrap
final authBootstrapProvider =
    StateNotifierProvider<AuthBootstrapService, AuthBootstrapState>((ref) {
  final authService = ref.watch(authServiceProvider.notifier);
  final apiClient = ref.watch(apiClientProvider);
  return AuthBootstrapService(
    authService: authService,
    apiClient: apiClient,
  );
});

/// Convenience provider: is bootstrap complete?
final authBootstrapCompleteProvider = Provider<bool>((ref) {
  final state = ref.watch(authBootstrapProvider);
  return state != AuthBootstrapState.initial && state != AuthBootstrapState.checking;
});

/// Convenience provider: is user authenticated after bootstrap?
final authBootstrapAuthenticatedProvider = Provider<bool>((ref) {
  final state = ref.watch(authBootstrapProvider);
  return state == AuthBootstrapState.authenticated;
});

/// Convenience provider: did bootstrap have an error?
final authBootstrapErrorProvider = Provider<bool>((ref) {
  final state = ref.watch(authBootstrapProvider);
  return state == AuthBootstrapState.error;
});
