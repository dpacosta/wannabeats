// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

AdPolicy _$AdPolicyFromJson(Map<String, dynamic> json) {
  return _AdPolicy.fromJson(json);
}

/// @nodoc
mixin _$AdPolicy {
  bool get adsEnabled => throw _privateConstructorUsedError;
  int get maxAdsPerHour => throw _privateConstructorUsedError;
  String get policyVersion => throw _privateConstructorUsedError;
  String get effectiveFrom => throw _privateConstructorUsedError;

  /// Serializes this AdPolicy to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AdPolicy
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AdPolicyCopyWith<AdPolicy> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AdPolicyCopyWith<$Res> {
  factory $AdPolicyCopyWith(AdPolicy value, $Res Function(AdPolicy) then) =
      _$AdPolicyCopyWithImpl<$Res, AdPolicy>;
  @useResult
  $Res call(
      {bool adsEnabled,
      int maxAdsPerHour,
      String policyVersion,
      String effectiveFrom});
}

/// @nodoc
class _$AdPolicyCopyWithImpl<$Res, $Val extends AdPolicy>
    implements $AdPolicyCopyWith<$Res> {
  _$AdPolicyCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AdPolicy
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? adsEnabled = null,
    Object? maxAdsPerHour = null,
    Object? policyVersion = null,
    Object? effectiveFrom = null,
  }) {
    return _then(_value.copyWith(
      adsEnabled: null == adsEnabled
          ? _value.adsEnabled
          : adsEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      maxAdsPerHour: null == maxAdsPerHour
          ? _value.maxAdsPerHour
          : maxAdsPerHour // ignore: cast_nullable_to_non_nullable
              as int,
      policyVersion: null == policyVersion
          ? _value.policyVersion
          : policyVersion // ignore: cast_nullable_to_non_nullable
              as String,
      effectiveFrom: null == effectiveFrom
          ? _value.effectiveFrom
          : effectiveFrom // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AdPolicyImplCopyWith<$Res>
    implements $AdPolicyCopyWith<$Res> {
  factory _$$AdPolicyImplCopyWith(
          _$AdPolicyImpl value, $Res Function(_$AdPolicyImpl) then) =
      __$$AdPolicyImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool adsEnabled,
      int maxAdsPerHour,
      String policyVersion,
      String effectiveFrom});
}

/// @nodoc
class __$$AdPolicyImplCopyWithImpl<$Res>
    extends _$AdPolicyCopyWithImpl<$Res, _$AdPolicyImpl>
    implements _$$AdPolicyImplCopyWith<$Res> {
  __$$AdPolicyImplCopyWithImpl(
      _$AdPolicyImpl _value, $Res Function(_$AdPolicyImpl) _then)
      : super(_value, _then);

  /// Create a copy of AdPolicy
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? adsEnabled = null,
    Object? maxAdsPerHour = null,
    Object? policyVersion = null,
    Object? effectiveFrom = null,
  }) {
    return _then(_$AdPolicyImpl(
      adsEnabled: null == adsEnabled
          ? _value.adsEnabled
          : adsEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      maxAdsPerHour: null == maxAdsPerHour
          ? _value.maxAdsPerHour
          : maxAdsPerHour // ignore: cast_nullable_to_non_nullable
              as int,
      policyVersion: null == policyVersion
          ? _value.policyVersion
          : policyVersion // ignore: cast_nullable_to_non_nullable
              as String,
      effectiveFrom: null == effectiveFrom
          ? _value.effectiveFrom
          : effectiveFrom // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AdPolicyImpl implements _AdPolicy {
  const _$AdPolicyImpl(
      {required this.adsEnabled,
      required this.maxAdsPerHour,
      required this.policyVersion,
      required this.effectiveFrom});

  factory _$AdPolicyImpl.fromJson(Map<String, dynamic> json) =>
      _$$AdPolicyImplFromJson(json);

  @override
  final bool adsEnabled;
  @override
  final int maxAdsPerHour;
  @override
  final String policyVersion;
  @override
  final String effectiveFrom;

  @override
  String toString() {
    return 'AdPolicy(adsEnabled: $adsEnabled, maxAdsPerHour: $maxAdsPerHour, policyVersion: $policyVersion, effectiveFrom: $effectiveFrom)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AdPolicyImpl &&
            (identical(other.adsEnabled, adsEnabled) ||
                other.adsEnabled == adsEnabled) &&
            (identical(other.maxAdsPerHour, maxAdsPerHour) ||
                other.maxAdsPerHour == maxAdsPerHour) &&
            (identical(other.policyVersion, policyVersion) ||
                other.policyVersion == policyVersion) &&
            (identical(other.effectiveFrom, effectiveFrom) ||
                other.effectiveFrom == effectiveFrom));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, adsEnabled, maxAdsPerHour, policyVersion, effectiveFrom);

  /// Create a copy of AdPolicy
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AdPolicyImplCopyWith<_$AdPolicyImpl> get copyWith =>
      __$$AdPolicyImplCopyWithImpl<_$AdPolicyImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AdPolicyImplToJson(
      this,
    );
  }
}

abstract class _AdPolicy implements AdPolicy {
  const factory _AdPolicy(
      {required final bool adsEnabled,
      required final int maxAdsPerHour,
      required final String policyVersion,
      required final String effectiveFrom}) = _$AdPolicyImpl;

  factory _AdPolicy.fromJson(Map<String, dynamic> json) =
      _$AdPolicyImpl.fromJson;

  @override
  bool get adsEnabled;
  @override
  int get maxAdsPerHour;
  @override
  String get policyVersion;
  @override
  String get effectiveFrom;

  /// Create a copy of AdPolicy
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AdPolicyImplCopyWith<_$AdPolicyImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

MonetizationContext _$MonetizationContextFromJson(Map<String, dynamic> json) {
  return _MonetizationContext.fromJson(json);
}

/// @nodoc
mixin _$MonetizationContext {
  String get tier => throw _privateConstructorUsedError;
  AdPolicy get adPolicy => throw _privateConstructorUsedError;

  /// Serializes this MonetizationContext to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of MonetizationContext
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MonetizationContextCopyWith<MonetizationContext> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MonetizationContextCopyWith<$Res> {
  factory $MonetizationContextCopyWith(
          MonetizationContext value, $Res Function(MonetizationContext) then) =
      _$MonetizationContextCopyWithImpl<$Res, MonetizationContext>;
  @useResult
  $Res call({String tier, AdPolicy adPolicy});

  $AdPolicyCopyWith<$Res> get adPolicy;
}

/// @nodoc
class _$MonetizationContextCopyWithImpl<$Res, $Val extends MonetizationContext>
    implements $MonetizationContextCopyWith<$Res> {
  _$MonetizationContextCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MonetizationContext
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? tier = null,
    Object? adPolicy = null,
  }) {
    return _then(_value.copyWith(
      tier: null == tier
          ? _value.tier
          : tier // ignore: cast_nullable_to_non_nullable
              as String,
      adPolicy: null == adPolicy
          ? _value.adPolicy
          : adPolicy // ignore: cast_nullable_to_non_nullable
              as AdPolicy,
    ) as $Val);
  }

