import 'package:freezed_annotation/freezed_annotation.dart';

part 'station.freezed.dart';
part 'station.g.dart';

/// Host personality for a station
@freezed
class Host with _$Host {
  const factory Host({
    required String id,
    required String name,
    required String personality,
    String? voiceProfileId,
    String? imageUrl,
  }) = _Host;

  factory Host.fromJson(Map<String, dynamic> json) => _$HostFromJson(json);
}

/// Station model from backend
@freezed
class Station with _$Station {
  const factory Station({
    required String id,
    required String userId,
    required String name,
    required String description,
    required String genre,
    required String vibe,
    required String mood,
    required List<Host> hosts,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(false) bool isFollowed,
    @Default(0) int followerCount,
  }) = _Station;

  factory Station.fromJson(Map<String, dynamic> json) =>
      _$StationFromJson(json);
}

/// Stations list response with pagination
@freezed
class StationsResponse with _$StationsResponse {
  const factory StationsResponse({
    required List<Station> data,
    required PaginationInfo pagination,
  }) = _StationsResponse;

  factory StationsResponse.fromJson(Map<String, dynamic> json) =>
      _$StationsResponseFromJson(json);
}

/// Pagination info
@freezed
class PaginationInfo with _$PaginationInfo {
  const factory PaginationInfo({
    required int total,
    required int limit,
    required int offset,
  }) = _PaginationInfo;

  factory PaginationInfo.fromJson(Map<String, dynamic> json) =>
      _$PaginationInfoFromJson(json);
}
