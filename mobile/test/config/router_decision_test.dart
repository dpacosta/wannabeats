import 'package:flutter_test/flutter_test.dart';
import 'package:wannabeats_mobile/config/router.dart';
import 'package:wannabeats_mobile/services/auth_bootstrap_service.dart';

void main() {
  group('resolveAuthRedirect', () {
    test('returns null when bootstrap is incomplete', () {
      final result = resolveAuthRedirect(
        bootstrapComplete: false,
        isAuthenticated: false,
        matchedLocation: '/stations',
      );

      expect(result, isNull);
    });

    test('redirects unauthenticated protected route to login', () {
      final result = resolveAuthRedirect(
        bootstrapComplete: true,
        isAuthenticated: false,
        matchedLocation: '/stations',
      );

      expect(result, '/login');
    });

    test('does not redirect unauthenticated login route', () {
      final result = resolveAuthRedirect(
        bootstrapComplete: true,
        isAuthenticated: false,
        matchedLocation: '/login',
      );

      expect(result, isNull);
    });

    test('redirects authenticated login route to post-login gate', () {
      final result = resolveAuthRedirect(
        bootstrapComplete: true,
        isAuthenticated: true,
        matchedLocation: '/login',
      );

      expect(result, '/post-login');
    });
  });

  group('resolveInitialLocation', () {
    test('returns splash while bootstrap is initial/checking', () {
      expect(
        resolveInitialLocation(AuthBootstrapState.initial, false),
        '/splash',
      );
      expect(
        resolveInitialLocation(AuthBootstrapState.checking, true),
        '/splash',
      );
    });

    test('returns stations for authenticated completed bootstrap', () {
      final result = resolveInitialLocation(AuthBootstrapState.authenticated, true);
      expect(result, '/stations');
    });

    test('returns login for unauthenticated completed bootstrap', () {
      final result = resolveInitialLocation(AuthBootstrapState.unauthenticated, false);
      expect(result, '/login');
    });
  });
}
