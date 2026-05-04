import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:wannabeats_mobile/screens/auth/post_login_gate_screen.dart';

class _StationsRouteDecider implements PostLoginRouteDecider {
  @override
  Future<String> resolveRoute() async => '/stations';
}

class _OnboardingRouteDecider implements PostLoginRouteDecider {
  @override
  Future<String> resolveRoute() async => '/onboarding';
}

class _ThrowingRouteDecider implements PostLoginRouteDecider {
  @override
  Future<String> resolveRoute() async {
    throw Exception('fetch failed');
  }
}

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: '/post-login',
    routes: [
      GoRoute(
        path: '/post-login',
        builder: (context, state) => const PostLoginGateScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const Scaffold(
          body: Text('Onboarding Home'),
        ),
      ),
      GoRoute(
        path: '/stations',
        builder: (context, state) => const Scaffold(
          body: Text('Stations Home'),
        ),
      ),
    ],
  );
}

void main() {
  testWidgets('routes to stations for returning users', (tester) async {
    final router = _buildRouter();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          postLoginRouteDeciderProvider.overrideWithValue(
            _StationsRouteDecider(),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Stations Home'), findsOneWidget);
  });

  testWidgets('routes to onboarding for first-time users', (tester) async {
    final router = _buildRouter();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          postLoginRouteDeciderProvider.overrideWithValue(
            _OnboardingRouteDecider(),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Onboarding Home'), findsOneWidget);
  });

  testWidgets('falls back to onboarding when decider throws', (tester) async {
    final router = _buildRouter();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          postLoginRouteDeciderProvider.overrideWithValue(
            _ThrowingRouteDecider(),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Onboarding Home'), findsOneWidget);
  });
}
