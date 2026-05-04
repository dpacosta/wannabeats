import 'dart:convert';
import 'package:logger/logger.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/station.dart';
import 'api_client.dart';

final _log = Logger();

/// Stations service for managing station data
class StationsService extends StateNotifier<List<Station>> {
  final ApiClient apiClient;

  StationsService({required this.apiClient}) : super([]);

  /// Fetch all stations for current user
  Future<void> fetchStations({int limit = 50, int offset = 0}) async {
    try {
      final response = await apiClient.get(
        '/api/v1/stations?limit=$limit&offset=$offset',
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to fetch stations: ${response.body}');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final stationsList = (data['data'] as List)
          .map((s) => Station.fromJson(s as Map<String, dynamic>))
          .toList();

      state = stationsList;
    } catch (e) {
      _log.e('[StationsService] Error fetching stations: $e');
      rethrow;
    }
  }

  /// Get single station by ID
  Future<Station> getStationById(String stationId) async {
    try {
      final response = await apiClient.get('/api/v1/stations/$stationId');

      if (response.statusCode != 200) {
        throw Exception('Failed to fetch station: ${response.body}');
      }

      return Station.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } catch (e) {
      _log.e('[StationsService] Error fetching station: $e');
      rethrow;
    }
  }

  /// Create new station
  Future<Station> createStation({
    required String name,
    required String description,
    required String genre,
    required String vibe,
    required String mood,
    required List<String> hostIds,
  }) async {
    try {
      final response = await apiClient.post(
        '/api/v1/stations',
        body: {
          'name': name,
          'description': description,
          'genre': genre,
          'vibe': vibe,
          'mood': mood,
          'hostIds': hostIds,
        },
      );

      if (response.statusCode != 201 && response.statusCode != 200) {
        throw Exception('Failed to create station: ${response.body}');
      }

      final station = Station.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );

      // Update state with new station
      state = [...state, station];
      return station;
    } catch (e) {
      _log.e('[StationsService] Error creating station: $e');
      rethrow;
    }
  }

  /// Generate first-run starter stations based on the authenticated user profile.
  Future<List<Station>> generateStarterStations({
    int count = 3,
    String? idempotencyKey,
    String moodInfluence = 'balanced',
  }) async {
    try {
      final response = await apiClient.post(
        '/api/v1/stations/generate-starters',
        body: {
          'count': count,
          if (idempotencyKey != null) 'idempotencyKey': idempotencyKey,
          'moodInfluence': moodInfluence,
        },
      );

      if (response.statusCode != 201 && response.statusCode != 200) {
        throw Exception('Failed to generate starter stations: ${response.body}');
      }

      final decoded = jsonDecode(response.body);
      final payload = decoded is Map<String, dynamic>
          ? decoded['data']
          : decoded;

      final stationsList = (payload as List)
          .map((s) => Station.fromJson(s as Map<String, dynamic>))
          .toList();

      state = stationsList;
      return stationsList;
    } catch (e) {
      _log.e('[StationsService] Error generating starter stations: $e');
      rethrow;
    }
  }
}

/// Riverpod provider for stations service
final stationsServiceProvider =
    StateNotifierProvider<StationsService, List<Station>>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return StationsService(apiClient: apiClient);
});
