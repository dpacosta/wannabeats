import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:wannabeats_mobile/models/station.dart';
import 'package:wannabeats_mobile/screens/auth/onboarding_screen.dart';
import 'package:wannabeats_mobile/services/api_client.dart';
import 'package:wannabeats_mobile/services/stations_service.dart';

class _SuccessInitializer implements OnboardingStationInitializer {
  @override
  Future<void> initialize() async {}
}

class _FailingInitializer implements OnboardingStationInitializer {
  @override
  Future<void> initialize() async {
    throw Exception('generation failed');
  }
}

class _FakeStationsService extends StationsService {
  _FakeStationsService({required List<Station> initial})
      : super(apiClient: ApiClient()) {
    state = initial;
  }

  @override
  Future<void> fetchStations({int limit = 50, int offset = 0}) async {}

  @override
  Future<List<Station>> generateStarterStations({
    int count = 3,
    String? idempotencyKey,
    String moodInfluence = 'balanced',
  }) async {
    return state;
  }
}

Station _sampleStation(String id) {
  return Station(
    id: id,
    userId: 'user-1',
    name: 'Starter $id',
    description: 'Auto station',
    genre: 'indie',
    vibe: 'balanced',
    mood: 'balanced',
    hosts: const [
      Host(
        id: 'host-1',
        name: 'Ari',
        personality: 'Warm and witty',
      ),
    ],
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );
}

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/stations',
        builder: (context, state) => const Scaffold(
          body: Text('Stations Home'),
        ),
      ),
      GoRoute(
        path: '/stations/:stationId',
        builder: (context, state) => Scaffold(
          body: Text('Station Detail ${state.pathParameters['stationId']}'),
        ),
      ),
    ],
  );
}

void main() {
  testWidgets('navigates to stations when initialization succeeds', (tester) async {
    final router = _buildRouter();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingStationInitializerProvider.overrideWithValue(
            _SuccessInitializer(),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Stations Home'), findsOneWidget);
  });

  testWidgets('shows retry and skip when initialization fails', (tester) async {
    final router = _buildRouter();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingStationInitializerProvider.overrideWithValue(
            _FailingInitializer(),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Could not generate starter stations right now.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Skip for now'), findsOneWidget);
  });

  testWidgets('deep-links to first station detail when stations exist', (tester) async {
    final router = _buildRouter();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingStationInitializerProvider.overrideWithValue(
            _SuccessInitializer(),
          ),
          stationsServiceProvider.overrideWith(
            (ref) => _FakeStationsService(initial: [_sampleStation('st-1')]),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Station Detail st-1'), findsOneWidget);
  });

  testWidgets('skip navigates to stations after failure', (tester) async {
    final router = _buildRouter();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingStationInitializerProvider.overrideWithValue(
            _FailingInitializer(),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip for now'));
    await tester.pumpAndSettle();

    expect(find.text('Stations Home'), findsOneWidget);
  });
}