  /// Create a copy of MonetizationContext
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AdPolicyCopyWith<$Res> get adPolicy {
    return $AdPolicyCopyWith<$Res>(_value.adPolicy, (value) {
      return _then(_value.copyWith(adPolicy: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$MonetizationContextImplCopyWith<$Res>
    implements $MonetizationContextCopyWith<$Res> {
  factory _$$MonetizationContextImplCopyWith(_$MonetizationContextImpl value,
          $Res Function(_$MonetizationContextImpl) then) =
      __$$MonetizationContextImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String tier, AdPolicy adPolicy});

  @override
  $AdPolicyCopyWith<$Res> get adPolicy;
}

/// @nodoc
class __$$MonetizationContextImplCopyWithImpl<$Res>
    extends _$MonetizationContextCopyWithImpl<$Res, _$MonetizationContextImpl>
    implements _$$MonetizationContextImplCopyWith<$Res> {
  __$$MonetizationContextImplCopyWithImpl(_$MonetizationContextImpl _value,
      $Res Function(_$MonetizationContextImpl) _then)
      : super(_value, _then);

  /// Create a copy of MonetizationContext
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? tier = null,
    Object? adPolicy = null,
  }) {
    return _then(_$MonetizationContextImpl(
      tier: null == tier
          ? _value.tier
          : tier // ignore: cast_nullable_to_non_nullable
              as String,
      adPolicy: null == adPolicy
          ? _value.adPolicy
          : adPolicy // ignore: cast_nullable_to_non_nullable
              as AdPolicy,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$MonetizationContextImpl implements _MonetizationContext {
  const _$MonetizationContextImpl({required this.tier, required this.adPolicy});

  factory _$MonetizationContextImpl.fromJson(Map<String, dynamic> json) =>
      _$$MonetizationContextImplFromJson(json);

  @override
  final String tier;
  @override
  final AdPolicy adPolicy;

  @override
  String toString() {
    return 'MonetizationContext(tier: $tier, adPolicy: $adPolicy)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MonetizationContextImpl &&
            (identical(other.tier, tier) || other.tier == tier) &&
            (identical(other.adPolicy, adPolicy) ||
                other.adPolicy == adPolicy));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, tier, adPolicy);

  /// Create a copy of MonetizationContext
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MonetizationContextImplCopyWith<_$MonetizationContextImpl> get copyWith =>
      __$$MonetizationContextImplCopyWithImpl<_$MonetizationContextImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MonetizationContextImplToJson(
      this,
    );
  }
}

abstract class _MonetizationContext implements MonetizationContext {
  const factory _MonetizationContext(
      {required final String tier,
      required final AdPolicy adPolicy}) = _$MonetizationContextImpl;

  factory _MonetizationContext.fromJson(Map<String, dynamic> json) =
      _$MonetizationContextImpl.fromJson;

  @override
  String get tier;
  @override
  AdPolicy get adPolicy;

  /// Create a copy of MonetizationContext
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MonetizationContextImplCopyWith<_$MonetizationContextImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ExternalProfile _$ExternalProfileFromJson(Map<String, dynamic> json) {
  return _ExternalProfile.fromJson(json);
}

/// @nodoc
mixin _$ExternalProfile {
  String get id => throw _privateConstructorUsedError;
  String get displayName => throw _privateConstructorUsedError;
  String get email => throw _privateConstructorUsedError;
  String? get country => throw _privateConstructorUsedError;
  Map<String, dynamic>? get externalUrls => throw _privateConstructorUsedError;

  /// Serializes this ExternalProfile to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ExternalProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ExternalProfileCopyWith<ExternalProfile> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ExternalProfileCopyWith<$Res> {
  factory $ExternalProfileCopyWith(
          ExternalProfile value, $Res Function(ExternalProfile) then) =
      _$ExternalProfileCopyWithImpl<$Res, ExternalProfile>;
  @useResult
  $Res call(
      {String id,
      String displayName,
      String email,
      String? country,
      Map<String, dynamic>? externalUrls});
}

/// @nodoc
class _$ExternalProfileCopyWithImpl<$Res, $Val extends ExternalProfile>
    implements $ExternalProfileCopyWith<$Res> {
  _$ExternalProfileCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ExternalProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? displayName = null,
    Object? email = null,
    Object? country = freezed,
    Object? externalUrls = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      displayName: null == displayName
          ? _value.displayName
          : displayName // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      country: freezed == country
          ? _value.country
          : country // ignore: cast_nullable_to_non_nullable
              as String?,
      externalUrls: freezed == externalUrls
          ? _value.externalUrls
          : externalUrls // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ExternalProfileImplCopyWith<$Res>
    implements $ExternalProfileCopyWith<$Res> {
  factory _$$ExternalProfileImplCopyWith(_$ExternalProfileImpl value,
          $Res Function(_$ExternalProfileImpl) then) =
      __$$ExternalProfileImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String displayName,
      String email,
      String? country,
      Map<String, dynamic>? externalUrls});
}

/// @nodoc
class __$$ExternalProfileImplCopyWithImpl<$Res>
    extends _$ExternalProfileCopyWithImpl<$Res, _$ExternalProfileImpl>
    implements _$$ExternalProfileImplCopyWith<$Res> {
  __$$ExternalProfileImplCopyWithImpl(
      _$ExternalProfileImpl _value, $Res Function(_$ExternalProfileImpl) _then)
      : super(_value, _then);

  /// Create a copy of ExternalProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? displayName = null,
    Object? email = null,
    Object? country = freezed,
    Object? externalUrls = freezed,
  }) {
    return _then(_$ExternalProfileImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      displayName: null == displayName
          ? _value.displayName
          : displayName // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      country: freezed == country
          ? _value.country
          : country // ignore: cast_nullable_to_non_nullable
              as String?,
      externalUrls: freezed == externalUrls
          ? _value._externalUrls
          : externalUrls // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ExternalProfileImpl implements _ExternalProfile {
  const _$ExternalProfileImpl(
      {required this.id,
      required this.displayName,
      required this.email,
      this.country,
      final Map<String, dynamic>? externalUrls})
      : _externalUrls = externalUrls;

  factory _$ExternalProfileImpl.fromJson(Map<String, dynamic> json) =>
      _$$ExternalProfileImplFromJson(json);

  @override
  final String id;
  @override
  final String displayName;
  @override
  final String email;
  @override
  final String? country;
  final Map<String, dynamic>? _externalUrls;
  @override
  Map<String, dynamic>? get externalUrls {
    final value = _externalUrls;
    if (value == null) return null;
    if (_externalUrls is EqualUnmodifiableMapView) return _externalUrls;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  String toString() {
    return 'ExternalProfile(id: $id, displayName: $displayName, email: $email, country: $country, externalUrls: $externalUrls)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ExternalProfileImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.displayName, displayName) ||
                other.displayName == displayName) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.country, country) || other.country == country) &&
            const DeepCollectionEquality()
                .equals(other._externalUrls, _externalUrls));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, displayName, email, country,
      const DeepCollectionEquality().hash(_externalUrls));

  /// Create a copy of ExternalProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ExternalProfileImplCopyWith<_$ExternalProfileImpl> get copyWith =>
      __$$ExternalProfileImplCopyWithImpl<_$ExternalProfileImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ExternalProfileImplToJson(
      this,
    );
  }
}

