// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AdPolicyImpl _$$AdPolicyImplFromJson(Map<String, dynamic> json) =>
    _$AdPolicyImpl(
      adsEnabled: json['adsEnabled'] as bool,
      maxAdsPerHour: (json['maxAdsPerHour'] as num).toInt(),
      policyVersion: json['policyVersion'] as String,
      effectiveFrom: json['effectiveFrom'] as String,
    );

Map<String, dynamic> _$$AdPolicyImplToJson(_$AdPolicyImpl instance) =>
    <String, dynamic>{
      'adsEnabled': instance.adsEnabled,
      'maxAdsPerHour': instance.maxAdsPerHour,
      'policyVersion': instance.policyVersion,
      'effectiveFrom': instance.effectiveFrom,
    };

_$MonetizationContextImpl _$$MonetizationContextImplFromJson(
        Map<String, dynamic> json) =>
    _$MonetizationContextImpl(
      tier: json['tier'] as String,
      adPolicy: AdPolicy.fromJson(json['adPolicy'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$MonetizationContextImplToJson(
        _$MonetizationContextImpl instance) =>
    <String, dynamic>{
      'tier': instance.tier,
      'adPolicy': instance.adPolicy,
    };

_$ExternalProfileImpl _$$ExternalProfileImplFromJson(
        Map<String, dynamic> json) =>
    _$ExternalProfileImpl(
      id: json['id'] as String,
      displayName: json['displayName'] as String,
      email: json['email'] as String,
      country: json['country'] as String?,
      externalUrls: json['externalUrls'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$$ExternalProfileImplToJson(
        _$ExternalProfileImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'displayName': instance.displayName,
      'email': instance.email,
      'country': instance.country,
      'externalUrls': instance.externalUrls,
    };

_$SpotifyProfileImpl _$$SpotifyProfileImplFromJson(Map<String, dynamic> json) =>
    _$SpotifyProfileImpl(
      id: json['id'] as String,
      displayName: json['displayName'] as String,
      email: json['email'] as String,
      country: json['country'] as String?,
      externalUrls: json['externalUrls'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$$SpotifyProfileImplToJson(
        _$SpotifyProfileImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'displayName': instance.displayName,
      'email': instance.email,
      'country': instance.country,
      'externalUrls': instance.externalUrls,
    };

_$AuthResponseImpl _$$AuthResponseImplFromJson(Map<String, dynamic> json) =>
    _$AuthResponseImpl(
      accessToken: json['accessToken'] as String,
      expiresIn: (json['expiresIn'] as num).toInt(),
      userId: json['userId'] as String,
      provider: json['provider'] as String?,
      externalProfile: json['externalProfile'] == null
          ? null
          : ExternalProfile.fromJson(
              json['externalProfile'] as Map<String, dynamic>),
      spotifyProfile: json['spotifyProfile'] == null
          ? null
          : SpotifyProfile.fromJson(
              json['spotifyProfile'] as Map<String, dynamic>),
      monetization: json['monetization'] == null
          ? null
          : MonetizationContext.fromJson(
              json['monetization'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$AuthResponseImplToJson(_$AuthResponseImpl instance) =>
    <String, dynamic>{
      'accessToken': instance.accessToken,
      'expiresIn': instance.expiresIn,
      'userId': instance.userId,
      'provider': instance.provider,
      'externalProfile': instance.externalProfile,
      'spotifyProfile': instance.spotifyProfile,
      'monetization': instance.monetization,
    };

_$RefreshAuthResponseImpl _$$RefreshAuthResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$RefreshAuthResponseImpl(
      accessToken: json['accessToken'] as String,
      expiresIn: (json['expiresIn'] as num).toInt(),
      monetization: json['monetization'] == null
          ? null
          : MonetizationContext.fromJson(
              json['monetization'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$RefreshAuthResponseImplToJson(
        _$RefreshAuthResponseImpl instance) =>
    <String, dynamic>{
      'accessToken': instance.accessToken,
      'expiresIn': instance.expiresIn,
      'monetization': instance.monetization,
    };

_$LoginUrlResponseImpl _$$LoginUrlResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$LoginUrlResponseImpl(
      authUrl: json['authUrl'] as String,
    );

Map<String, dynamic> _$$LoginUrlResponseImplToJson(
        _$LoginUrlResponseImpl instance) =>
    <String, dynamic>{
      'authUrl': instance.authUrl,
    };
