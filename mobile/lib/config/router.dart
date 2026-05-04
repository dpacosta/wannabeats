import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/onboarding_screen.dart';
import '../screens/auth/post_login_gate_screen.dart';
import '../screens/stations/stations_list_screen.dart';
import '../screens/stations/station_detail_screen.dart';
import '../screens/stations/create_station_screen.dart';
import '../screens/playback/playback_screen.dart';
import '../services/auth_bootstrap_service.dart';
import '../widgets/auth_guard.dart';
import '../widgets/splash_screen.dart';

final _log = Logger();

String? resolveAuthRedirect({
  required bool bootstrapComplete,
  required bool isAuthenticated,
  required String matchedLocation,
}) {
  if (!bootstrapComplete) {
    return null;
  }

  if (!isAuthenticated &&
      matchedLocation != '/login' &&
      !matchedLocation.startsWith('/login')) {
    return '/login';
  }

  if (isAuthenticated && matchedLocation == '/login') {
    return '/post-login';
  }

  return null;
}

String resolveInitialLocation(
  AuthBootstrapState bootstrapState,
  bool isAuthenticated,
) {
  if (bootstrapState == AuthBootstrapState.checking ||
      bootstrapState == AuthBootstrapState.initial) {
    return '/splash';
  }

  if (isAuthenticated) {
    return '/stations';
  }

  return '/login';
}

/// Navigation router as Riverpod provider for auth-aware routing
final goRouterProvider = Provider<GoRouter>((ref) {
  // Watch auth bootstrap state to rebuild router on changes
  final bootstrapState = ref.watch(authBootstrapProvider);
  final isAuthenticated = ref.watch(authBootstrapAuthenticatedProvider);
  final bootstrapComplete = ref.watch(authBootstrapCompleteProvider);

  return GoRouter(
    debugLogDiagnostics: true,
    // Start at splash during bootstrap, then navigate to login or stations
    initialLocation: resolveInitialLocation(bootstrapState, isAuthenticated),
    redirect: (context, state) {
      final redirectTarget = resolveAuthRedirect(
        bootstrapComplete: bootstrapComplete,
        isAuthenticated: isAuthenticated,
        matchedLocation: state.matchedLocation,
      );

      if (redirectTarget == '/login') {
        _log.i('[Router] Not authenticated, redirecting to /login from ${state.matchedLocation}');
      } else if (redirectTarget == '/post-login') {
        _log.i('[Router] Already authenticated, redirecting to /post-login from /login');
      }

      return redirectTarget;
    },
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) => '/splash',
      ),
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SmartSplashScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const AuthGuard(
          requireAuth: false,
          child: LoginScreen(),
        ),
      ),
      GoRoute(
        path: '/post-login',
        name: 'post-login',
        builder: (context, state) => const AuthGuard(
          requireAuth: true,
          child: PostLoginGateScreen(),
        ),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const AuthGuard(
          requireAuth: true,
          child: OnboardingScreen(),
        ),
      ),
      GoRoute(
        path: '/stations/create',
        name: 'create-station',
        builder: (context, state) => const AuthGuard(
          requireAuth: true,
          child: CreateStationScreen(),
        ),
      ),
      GoRoute(
        path: '/stations',
        name: 'stations',
        builder: (context, state) => const AuthGuard(
          requireAuth: true,
          child: StationsListScreen(),
        ),
        routes: [
          GoRoute(
            path: ':stationId',
            name: 'station-detail',
            builder: (context, state) {
              final stationId = state.pathParameters['stationId']!;
              return AuthGuard(
                requireAuth: true,
                child: StationDetailScreen(stationId: stationId),
              );
            },
            routes: [
              GoRoute(
                path: 'playback',
                name: 'playback',
                builder: (context, state) {
                  final stationId = state.pathParameters['stationId']!;
                  return AuthGuard(
                    requireAuth: true,
                    child: PlaybackScreen(stationId: stationId),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Route not found: ${state.matchedLocation}'),
      ),
    ),
  );
});