abstract class _ExternalProfile implements ExternalProfile {
  const factory _ExternalProfile(
      {required final String id,
      required final String displayName,
      required final String email,
      final String? country,
      final Map<String, dynamic>? externalUrls}) = _$ExternalProfileImpl;

  factory _ExternalProfile.fromJson(Map<String, dynamic> json) =
      _$ExternalProfileImpl.fromJson;

  @override
  String get id;
  @override
  String get displayName;
  @override
  String get email;
  @override
  String? get country;
  @override
  Map<String, dynamic>? get externalUrls;

  /// Create a copy of ExternalProfile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ExternalProfileImplCopyWith<_$ExternalProfileImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SpotifyProfile _$SpotifyProfileFromJson(Map<String, dynamic> json) {
  return _SpotifyProfile.fromJson(json);
}

/// @nodoc
mixin _$SpotifyProfile {
  String get id => throw _privateConstructorUsedError;
  String get displayName => throw _privateConstructorUsedError;
  String get email => throw _privateConstructorUsedError;
  String? get country => throw _privateConstructorUsedError;
  Map<String, dynamic>? get externalUrls => throw _privateConstructorUsedError;

  /// Serializes this SpotifyProfile to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SpotifyProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SpotifyProfileCopyWith<SpotifyProfile> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SpotifyProfileCopyWith<$Res> {
  factory $SpotifyProfileCopyWith(
          SpotifyProfile value, $Res Function(SpotifyProfile) then) =
      _$SpotifyProfileCopyWithImpl<$Res, SpotifyProfile>;
  @useResult
  $Res call(
      {String id,
      String displayName,
      String email,
      String? country,
      Map<String, dynamic>? externalUrls});
}

/// @nodoc
class _$SpotifyProfileCopyWithImpl<$Res, $Val extends SpotifyProfile>
    implements $SpotifyProfileCopyWith<$Res> {
  _$SpotifyProfileCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SpotifyProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? displayName = null,
    Object? email = null,
    Object? country = freezed,
    Object? externalUrls = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      displayName: null == displayName
          ? _value.displayName
          : displayName // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      country: freezed == country
          ? _value.country
          : country // ignore: cast_nullable_to_non_nullable
              as String?,
      externalUrls: freezed == externalUrls
          ? _value.externalUrls
          : externalUrls // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SpotifyProfileImplCopyWith<$Res>
    implements $SpotifyProfileCopyWith<$Res> {
  factory _$$SpotifyProfileImplCopyWith(_$SpotifyProfileImpl value,
          $Res Function(_$SpotifyProfileImpl) then) =
      __$$SpotifyProfileImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String displayName,
      String email,
      String? country,
      Map<String, dynamic>? externalUrls});
}

/// @nodoc
class __$$SpotifyProfileImplCopyWithImpl<$Res>
    extends _$SpotifyProfileCopyWithImpl<$Res, _$SpotifyProfileImpl>
    implements _$$SpotifyProfileImplCopyWith<$Res> {
  __$$SpotifyProfileImplCopyWithImpl(
      _$SpotifyProfileImpl _value, $Res Function(_$SpotifyProfileImpl) _then)
      : super(_value, _then);

  /// Create a copy of SpotifyProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? displayName = null,
    Object? email = null,
    Object? country = freezed,
    Object? externalUrls = freezed,
  }) {
    return _then(_$SpotifyProfileImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      displayName: null == displayName
          ? _value.displayName
          : displayName // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      country: freezed == country
          ? _value.country
          : country // ignore: cast_nullable_to_non_nullable
              as String?,
      externalUrls: freezed == externalUrls
          ? _value._externalUrls
          : externalUrls // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SpotifyProfileImpl implements _SpotifyProfile {
  const _$SpotifyProfileImpl(
      {required this.id,
      required this.displayName,
      required this.email,
      this.country,
      final Map<String, dynamic>? externalUrls})
      : _externalUrls = externalUrls;

  factory _$SpotifyProfileImpl.fromJson(Map<String, dynamic> json) =>
      _$$SpotifyProfileImplFromJson(json);

  @override
  final String id;
  @override
  final String displayName;
  @override
  final String email;
  @override
  final String? country;
  final Map<String, dynamic>? _externalUrls;
  @override
  Map<String, dynamic>? get externalUrls {
    final value = _externalUrls;
    if (value == null) return null;
    if (_externalUrls is EqualUnmodifiableMapView) return _externalUrls;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  String toString() {
    return 'SpotifyProfile(id: $id, displayName: $displayName, email: $email, country: $country, externalUrls: $externalUrls)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SpotifyProfileImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.displayName, displayName) ||
                other.displayName == displayName) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.country, country) || other.country == country) &&
            const DeepCollectionEquality()
                .equals(other._externalUrls, _externalUrls));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, displayName, email, country,
      const DeepCollectionEquality().hash(_externalUrls));

  /// Create a copy of SpotifyProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SpotifyProfileImplCopyWith<_$SpotifyProfileImpl> get copyWith =>
      __$$SpotifyProfileImplCopyWithImpl<_$SpotifyProfileImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SpotifyProfileImplToJson(
      this,
    );
  }
}

abstract class _SpotifyProfile implements SpotifyProfile {
  const factory _SpotifyProfile(
      {required final String id,
      required final String displayName,
      required final String email,
      final String? country,
      final Map<String, dynamic>? externalUrls}) = _$SpotifyProfileImpl;

  factory _SpotifyProfile.fromJson(Map<String, dynamic> json) =
      _$SpotifyProfileImpl.fromJson;

  @override
  String get id;
  @override
  String get displayName;
  @override
  String get email;
  @override
  String? get country;
  @override
  Map<String, dynamic>? get externalUrls;

