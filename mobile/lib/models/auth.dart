import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth.freezed.dart';
part 'auth.g.dart';

/// Ad policy metadata for hidden monetization rollout.
@freezed
class AdPolicy with _$AdPolicy {
  const factory AdPolicy({
    required bool adsEnabled,
    required int maxAdsPerHour,
    required String policyVersion,
    required String effectiveFrom,
  }) = _AdPolicy;

  factory AdPolicy.fromJson(Map<String, dynamic> json) =>
      _$AdPolicyFromJson(json);
}

/// Monetization context returned by backend APIs.
@freezed
class MonetizationContext with _$MonetizationContext {
  const factory MonetizationContext({
    required String tier,
    required AdPolicy adPolicy,
  }) = _MonetizationContext;

  factory MonetizationContext.fromJson(Map<String, dynamic> json) =>
      _$MonetizationContextFromJson(json);
}

/// Provider-neutral external profile (recommended for new code)
@freezed
class ExternalProfile with _$ExternalProfile {
  const factory ExternalProfile({
    required String id,
    required String displayName,
    required String email,
    String? country,
    Map<String, dynamic>? externalUrls,
  }) = _ExternalProfile;

  factory ExternalProfile.fromJson(Map<String, dynamic> json) =>
      _$ExternalProfileFromJson(json);
}

/// Spotify user profile from backend (legacy, kept for backward compatibility)
@freezed
class SpotifyProfile with _$SpotifyProfile {
  const factory SpotifyProfile({
    required String id,
    required String displayName,
    required String email,
    String? country,
    Map<String, dynamic>? externalUrls,
  }) = _SpotifyProfile;

  factory SpotifyProfile.fromJson(Map<String, dynamic> json) =>
      _$SpotifyProfileFromJson(json);
}

/// Auth response from /api/v1/auth/callback and /api/v1/auth/refresh
@freezed
class AuthResponse with _$AuthResponse {
  const factory AuthResponse({
    required String accessToken,
    required int expiresIn,
    required String userId,
    String? provider,
    ExternalProfile? externalProfile,
    SpotifyProfile? spotifyProfile,
    MonetizationContext? monetization,
  }) = _AuthResponse;

  factory AuthResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseFromJson(json);
}

extension AuthResponseX on AuthResponse {
  /// Get profile from new externalProfile field (preferred) or fall back to spotifyProfile for backward compatibility.
  ExternalProfile? getProfile() {
    if (externalProfile != null) return externalProfile;
    if (spotifyProfile != null) {
      return ExternalProfile(
        id: spotifyProfile!.id,
        displayName: spotifyProfile!.displayName,
        email: spotifyProfile!.email,
        country: spotifyProfile!.country,
        externalUrls: spotifyProfile!.externalUrls,
      );
    }
    return null;
  }
}

/// Refresh token response from /api/v1/auth/refresh.
@freezed
class RefreshAuthResponse with _$RefreshAuthResponse {
  const factory RefreshAuthResponse({
    required String accessToken,
    required int expiresIn,
    MonetizationContext? monetization,
  }) = _RefreshAuthResponse;

  factory RefreshAuthResponse.fromJson(Map<String, dynamic> json) =>
      _$RefreshAuthResponseFromJson(json);
}

/// OAuth login URL response from /api/v1/auth/login
@freezed
class LoginUrlResponse with _$LoginUrlResponse {
  const factory LoginUrlResponse({
    required String authUrl,
  }) = _LoginUrlResponse;

  factory LoginUrlResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginUrlResponseFromJson(json);
}

/// Auth state in the app
@freezed
class AuthState with _$AuthState {
  const factory AuthState.initial() = _AuthStateInitial;

  const factory AuthState.loading() = _AuthStateLoading;

  const factory AuthState.authenticated({
    required String accessToken,
    required String userId,
    ExternalProfile? externalProfile,
    SpotifyProfile? spotifyProfile,
    String? provider,
    MonetizationContext? monetization,
  }) = _AuthStateAuthenticated;

  const factory AuthState.error({required String message}) = _AuthStateError;
}
