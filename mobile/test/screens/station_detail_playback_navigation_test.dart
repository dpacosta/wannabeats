import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:wannabeats_mobile/models/station.dart';
import 'package:wannabeats_mobile/screens/stations/station_detail_screen.dart';
import 'package:wannabeats_mobile/services/api_client.dart';
import 'package:wannabeats_mobile/services/stations_service.dart';

class _FakeStationsService extends StationsService {
  _FakeStationsService({required List<Station> initial})
      : super(apiClient: ApiClient()) {
    state = initial;
  }

  @override
  Future<void> fetchStations({int limit = 50, int offset = 0}) async {}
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

GoRouter _buildRouter(String stationId) {
  return GoRouter(
    initialLocation: '/stations/$stationId',
    routes: [
      GoRoute(
        path: '/stations/:stationId',
        builder: (context, state) =>
            StationDetailScreen(stationId: state.pathParameters['stationId']!),
      ),
      GoRoute(
        path: '/stations/:stationId/playback',
        builder: (context, state) => Scaffold(
          body: Text('Playback ${state.pathParameters['stationId']}'),
        ),
      ),
    ],
  );
}

void main() {
  testWidgets('play button navigates from station detail to playback route', (tester) async {
    final stationId = 'st-100';
    final router = _buildRouter(stationId);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          stationsServiceProvider.overrideWith(
            (ref) => _FakeStationsService(initial: [_sampleStation(stationId)]),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Play Station'), findsOneWidget);
    await tester.tap(find.text('Play Station'));
    await tester.pumpAndSettle();

    expect(find.text('Playback $stationId'), findsOneWidget);
  });
}