  /// Create a copy of SpotifyProfile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SpotifyProfileImplCopyWith<_$SpotifyProfileImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

AuthResponse _$AuthResponseFromJson(Map<String, dynamic> json) {
  return _AuthResponse.fromJson(json);
}

/// @nodoc
mixin _$AuthResponse {
  String get accessToken => throw _privateConstructorUsedError;
  int get expiresIn => throw _privateConstructorUsedError;
  String get userId => throw _privateConstructorUsedError;
  String? get provider => throw _privateConstructorUsedError;
  ExternalProfile? get externalProfile => throw _privateConstructorUsedError;
  SpotifyProfile? get spotifyProfile => throw _privateConstructorUsedError;
  MonetizationContext? get monetization => throw _privateConstructorUsedError;

  /// Serializes this AuthResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AuthResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AuthResponseCopyWith<AuthResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AuthResponseCopyWith<$Res> {
  factory $AuthResponseCopyWith(
          AuthResponse value, $Res Function(AuthResponse) then) =
      _$AuthResponseCopyWithImpl<$Res, AuthResponse>;
  @useResult
  $Res call(
      {String accessToken,
      int expiresIn,
      String userId,
      String? provider,
      ExternalProfile? externalProfile,
      SpotifyProfile? spotifyProfile,
      MonetizationContext? monetization});

  $ExternalProfileCopyWith<$Res>? get externalProfile;
  $SpotifyProfileCopyWith<$Res>? get spotifyProfile;
  $MonetizationContextCopyWith<$Res>? get monetization;
}

/// @nodoc
class _$AuthResponseCopyWithImpl<$Res, $Val extends AuthResponse>
    implements $AuthResponseCopyWith<$Res> {
  _$AuthResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AuthResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accessToken = null,
    Object? expiresIn = null,
    Object? userId = null,
    Object? provider = freezed,
    Object? externalProfile = freezed,
    Object? spotifyProfile = freezed,
    Object? monetization = freezed,
  }) {
    return _then(_value.copyWith(
      accessToken: null == accessToken
          ? _value.accessToken
          : accessToken // ignore: cast_nullable_to_non_nullable
              as String,
      expiresIn: null == expiresIn
          ? _value.expiresIn
          : expiresIn // ignore: cast_nullable_to_non_nullable
              as int,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      provider: freezed == provider
          ? _value.provider
          : provider // ignore: cast_nullable_to_non_nullable
              as String?,
      externalProfile: freezed == externalProfile
          ? _value.externalProfile
          : externalProfile // ignore: cast_nullable_to_non_nullable
              as ExternalProfile?,
      spotifyProfile: freezed == spotifyProfile
          ? _value.spotifyProfile
          : spotifyProfile // ignore: cast_nullable_to_non_nullable
              as SpotifyProfile?,
      monetization: freezed == monetization
          ? _value.monetization
          : monetization // ignore: cast_nullable_to_non_nullable
              as MonetizationContext?,
    ) as $Val);
  }

  /// Create a copy of AuthResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ExternalProfileCopyWith<$Res>? get externalProfile {
    if (_value.externalProfile == null) {
      return null;
    }

    return $ExternalProfileCopyWith<$Res>(_value.externalProfile!, (value) {
      return _then(_value.copyWith(externalProfile: value) as $Val);
    });
  }

  /// Create a copy of AuthResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SpotifyProfileCopyWith<$Res>? get spotifyProfile {
    if (_value.spotifyProfile == null) {
      return null;
    }

    return $SpotifyProfileCopyWith<$Res>(_value.spotifyProfile!, (value) {
      return _then(_value.copyWith(spotifyProfile: value) as $Val);
    });
  }

  /// Create a copy of AuthResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $MonetizationContextCopyWith<$Res>? get monetization {
    if (_value.monetization == null) {
      return null;
    }

    return $MonetizationContextCopyWith<$Res>(_value.monetization!, (value) {
      return _then(_value.copyWith(monetization: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$AuthResponseImplCopyWith<$Res>
    implements $AuthResponseCopyWith<$Res> {
  factory _$$AuthResponseImplCopyWith(
          _$AuthResponseImpl value, $Res Function(_$AuthResponseImpl) then) =
      __$$AuthResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String accessToken,
      int expiresIn,
      String userId,
      String? provider,
      ExternalProfile? externalProfile,
      SpotifyProfile? spotifyProfile,
      MonetizationContext? monetization});

  @override
  $ExternalProfileCopyWith<$Res>? get externalProfile;
  @override
  $SpotifyProfileCopyWith<$Res>? get spotifyProfile;
  @override
  $MonetizationContextCopyWith<$Res>? get monetization;
}

/// @nodoc
class __$$AuthResponseImplCopyWithImpl<$Res>
    extends _$AuthResponseCopyWithImpl<$Res, _$AuthResponseImpl>
    implements _$$AuthResponseImplCopyWith<$Res> {
  __$$AuthResponseImplCopyWithImpl(
      _$AuthResponseImpl _value, $Res Function(_$AuthResponseImpl) _then)
      : super(_value, _then);

  /// Create a copy of AuthResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accessToken = null,
    Object? expiresIn = null,
    Object? userId = null,
    Object? provider = freezed,
    Object? externalProfile = freezed,
    Object? spotifyProfile = freezed,
    Object? monetization = freezed,
  }) {
    return _then(_$AuthResponseImpl(
      accessToken: null == accessToken
          ? _value.accessToken
          : accessToken // ignore: cast_nullable_to_non_nullable
              as String,
      expiresIn: null == expiresIn
          ? _value.expiresIn
          : expiresIn // ignore: cast_nullable_to_non_nullable
              as int,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      provider: freezed == provider
          ? _value.provider
          : provider // ignore: cast_nullable_to_non_nullable
              as String?,
      externalProfile: freezed == externalProfile
          ? _value.externalProfile
          : externalProfile // ignore: cast_nullable_to_non_nullable
              as ExternalProfile?,
      spotifyProfile: freezed == spotifyProfile
          ? _value.spotifyProfile
          : spotifyProfile // ignore: cast_nullable_to_non_nullable
              as SpotifyProfile?,
      monetization: freezed == monetization
          ? _value.monetization
          : monetization // ignore: cast_nullable_to_non_nullable
              as MonetizationContext?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AuthResponseImpl implements _AuthResponse {
  const _$AuthResponseImpl(
      {required this.accessToken,
      required this.expiresIn,
      required this.userId,
      this.provider,
      this.externalProfile,
      this.spotifyProfile,
      this.monetization});

  factory _$AuthResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$AuthResponseImplFromJson(json);

  @override
  final String accessToken;
  @override
  final int expiresIn;
  @override
  final String userId;
  @override
  final String? provider;
  @override
  final ExternalProfile? externalProfile;
  @override
  final SpotifyProfile? spotifyProfile;
  @override
  final MonetizationContext? monetization;

  @override
  String toString() {
    return 'AuthResponse(accessToken: $accessToken, expiresIn: $expiresIn, userId: $userId, provider: $provider, externalProfile: $externalProfile, spotifyProfile: $spotifyProfile, monetization: $monetization)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthResponseImpl &&
            (identical(other.accessToken, accessToken) ||
                other.accessToken == accessToken) &&
            (identical(other.expiresIn, expiresIn) ||
                other.expiresIn == expiresIn) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.provider, provider) ||
                other.provider == provider) &&
            (identical(other.externalProfile, externalProfile) ||
                other.externalProfile == externalProfile) &&
            (identical(other.spotifyProfile, spotifyProfile) ||
                other.spotifyProfile == spotifyProfile) &&
            (identical(other.monetization, monetization) ||
                other.monetization == monetization));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, accessToken, expiresIn, userId,
      provider, externalProfile, spotifyProfile, monetization);

  /// Create a copy of AuthResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthResponseImplCopyWith<_$AuthResponseImpl> get copyWith =>
      __$$AuthResponseImplCopyWithImpl<_$AuthResponseImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AuthResponseImplToJson(
      this,
    );
  }
}

abstract class _AuthResponse implements AuthResponse {
  const factory _AuthResponse(
      {required final String accessToken,
      required final int expiresIn,
      required final String userId,
      final String? provider,
      final ExternalProfile? externalProfile,
      final SpotifyProfile? spotifyProfile,
      final MonetizationContext? monetization}) = _$AuthResponseImpl;

  factory _AuthResponse.fromJson(Map<String, dynamic> json) =
      _$AuthResponseImpl.fromJson;

  @override
  String get accessToken;
  @override
  int get expiresIn;
  @override
  String get userId;
  @override
  String? get provider;
  @override
  ExternalProfile? get externalProfile;
  @override
  SpotifyProfile? get spotifyProfile;
  @override
  MonetizationContext? get monetization;

  /// Create a copy of AuthResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AuthResponseImplCopyWith<_$AuthResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

RefreshAuthResponse _$RefreshAuthResponseFromJson(Map<String, dynamic> json) {
  return _RefreshAuthResponse.fromJson(json);
}

/// @nodoc
mixin _$RefreshAuthResponse {
  String get accessToken => throw _privateConstructorUsedError;
  int get expiresIn => throw _privateConstructorUsedError;
  MonetizationContext? get monetization => throw _privateConstructorUsedError;

  /// Serializes this RefreshAuthResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RefreshAuthResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RefreshAuthResponseCopyWith<RefreshAuthResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RefreshAuthResponseCopyWith<$Res> {
  factory $RefreshAuthResponseCopyWith(
          RefreshAuthResponse value, $Res Function(RefreshAuthResponse) then) =
      _$RefreshAuthResponseCopyWithImpl<$Res, RefreshAuthResponse>;
  @useResult
  $Res call(
      {String accessToken, int expiresIn, MonetizationContext? monetization});

  $MonetizationContextCopyWith<$Res>? get monetization;
}

/// @nodoc
class _$RefreshAuthResponseCopyWithImpl<$Res, $Val extends RefreshAuthResponse>
    implements $RefreshAuthResponseCopyWith<$Res> {
  _$RefreshAuthResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RefreshAuthResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accessToken = null,
    Object? expiresIn = null,
    Object? monetization = freezed,
  }) {
    return _then(_value.copyWith(
      accessToken: null == accessToken
          ? _value.accessToken
          : accessToken // ignore: cast_nullable_to_non_nullable
              as String,
      expiresIn: null == expiresIn
          ? _value.expiresIn
          : expiresIn // ignore: cast_nullable_to_non_nullable
              as int,
      monetization: freezed == monetization
          ? _value.monetization
          : monetization // ignore: cast_nullable_to_non_nullable
              as MonetizationContext?,
    ) as $Val);
  }

  /// Create a copy of RefreshAuthResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $MonetizationContextCopyWith<$Res>? get monetization {
    if (_value.monetization == null) {
      return null;
    }

    return $MonetizationContextCopyWith<$Res>(_value.monetization!, (value) {
      return _then(_value.copyWith(monetization: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$RefreshAuthResponseImplCopyWith<$Res>
    implements $RefreshAuthResponseCopyWith<$Res> {
  factory _$$RefreshAuthResponseImplCopyWith(_$RefreshAuthResponseImpl value,
          $Res Function(_$RefreshAuthResponseImpl) then) =
      __$$RefreshAuthResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String accessToken, int expiresIn, MonetizationContext? monetization});

  @override
  $MonetizationContextCopyWith<$Res>? get monetization;
}

/// @nodoc
class __$$RefreshAuthResponseImplCopyWithImpl<$Res>
    extends _$RefreshAuthResponseCopyWithImpl<$Res, _$RefreshAuthResponseImpl>
    implements _$$RefreshAuthResponseImplCopyWith<$Res> {
  __$$RefreshAuthResponseImplCopyWithImpl(_$RefreshAuthResponseImpl _value,
      $Res Function(_$RefreshAuthResponseImpl) _then)
      : super(_value, _then);

  /// Create a copy of RefreshAuthResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accessToken = null,
    Object? expiresIn = null,
    Object? monetization = freezed,
  }) {
    return _then(_$RefreshAuthResponseImpl(
      accessToken: null == accessToken
          ? _value.accessToken
          : accessToken // ignore: cast_nullable_to_non_nullable
              as String,
      expiresIn: null == expiresIn
          ? _value.expiresIn
          : expiresIn // ignore: cast_nullable_to_non_nullable
              as int,
      monetization: freezed == monetization
          ? _value.monetization
          : monetization // ignore: cast_nullable_to_non_nullable
              as MonetizationContext?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$RefreshAuthResponseImpl implements _RefreshAuthResponse {
  const _$RefreshAuthResponseImpl(
      {required this.accessToken, required this.expiresIn, this.monetization});

  factory _$RefreshAuthResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$RefreshAuthResponseImplFromJson(json);

  @override
  final String accessToken;
  @override
  final int expiresIn;
  @override
  final MonetizationContext? monetization;

  @override
  String toString() {
    return 'RefreshAuthResponse(accessToken: $accessToken, expiresIn: $expiresIn, monetization: $monetization)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RefreshAuthResponseImpl &&
            (identical(other.accessToken, accessToken) ||
                other.accessToken == accessToken) &&
            (identical(other.expiresIn, expiresIn) ||
                other.expiresIn == expiresIn) &&
            (identical(other.monetization, monetization) ||
                other.monetization == monetization));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, accessToken, expiresIn, monetization);

  /// Create a copy of RefreshAuthResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RefreshAuthResponseImplCopyWith<_$RefreshAuthResponseImpl> get copyWith =>
      __$$RefreshAuthResponseImplCopyWithImpl<_$RefreshAuthResponseImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RefreshAuthResponseImplToJson(
      this,
    );
  }
}

abstract class _RefreshAuthResponse implements RefreshAuthResponse {
  const factory _RefreshAuthResponse(
      {required final String accessToken,
      required final int expiresIn,
      final MonetizationContext? monetization}) = _$RefreshAuthResponseImpl;

  factory _RefreshAuthResponse.fromJson(Map<String, dynamic> json) =
      _$RefreshAuthResponseImpl.fromJson;

  @override
  String get accessToken;
  @override
  int get expiresIn;
  @override
  MonetizationContext? get monetization;

  /// Create a copy of RefreshAuthResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RefreshAuthResponseImplCopyWith<_$RefreshAuthResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

LoginUrlResponse _$LoginUrlResponseFromJson(Map<String, dynamic> json) {
  return _LoginUrlResponse.fromJson(json);
}

/// @nodoc
mixin _$LoginUrlResponse {
  String get authUrl => throw _privateConstructorUsedError;

  /// Serializes this LoginUrlResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of LoginUrlResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $LoginUrlResponseCopyWith<LoginUrlResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LoginUrlResponseCopyWith<$Res> {
  factory $LoginUrlResponseCopyWith(
          LoginUrlResponse value, $Res Function(LoginUrlResponse) then) =
      _$LoginUrlResponseCopyWithImpl<$Res, LoginUrlResponse>;
  @useResult
  $Res call({String authUrl});
}

/// @nodoc
class _$LoginUrlResponseCopyWithImpl<$Res, $Val extends LoginUrlResponse>
    implements $LoginUrlResponseCopyWith<$Res> {
  _$LoginUrlResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of LoginUrlResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? authUrl = null,
  }) {
    return _then(_value.copyWith(
      authUrl: null == authUrl
          ? _value.authUrl
          : authUrl // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$LoginUrlResponseImplCopyWith<$Res>
    implements $LoginUrlResponseCopyWith<$Res> {
  factory _$$LoginUrlResponseImplCopyWith(_$LoginUrlResponseImpl value,
          $Res Function(_$LoginUrlResponseImpl) then) =
      __$$LoginUrlResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String authUrl});
}

/// @nodoc
class __$$LoginUrlResponseImplCopyWithImpl<$Res>
    extends _$LoginUrlResponseCopyWithImpl<$Res, _$LoginUrlResponseImpl>
    implements _$$LoginUrlResponseImplCopyWith<$Res> {
  __$$LoginUrlResponseImplCopyWithImpl(_$LoginUrlResponseImpl _value,
      $Res Function(_$LoginUrlResponseImpl) _then)
      : super(_value, _then);

  /// Create a copy of LoginUrlResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? authUrl = null,
  }) {
    return _then(_$LoginUrlResponseImpl(
      authUrl: null == authUrl
          ? _value.authUrl
          : authUrl // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$LoginUrlResponseImpl implements _LoginUrlResponse {
  const _$LoginUrlResponseImpl({required this.authUrl});

  factory _$LoginUrlResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$LoginUrlResponseImplFromJson(json);

  @override
  final String authUrl;

  @override
  String toString() {
    return 'LoginUrlResponse(authUrl: $authUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoginUrlResponseImpl &&
            (identical(other.authUrl, authUrl) || other.authUrl == authUrl));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, authUrl);

  /// Create a copy of LoginUrlResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LoginUrlResponseImplCopyWith<_$LoginUrlResponseImpl> get copyWith =>
      __$$LoginUrlResponseImplCopyWithImpl<_$LoginUrlResponseImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$LoginUrlResponseImplToJson(
      this,
    );
  }
}

abstract class _LoginUrlResponse implements LoginUrlResponse {
  const factory _LoginUrlResponse({required final String authUrl}) =
      _$LoginUrlResponseImpl;

  factory _LoginUrlResponse.fromJson(Map<String, dynamic> json) =
      _$LoginUrlResponseImpl.fromJson;

  @override
  String get authUrl;

  /// Create a copy of LoginUrlResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LoginUrlResponseImplCopyWith<_$LoginUrlResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$AuthState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            String accessToken,
            String userId,
            ExternalProfile? externalProfile,
            SpotifyProfile? spotifyProfile,
            String? provider,
            MonetizationContext? monetization)
        authenticated,
    required TResult Function(String message) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(
            String accessToken,
            String userId,
            ExternalProfile? externalProfile,
            SpotifyProfile? spotifyProfile,
            String? provider,
            MonetizationContext? monetization)?
        authenticated,
    TResult? Function(String message)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(
            String accessToken,
            String userId,
            ExternalProfile? externalProfile,
            SpotifyProfile? spotifyProfile,
            String? provider,
            MonetizationContext? monetization)?
        authenticated,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_AuthStateInitial value) initial,
    required TResult Function(_AuthStateLoading value) loading,
    required TResult Function(_AuthStateAuthenticated value) authenticated,
    required TResult Function(_AuthStateError value) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_AuthStateInitial value)? initial,
    TResult? Function(_AuthStateLoading value)? loading,
    TResult? Function(_AuthStateAuthenticated value)? authenticated,
    TResult? Function(_AuthStateError value)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_AuthStateInitial value)? initial,
    TResult Function(_AuthStateLoading value)? loading,
    TResult Function(_AuthStateAuthenticated value)? authenticated,
    TResult Function(_AuthStateError value)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AuthStateCopyWith<$Res> {
  factory $AuthStateCopyWith(AuthState value, $Res Function(AuthState) then) =
      _$AuthStateCopyWithImpl<$Res, AuthState>;
}

/// @nodoc
class _$AuthStateCopyWithImpl<$Res, $Val extends AuthState>
    implements $AuthStateCopyWith<$Res> {
  _$AuthStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$AuthStateInitialImplCopyWith<$Res> {
  factory _$$AuthStateInitialImplCopyWith(_$AuthStateInitialImpl value,
          $Res Function(_$AuthStateInitialImpl) then) =
      __$$AuthStateInitialImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$AuthStateInitialImplCopyWithImpl<$Res>
    extends _$AuthStateCopyWithImpl<$Res, _$AuthStateInitialImpl>
    implements _$$AuthStateInitialImplCopyWith<$Res> {
  __$$AuthStateInitialImplCopyWithImpl(_$AuthStateInitialImpl _value,
      $Res Function(_$AuthStateInitialImpl) _then)
      : super(_value, _then);

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$AuthStateInitialImpl implements _AuthStateInitial {
  const _$AuthStateInitialImpl();

  @override
  String toString() {
    return 'AuthState.initial()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$AuthStateInitialImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            String accessToken,
            String userId,
            ExternalProfile? externalProfile,
            SpotifyProfile? spotifyProfile,
            String? provider,
            MonetizationContext? monetization)
        authenticated,
    required TResult Function(String message) error,
  }) {
    return initial();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(
            String accessToken,
            String userId,
            ExternalProfile? externalProfile,
            SpotifyProfile? spotifyProfile,
            String? provider,
            MonetizationContext? monetization)?
        authenticated,
    TResult? Function(String message)? error,
  }) {
    return initial?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(
            String accessToken,
            String userId,
            ExternalProfile? externalProfile,
            SpotifyProfile? spotifyProfile,
            String? provider,
            MonetizationContext? monetization)?
        authenticated,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_AuthStateInitial value) initial,
    required TResult Function(_AuthStateLoading value) loading,
    required TResult Function(_AuthStateAuthenticated value) authenticated,
    required TResult Function(_AuthStateError value) error,
  }) {
    return initial(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_AuthStateInitial value)? initial,
    TResult? Function(_AuthStateLoading value)? loading,
    TResult? Function(_AuthStateAuthenticated value)? authenticated,
    TResult? Function(_AuthStateError value)? error,
  }) {
    return initial?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_AuthStateInitial value)? initial,
    TResult Function(_AuthStateLoading value)? loading,
    TResult Function(_AuthStateAuthenticated value)? authenticated,
    TResult Function(_AuthStateError value)? error,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial(this);
    }
    return orElse();
  }
}

abstract class _AuthStateInitial implements AuthState {
  const factory _AuthStateInitial() = _$AuthStateInitialImpl;
}

/// @nodoc
abstract class _$$AuthStateLoadingImplCopyWith<$Res> {
  factory _$$AuthStateLoadingImplCopyWith(_$AuthStateLoadingImpl value,
          $Res Function(_$AuthStateLoadingImpl) then) =
      __$$AuthStateLoadingImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$AuthStateLoadingImplCopyWithImpl<$Res>
    extends _$AuthStateCopyWithImpl<$Res, _$AuthStateLoadingImpl>
    implements _$$AuthStateLoadingImplCopyWith<$Res> {
  __$$AuthStateLoadingImplCopyWithImpl(_$AuthStateLoadingImpl _value,
      $Res Function(_$AuthStateLoadingImpl) _then)
      : super(_value, _then);

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$AuthStateLoadingImpl implements _AuthStateLoading {
  const _$AuthStateLoadingImpl();

  @override
  String toString() {
    return 'AuthState.loading()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$AuthStateLoadingImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            String accessToken,
            String userId,
            ExternalProfile? externalProfile,
            SpotifyProfile? spotifyProfile,
            String? provider,
            MonetizationContext? monetization)
        authenticated,
    required TResult Function(String message) error,
  }) {
    return loading();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(
            String accessToken,
            String userId,
            ExternalProfile? externalProfile,
            SpotifyProfile? spotifyProfile,
            String? provider,
            MonetizationContext? monetization)?
        authenticated,
    TResult? Function(String message)? error,
  }) {
    return loading?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(
            String accessToken,
            String userId,
            ExternalProfile? externalProfile,
            SpotifyProfile? spotifyProfile,
            String? provider,
            MonetizationContext? monetization)?
        authenticated,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_AuthStateInitial value) initial,
    required TResult Function(_AuthStateLoading value) loading,
    required TResult Function(_AuthStateAuthenticated value) authenticated,
    required TResult Function(_AuthStateError value) error,
  }) {
    return loading(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_AuthStateInitial value)? initial,
    TResult? Function(_AuthStateLoading value)? loading,
    TResult? Function(_AuthStateAuthenticated value)? authenticated,
    TResult? Function(_AuthStateError value)? error,
  }) {
    return loading?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_AuthStateInitial value)? initial,
    TResult Function(_AuthStateLoading value)? loading,
    TResult Function(_AuthStateAuthenticated value)? authenticated,
    TResult Function(_AuthStateError value)? error,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading(this);
    }
    return orElse();
  }
}

abstract class _AuthStateLoading implements AuthState {
  const factory _AuthStateLoading() = _$AuthStateLoadingImpl;
}

/// @nodoc
abstract class _$$AuthStateAuthenticatedImplCopyWith<$Res> {
  factory _$$AuthStateAuthenticatedImplCopyWith(
          _$AuthStateAuthenticatedImpl value,
          $Res Function(_$AuthStateAuthenticatedImpl) then) =
      __$$AuthStateAuthenticatedImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {String accessToken,
      String userId,
      ExternalProfile? externalProfile,
      SpotifyProfile? spotifyProfile,
      String? provider,
      MonetizationContext? monetization});

  $ExternalProfileCopyWith<$Res>? get externalProfile;
  $SpotifyProfileCopyWith<$Res>? get spotifyProfile;
  $MonetizationContextCopyWith<$Res>? get monetization;
}

/// @nodoc
class __$$AuthStateAuthenticatedImplCopyWithImpl<$Res>
    extends _$AuthStateCopyWithImpl<$Res, _$AuthStateAuthenticatedImpl>
    implements _$$AuthStateAuthenticatedImplCopyWith<$Res> {
  __$$AuthStateAuthenticatedImplCopyWithImpl(
      _$AuthStateAuthenticatedImpl _value,
      $Res Function(_$AuthStateAuthenticatedImpl) _then)
      : super(_value, _then);

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accessToken = null,
    Object? userId = null,
    Object? externalProfile = freezed,
    Object? spotifyProfile = freezed,
    Object? provider = freezed,
    Object? monetization = freezed,
  }) {
    return _then(_$AuthStateAuthenticatedImpl(
      accessToken: null == accessToken
          ? _value.accessToken
          : accessToken // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      externalProfile: freezed == externalProfile
          ? _value.externalProfile
          : externalProfile // ignore: cast_nullable_to_non_nullable
              as ExternalProfile?,
      spotifyProfile: freezed == spotifyProfile
          ? _value.spotifyProfile
          : spotifyProfile // ignore: cast_nullable_to_non_nullable
              as SpotifyProfile?,
      provider: freezed == provider
          ? _value.provider
          : provider // ignore: cast_nullable_to_non_nullable
              as String?,
      monetization: freezed == monetization
          ? _value.monetization
          : monetization // ignore: cast_nullable_to_non_nullable
              as MonetizationContext?,
    ));
  }

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ExternalProfileCopyWith<$Res>? get externalProfile {
    if (_value.externalProfile == null) {
      return null;
    }

    return $ExternalProfileCopyWith<$Res>(_value.externalProfile!, (value) {
      return _then(_value.copyWith(externalProfile: value));
    });
  }

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SpotifyProfileCopyWith<$Res>? get spotifyProfile {
    if (_value.spotifyProfile == null) {
      return null;
    }

    return $SpotifyProfileCopyWith<$Res>(_value.spotifyProfile!, (value) {
      return _then(_value.copyWith(spotifyProfile: value));
    });
  }

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $MonetizationContextCopyWith<$Res>? get monetization {
    if (_value.monetization == null) {
      return null;
    }

    return $MonetizationContextCopyWith<$Res>(_value.monetization!, (value) {
      return _then(_value.copyWith(monetization: value));
    });
  }
}

/// @nodoc

class _$AuthStateAuthenticatedImpl implements _AuthStateAuthenticated {
  const _$AuthStateAuthenticatedImpl(
      {required this.accessToken,
      required this.userId,
      this.externalProfile,
      this.spotifyProfile,
      this.provider,
      this.monetization});

  @override
  final String accessToken;
  @override
  final String userId;
  @override
  final ExternalProfile? externalProfile;
  @override
  final SpotifyProfile? spotifyProfile;
  @override
  final String? provider;
  @override
  final MonetizationContext? monetization;

  @override
  String toString() {
    return 'AuthState.authenticated(accessToken: $accessToken, userId: $userId, externalProfile: $externalProfile, spotifyProfile: $spotifyProfile, provider: $provider, monetization: $monetization)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthStateAuthenticatedImpl &&
            (identical(other.accessToken, accessToken) ||
                other.accessToken == accessToken) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.externalProfile, externalProfile) ||
                other.externalProfile == externalProfile) &&
            (identical(other.spotifyProfile, spotifyProfile) ||
                other.spotifyProfile == spotifyProfile) &&
            (identical(other.provider, provider) ||
                other.provider == provider) &&
            (identical(other.monetization, monetization) ||
                other.monetization == monetization));
  }

  @override
  int get hashCode => Object.hash(runtimeType, accessToken, userId,
      externalProfile, spotifyProfile, provider, monetization);

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthStateAuthenticatedImplCopyWith<_$AuthStateAuthenticatedImpl>
      get copyWith => __$$AuthStateAuthenticatedImplCopyWithImpl<
          _$AuthStateAuthenticatedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            String accessToken,
            String userId,
            ExternalProfile? externalProfile,
            SpotifyProfile? spotifyProfile,
            String? provider,
            MonetizationContext? monetization)
        authenticated,
    required TResult Function(String message) error,
  }) {
    return authenticated(accessToken, userId, externalProfile, spotifyProfile,
        provider, monetization);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(
            String accessToken,
            String userId,
            ExternalProfile? externalProfile,
            SpotifyProfile? spotifyProfile,
            String? provider,
            MonetizationContext? monetization)?
        authenticated,
    TResult? Function(String message)? error,
  }) {
    return authenticated?.call(accessToken, userId, externalProfile,
        spotifyProfile, provider, monetization);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(
            String accessToken,
            String userId,
            ExternalProfile? externalProfile,
            SpotifyProfile? spotifyProfile,
            String? provider,
            MonetizationContext? monetization)?
        authenticated,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (authenticated != null) {
      return authenticated(accessToken, userId, externalProfile, spotifyProfile,
          provider, monetization);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_AuthStateInitial value) initial,
    required TResult Function(_AuthStateLoading value) loading,
    required TResult Function(_AuthStateAuthenticated value) authenticated,
    required TResult Function(_AuthStateError value) error,
  }) {
    return authenticated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_AuthStateInitial value)? initial,
    TResult? Function(_AuthStateLoading value)? loading,
    TResult? Function(_AuthStateAuthenticated value)? authenticated,
    TResult? Function(_AuthStateError value)? error,
  }) {
    return authenticated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_AuthStateInitial value)? initial,
    TResult Function(_AuthStateLoading value)? loading,
    TResult Function(_AuthStateAuthenticated value)? authenticated,
    TResult Function(_AuthStateError value)? error,
    required TResult orElse(),
  }) {
    if (authenticated != null) {
      return authenticated(this);
    }
    return orElse();
  }
}

abstract class _AuthStateAuthenticated implements AuthState {
  const factory _AuthStateAuthenticated(
      {required final String accessToken,
      required final String userId,
      final ExternalProfile? externalProfile,
      final SpotifyProfile? spotifyProfile,
      final String? provider,
      final MonetizationContext? monetization}) = _$AuthStateAuthenticatedImpl;

  String get accessToken;
  String get userId;
  ExternalProfile? get externalProfile;
  SpotifyProfile? get spotifyProfile;
  String? get provider;
  MonetizationContext? get monetization;

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AuthStateAuthenticatedImplCopyWith<_$AuthStateAuthenticatedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$AuthStateErrorImplCopyWith<$Res> {
  factory _$$AuthStateErrorImplCopyWith(_$AuthStateErrorImpl value,
          $Res Function(_$AuthStateErrorImpl) then) =
      __$$AuthStateErrorImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String message});
}

/// @nodoc
class __$$AuthStateErrorImplCopyWithImpl<$Res>
    extends _$AuthStateCopyWithImpl<$Res, _$AuthStateErrorImpl>
    implements _$$AuthStateErrorImplCopyWith<$Res> {
  __$$AuthStateErrorImplCopyWithImpl(
      _$AuthStateErrorImpl _value, $Res Function(_$AuthStateErrorImpl) _then)
      : super(_value, _then);

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
  }) {
    return _then(_$AuthStateErrorImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$AuthStateErrorImpl implements _AuthStateError {
  const _$AuthStateErrorImpl({required this.message});

  @override
  final String message;

  @override
  String toString() {
    return 'AuthState.error(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthStateErrorImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthStateErrorImplCopyWith<_$AuthStateErrorImpl> get copyWith =>
      __$$AuthStateErrorImplCopyWithImpl<_$AuthStateErrorImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            String accessToken,
            String userId,
            ExternalProfile? externalProfile,
            SpotifyProfile? spotifyProfile,
            String? provider,
            MonetizationContext? monetization)
        authenticated,
    required TResult Function(String message) error,
  }) {
    return error(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(
            String accessToken,
            String userId,
            ExternalProfile? externalProfile,
            SpotifyProfile? spotifyProfile,
            String? provider,
            MonetizationContext? monetization)?
        authenticated,
    TResult? Function(String message)? error,
  }) {
    return error?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(
            String accessToken,
            String userId,
            ExternalProfile? externalProfile,
            SpotifyProfile? spotifyProfile,
            String? provider,
            MonetizationContext? monetization)?
        authenticated,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_AuthStateInitial value) initial,
    required TResult Function(_AuthStateLoading value) loading,
    required TResult Function(_AuthStateAuthenticated value) authenticated,
    required TResult Function(_AuthStateError value) error,
  }) {
    return error(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_AuthStateInitial value)? initial,
    TResult? Function(_AuthStateLoading value)? loading,
    TResult? Function(_AuthStateAuthenticated value)? authenticated,
    TResult? Function(_AuthStateError value)? error,
  }) {
    return error?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_AuthStateInitial value)? initial,
    TResult Function(_AuthStateLoading value)? loading,
    TResult Function(_AuthStateAuthenticated value)? authenticated,
    TResult Function(_AuthStateError value)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(this);
    }
    return orElse();
  }
}

abstract class _AuthStateError implements AuthState {
  const factory _AuthStateError({required final String message}) =
      _$AuthStateErrorImpl;

  String get message;

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AuthStateErrorImplCopyWith<_$AuthStateErrorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
