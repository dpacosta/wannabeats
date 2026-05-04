// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'playback.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

Track _$TrackFromJson(Map<String, dynamic> json) {
  return _Track.fromJson(json);
}

/// @nodoc
mixin _$Track {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  List<String> get artists => throw _privateConstructorUsedError;
  int get durationMs => throw _privateConstructorUsedError;
  String? get imageUrl => throw _privateConstructorUsedError;

  /// Serializes this Track to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Track
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrackCopyWith<Track> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrackCopyWith<$Res> {
  factory $TrackCopyWith(Track value, $Res Function(Track) then) =
      _$TrackCopyWithImpl<$Res, Track>;
  @useResult
  $Res call(
      {String id,
      String name,
      List<String> artists,
      int durationMs,
      String? imageUrl});
}

/// @nodoc
class _$TrackCopyWithImpl<$Res, $Val extends Track>
    implements $TrackCopyWith<$Res> {
  _$TrackCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Track
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? artists = null,
    Object? durationMs = null,
    Object? imageUrl = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      artists: null == artists
          ? _value.artists
          : artists // ignore: cast_nullable_to_non_nullable
              as List<String>,
      durationMs: null == durationMs
          ? _value.durationMs
          : durationMs // ignore: cast_nullable_to_non_nullable
              as int,
      imageUrl: freezed == imageUrl
          ? _value.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TrackImplCopyWith<$Res> implements $TrackCopyWith<$Res> {
  factory _$$TrackImplCopyWith(
          _$TrackImpl value, $Res Function(_$TrackImpl) then) =
      __$$TrackImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      List<String> artists,
      int durationMs,
      String? imageUrl});
}

/// @nodoc
class __$$TrackImplCopyWithImpl<$Res>
    extends _$TrackCopyWithImpl<$Res, _$TrackImpl>
    implements _$$TrackImplCopyWith<$Res> {
  __$$TrackImplCopyWithImpl(
      _$TrackImpl _value, $Res Function(_$TrackImpl) _then)
      : super(_value, _then);

  /// Create a copy of Track
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? artists = null,
    Object? durationMs = null,
    Object? imageUrl = freezed,
  }) {
    return _then(_$TrackImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      artists: null == artists
          ? _value._artists
          : artists // ignore: cast_nullable_to_non_nullable
              as List<String>,
      durationMs: null == durationMs
          ? _value.durationMs
          : durationMs // ignore: cast_nullable_to_non_nullable
              as int,
      imageUrl: freezed == imageUrl
          ? _value.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$TrackImpl implements _Track {
  const _$TrackImpl(
      {required this.id,
      required this.name,
      required final List<String> artists,
      required this.durationMs,
      this.imageUrl})
      : _artists = artists;

  factory _$TrackImpl.fromJson(Map<String, dynamic> json) =>
      _$$TrackImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  final List<String> _artists;
  @override
  List<String> get artists {
    if (_artists is EqualUnmodifiableListView) return _artists;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_artists);
  }

  @override
  final int durationMs;
  @override
  final String? imageUrl;

  @override
  String toString() {
    return 'Track(id: $id, name: $name, artists: $artists, durationMs: $durationMs, imageUrl: $imageUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrackImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            const DeepCollectionEquality().equals(other._artists, _artists) &&
            (identical(other.durationMs, durationMs) ||
                other.durationMs == durationMs) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, name,
      const DeepCollectionEquality().hash(_artists), durationMs, imageUrl);

  /// Create a copy of Track
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrackImplCopyWith<_$TrackImpl> get copyWith =>
      __$$TrackImplCopyWithImpl<_$TrackImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TrackImplToJson(
      this,
    );
  }
}

abstract class _Track implements Track {
  const factory _Track(
      {required final String id,
      required final String name,
      required final List<String> artists,
      required final int durationMs,
      final String? imageUrl}) = _$TrackImpl;

  factory _Track.fromJson(Map<String, dynamic> json) = _$TrackImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  List<String> get artists;
  @override
  int get durationMs;
  @override
  String? get imageUrl;

  /// Create a copy of Track
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrackImplCopyWith<_$TrackImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SessionState _$SessionStateFromJson(Map<String, dynamic> json) {
  return _SessionState.fromJson(json);
}

/// @nodoc
mixin _$SessionState {
  String get sessionId => throw _privateConstructorUsedError;
  String get reconnectToken => throw _privateConstructorUsedError;
  String get hostId => throw _privateConstructorUsedError;
  String get trackId => throw _privateConstructorUsedError;
  int get positionMs => throw _privateConstructorUsedError;

  /// Serializes this SessionState to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SessionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SessionStateCopyWith<SessionState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SessionStateCopyWith<$Res> {
  factory $SessionStateCopyWith(
          SessionState value, $Res Function(SessionState) then) =
      _$SessionStateCopyWithImpl<$Res, SessionState>;
  @useResult
  $Res call(
      {String sessionId,
      String reconnectToken,
      String hostId,
      String trackId,
      int positionMs});
}

/// @nodoc
class _$SessionStateCopyWithImpl<$Res, $Val extends SessionState>
    implements $SessionStateCopyWith<$Res> {
  _$SessionStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SessionState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? reconnectToken = null,
    Object? hostId = null,
    Object? trackId = null,
    Object? positionMs = null,
  }) {
    return _then(_value.copyWith(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      reconnectToken: null == reconnectToken
          ? _value.reconnectToken
          : reconnectToken // ignore: cast_nullable_to_non_nullable
              as String,
      hostId: null == hostId
          ? _value.hostId
          : hostId // ignore: cast_nullable_to_non_nullable
              as String,
      trackId: null == trackId
          ? _value.trackId
          : trackId // ignore: cast_nullable_to_non_nullable
              as String,
      positionMs: null == positionMs
          ? _value.positionMs
          : positionMs // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SessionStateImplCopyWith<$Res>
    implements $SessionStateCopyWith<$Res> {
  factory _$$SessionStateImplCopyWith(
          _$SessionStateImpl value, $Res Function(_$SessionStateImpl) then) =
      __$$SessionStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String sessionId,
      String reconnectToken,
      String hostId,
      String trackId,
      int positionMs});
}

/// @nodoc
class __$$SessionStateImplCopyWithImpl<$Res>
    extends _$SessionStateCopyWithImpl<$Res, _$SessionStateImpl>
    implements _$$SessionStateImplCopyWith<$Res> {
  __$$SessionStateImplCopyWithImpl(
      _$SessionStateImpl _value, $Res Function(_$SessionStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of SessionState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? reconnectToken = null,
    Object? hostId = null,
    Object? trackId = null,
    Object? positionMs = null,
  }) {
    return _then(_$SessionStateImpl(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      reconnectToken: null == reconnectToken
          ? _value.reconnectToken
          : reconnectToken // ignore: cast_nullable_to_non_nullable
              as String,
      hostId: null == hostId
          ? _value.hostId
          : hostId // ignore: cast_nullable_to_non_nullable
              as String,
      trackId: null == trackId
          ? _value.trackId
          : trackId // ignore: cast_nullable_to_non_nullable
              as String,
      positionMs: null == positionMs
          ? _value.positionMs
          : positionMs // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SessionStateImpl implements _SessionState {
  const _$SessionStateImpl(
      {required this.sessionId,
      required this.reconnectToken,
      required this.hostId,
      required this.trackId,
      required this.positionMs});

  factory _$SessionStateImpl.fromJson(Map<String, dynamic> json) =>
      _$$SessionStateImplFromJson(json);

  @override
  final String sessionId;
  @override
  final String reconnectToken;
  @override
  final String hostId;
  @override
  final String trackId;
  @override
  final int positionMs;

  @override
  String toString() {
    return 'SessionState(sessionId: $sessionId, reconnectToken: $reconnectToken, hostId: $hostId, trackId: $trackId, positionMs: $positionMs)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SessionStateImpl &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.reconnectToken, reconnectToken) ||
                other.reconnectToken == reconnectToken) &&
            (identical(other.hostId, hostId) || other.hostId == hostId) &&
            (identical(other.trackId, trackId) || other.trackId == trackId) &&
            (identical(other.positionMs, positionMs) ||
                other.positionMs == positionMs));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, sessionId, reconnectToken, hostId, trackId, positionMs);

  /// Create a copy of SessionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SessionStateImplCopyWith<_$SessionStateImpl> get copyWith =>
      __$$SessionStateImplCopyWithImpl<_$SessionStateImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SessionStateImplToJson(
      this,
    );
  }
}

abstract class _SessionState implements SessionState {
  const factory _SessionState(
      {required final String sessionId,
      required final String reconnectToken,
      required final String hostId,
      required final String trackId,
      required final int positionMs}) = _$SessionStateImpl;

  factory _SessionState.fromJson(Map<String, dynamic> json) =
      _$SessionStateImpl.fromJson;

  @override
  String get sessionId;
  @override
  String get reconnectToken;
  @override
  String get hostId;
  @override
  String get trackId;
  @override
  int get positionMs;

  /// Create a copy of SessionState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SessionStateImplCopyWith<_$SessionStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

HostChangePayload _$HostChangePayloadFromJson(Map<String, dynamic> json) {
  return _HostChangePayload.fromJson(json);
}

/// @nodoc
mixin _$HostChangePayload {
  String? get fromHostId => throw _privateConstructorUsedError;
  String get toHostId => throw _privateConstructorUsedError;
  int get transitionMs => throw _privateConstructorUsedError;
  String? get commentaryUrl => throw _privateConstructorUsedError;
  int? get commentaryDurationMs => throw _privateConstructorUsedError;

  /// Serializes this HostChangePayload to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of HostChangePayload
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $HostChangePayloadCopyWith<HostChangePayload> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HostChangePayloadCopyWith<$Res> {
  factory $HostChangePayloadCopyWith(
          HostChangePayload value, $Res Function(HostChangePayload) then) =
      _$HostChangePayloadCopyWithImpl<$Res, HostChangePayload>;
  @useResult
  $Res call(
      {String? fromHostId,
      String toHostId,
      int transitionMs,
      String? commentaryUrl,
      int? commentaryDurationMs});
}

/// @nodoc
class _$HostChangePayloadCopyWithImpl<$Res, $Val extends HostChangePayload>
    implements $HostChangePayloadCopyWith<$Res> {
  _$HostChangePayloadCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of HostChangePayload
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? fromHostId = freezed,
    Object? toHostId = null,
    Object? transitionMs = null,
    Object? commentaryUrl = freezed,
    Object? commentaryDurationMs = freezed,
  }) {
    return _then(_value.copyWith(
      fromHostId: freezed == fromHostId
          ? _value.fromHostId
          : fromHostId // ignore: cast_nullable_to_non_nullable
              as String?,
      toHostId: null == toHostId
          ? _value.toHostId
          : toHostId // ignore: cast_nullable_to_non_nullable
              as String,
      transitionMs: null == transitionMs
          ? _value.transitionMs
          : transitionMs // ignore: cast_nullable_to_non_nullable
              as int,
      commentaryUrl: freezed == commentaryUrl
          ? _value.commentaryUrl
          : commentaryUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      commentaryDurationMs: freezed == commentaryDurationMs
          ? _value.commentaryDurationMs
          : commentaryDurationMs // ignore: cast_nullable_to_non_nullable
              as int?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$HostChangePayloadImplCopyWith<$Res>
    implements $HostChangePayloadCopyWith<$Res> {
  factory _$$HostChangePayloadImplCopyWith(_$HostChangePayloadImpl value,
          $Res Function(_$HostChangePayloadImpl) then) =
      __$$HostChangePayloadImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String? fromHostId,
      String toHostId,
      int transitionMs,
      String? commentaryUrl,
      int? commentaryDurationMs});
}

/// @nodoc
class __$$HostChangePayloadImplCopyWithImpl<$Res>
    extends _$HostChangePayloadCopyWithImpl<$Res, _$HostChangePayloadImpl>
    implements _$$HostChangePayloadImplCopyWith<$Res> {
  __$$HostChangePayloadImplCopyWithImpl(_$HostChangePayloadImpl _value,
      $Res Function(_$HostChangePayloadImpl) _then)
      : super(_value, _then);

  /// Create a copy of HostChangePayload
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? fromHostId = freezed,
    Object? toHostId = null,
    Object? transitionMs = null,
    Object? commentaryUrl = freezed,
    Object? commentaryDurationMs = freezed,
  }) {
    return _then(_$HostChangePayloadImpl(
      fromHostId: freezed == fromHostId
          ? _value.fromHostId
          : fromHostId // ignore: cast_nullable_to_non_nullable
              as String?,
      toHostId: null == toHostId
          ? _value.toHostId
          : toHostId // ignore: cast_nullable_to_non_nullable
              as String,
      transitionMs: null == transitionMs
          ? _value.transitionMs
          : transitionMs // ignore: cast_nullable_to_non_nullable
              as int,
      commentaryUrl: freezed == commentaryUrl
          ? _value.commentaryUrl
          : commentaryUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      commentaryDurationMs: freezed == commentaryDurationMs
          ? _value.commentaryDurationMs
          : commentaryDurationMs // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$HostChangePayloadImpl implements _HostChangePayload {
  const _$HostChangePayloadImpl(
      {this.fromHostId,
      required this.toHostId,
      required this.transitionMs,
      this.commentaryUrl,
      this.commentaryDurationMs});

  factory _$HostChangePayloadImpl.fromJson(Map<String, dynamic> json) =>
      _$$HostChangePayloadImplFromJson(json);

  @override
  final String? fromHostId;
  @override
  final String toHostId;
  @override
  final int transitionMs;
  @override
  final String? commentaryUrl;
  @override
  final int? commentaryDurationMs;

  @override
  String toString() {
    return 'HostChangePayload(fromHostId: $fromHostId, toHostId: $toHostId, transitionMs: $transitionMs, commentaryUrl: $commentaryUrl, commentaryDurationMs: $commentaryDurationMs)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HostChangePayloadImpl &&
            (identical(other.fromHostId, fromHostId) ||
                other.fromHostId == fromHostId) &&
            (identical(other.toHostId, toHostId) ||
                other.toHostId == toHostId) &&
            (identical(other.transitionMs, transitionMs) ||
                other.transitionMs == transitionMs) &&
            (identical(other.commentaryUrl, commentaryUrl) ||
                other.commentaryUrl == commentaryUrl) &&
            (identical(other.commentaryDurationMs, commentaryDurationMs) ||
                other.commentaryDurationMs == commentaryDurationMs));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, fromHostId, toHostId,
      transitionMs, commentaryUrl, commentaryDurationMs);

  /// Create a copy of HostChangePayload
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$HostChangePayloadImplCopyWith<_$HostChangePayloadImpl> get copyWith =>
      __$$HostChangePayloadImplCopyWithImpl<_$HostChangePayloadImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$HostChangePayloadImplToJson(
      this,
    );
  }
}

abstract class _HostChangePayload implements HostChangePayload {
  const factory _HostChangePayload(
      {final String? fromHostId,
      required final String toHostId,
      required final int transitionMs,
      final String? commentaryUrl,
      final int? commentaryDurationMs}) = _$HostChangePayloadImpl;

  factory _HostChangePayload.fromJson(Map<String, dynamic> json) =
      _$HostChangePayloadImpl.fromJson;

  @override
  String? get fromHostId;
  @override
  String get toHostId;
  @override
  int get transitionMs;
  @override
  String? get commentaryUrl;
  @override
  int? get commentaryDurationMs;

  /// Create a copy of HostChangePayload
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HostChangePayloadImplCopyWith<_$HostChangePayloadImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TrackUpcomingPayload _$TrackUpcomingPayloadFromJson(Map<String, dynamic> json) {
  return _TrackUpcomingPayload.fromJson(json);
}

/// @nodoc
mixin _$TrackUpcomingPayload {
  String get trackId => throw _privateConstructorUsedError;
  String get trackName => throw _privateConstructorUsedError;
  List<String> get artists => throw _privateConstructorUsedError;
  int get durationMs => throw _privateConstructorUsedError;
  String? get imageUrl => throw _privateConstructorUsedError;
  int get upcomingInMs => throw _privateConstructorUsedError;
  String? get commentaryUrl => throw _privateConstructorUsedError;

  /// Serializes this TrackUpcomingPayload to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TrackUpcomingPayload
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrackUpcomingPayloadCopyWith<TrackUpcomingPayload> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrackUpcomingPayloadCopyWith<$Res> {
  factory $TrackUpcomingPayloadCopyWith(TrackUpcomingPayload value,
          $Res Function(TrackUpcomingPayload) then) =
      _$TrackUpcomingPayloadCopyWithImpl<$Res, TrackUpcomingPayload>;
  @useResult
  $Res call(
      {String trackId,
      String trackName,
      List<String> artists,
      int durationMs,
      String? imageUrl,
      int upcomingInMs,
      String? commentaryUrl});
}

/// @nodoc
class _$TrackUpcomingPayloadCopyWithImpl<$Res,
        $Val extends TrackUpcomingPayload>
    implements $TrackUpcomingPayloadCopyWith<$Res> {
  _$TrackUpcomingPayloadCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrackUpcomingPayload
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? trackId = null,
    Object? trackName = null,
    Object? artists = null,
    Object? durationMs = null,
    Object? imageUrl = freezed,
    Object? upcomingInMs = null,
    Object? commentaryUrl = freezed,
  }) {
    return _then(_value.copyWith(
      trackId: null == trackId
          ? _value.trackId
          : trackId // ignore: cast_nullable_to_non_nullable
              as String,
      trackName: null == trackName
          ? _value.trackName
          : trackName // ignore: cast_nullable_to_non_nullable
              as String,
      artists: null == artists
          ? _value.artists
          : artists // ignore: cast_nullable_to_non_nullable
              as List<String>,
      durationMs: null == durationMs
          ? _value.durationMs
          : durationMs // ignore: cast_nullable_to_non_nullable
              as int,
      imageUrl: freezed == imageUrl
          ? _value.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      upcomingInMs: null == upcomingInMs
          ? _value.upcomingInMs
          : upcomingInMs // ignore: cast_nullable_to_non_nullable
              as int,
      commentaryUrl: freezed == commentaryUrl
          ? _value.commentaryUrl
          : commentaryUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TrackUpcomingPayloadImplCopyWith<$Res>
    implements $TrackUpcomingPayloadCopyWith<$Res> {
  factory _$$TrackUpcomingPayloadImplCopyWith(_$TrackUpcomingPayloadImpl value,
          $Res Function(_$TrackUpcomingPayloadImpl) then) =
      __$$TrackUpcomingPayloadImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String trackId,
      String trackName,
      List<String> artists,
      int durationMs,
      String? imageUrl,
      int upcomingInMs,
      String? commentaryUrl});
}

/// @nodoc
class __$$TrackUpcomingPayloadImplCopyWithImpl<$Res>
    extends _$TrackUpcomingPayloadCopyWithImpl<$Res, _$TrackUpcomingPayloadImpl>
    implements _$$TrackUpcomingPayloadImplCopyWith<$Res> {
  __$$TrackUpcomingPayloadImplCopyWithImpl(_$TrackUpcomingPayloadImpl _value,
      $Res Function(_$TrackUpcomingPayloadImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrackUpcomingPayload
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? trackId = null,
    Object? trackName = null,
    Object? artists = null,
    Object? durationMs = null,
    Object? imageUrl = freezed,
    Object? upcomingInMs = null,
    Object? commentaryUrl = freezed,
  }) {
    return _then(_$TrackUpcomingPayloadImpl(
      trackId: null == trackId
          ? _value.trackId
          : trackId // ignore: cast_nullable_to_non_nullable
              as String,
      trackName: null == trackName
          ? _value.trackName
          : trackName // ignore: cast_nullable_to_non_nullable
              as String,
      artists: null == artists
          ? _value._artists
          : artists // ignore: cast_nullable_to_non_nullable
              as List<String>,
      durationMs: null == durationMs
          ? _value.durationMs
          : durationMs // ignore: cast_nullable_to_non_nullable
              as int,
      imageUrl: freezed == imageUrl
          ? _value.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      upcomingInMs: null == upcomingInMs
          ? _value.upcomingInMs
          : upcomingInMs // ignore: cast_nullable_to_non_nullable
              as int,
      commentaryUrl: freezed == commentaryUrl
          ? _value.commentaryUrl
          : commentaryUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$TrackUpcomingPayloadImpl implements _TrackUpcomingPayload {
  const _$TrackUpcomingPayloadImpl(
      {required this.trackId,
      required this.trackName,
      required final List<String> artists,
      required this.durationMs,
      this.imageUrl,
      required this.upcomingInMs,
      this.commentaryUrl})
      : _artists = artists;

  factory _$TrackUpcomingPayloadImpl.fromJson(Map<String, dynamic> json) =>
      _$$TrackUpcomingPayloadImplFromJson(json);

  @override
  final String trackId;
  @override
  final String trackName;
  final List<String> _artists;
  @override
  List<String> get artists {
    if (_artists is EqualUnmodifiableListView) return _artists;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_artists);
  }

  @override
  final int durationMs;
  @override
  final String? imageUrl;
  @override
  final int upcomingInMs;
  @override
  final String? commentaryUrl;

  @override
  String toString() {
    return 'TrackUpcomingPayload(trackId: $trackId, trackName: $trackName, artists: $artists, durationMs: $durationMs, imageUrl: $imageUrl, upcomingInMs: $upcomingInMs, commentaryUrl: $commentaryUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrackUpcomingPayloadImpl &&
            (identical(other.trackId, trackId) || other.trackId == trackId) &&
            (identical(other.trackName, trackName) ||
                other.trackName == trackName) &&
            const DeepCollectionEquality().equals(other._artists, _artists) &&
            (identical(other.durationMs, durationMs) ||
                other.durationMs == durationMs) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl) &&
            (identical(other.upcomingInMs, upcomingInMs) ||
                other.upcomingInMs == upcomingInMs) &&
            (identical(other.commentaryUrl, commentaryUrl) ||
                other.commentaryUrl == commentaryUrl));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      trackId,
      trackName,
      const DeepCollectionEquality().hash(_artists),
      durationMs,
      imageUrl,
      upcomingInMs,
      commentaryUrl);

  /// Create a copy of TrackUpcomingPayload
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrackUpcomingPayloadImplCopyWith<_$TrackUpcomingPayloadImpl>
      get copyWith =>
          __$$TrackUpcomingPayloadImplCopyWithImpl<_$TrackUpcomingPayloadImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TrackUpcomingPayloadImplToJson(
      this,
    );
  }
}

abstract class _TrackUpcomingPayload implements TrackUpcomingPayload {
  const factory _TrackUpcomingPayload(
      {required final String trackId,
      required final String trackName,
      required final List<String> artists,
      required final int durationMs,
      final String? imageUrl,
      required final int upcomingInMs,
      final String? commentaryUrl}) = _$TrackUpcomingPayloadImpl;

  factory _TrackUpcomingPayload.fromJson(Map<String, dynamic> json) =
      _$TrackUpcomingPayloadImpl.fromJson;

  @override
  String get trackId;
  @override
  String get trackName;
  @override
  List<String> get artists;
  @override
  int get durationMs;
  @override
  String? get imageUrl;
  @override
  int get upcomingInMs;
  @override
  String? get commentaryUrl;

  /// Create a copy of TrackUpcomingPayload
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrackUpcomingPayloadImplCopyWith<_$TrackUpcomingPayloadImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$PlaybackState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(
            String sessionId,
            String reconnectToken,
            String hostId,
            String trackId,
            int positionMs,
            Track? upcomingTrack,
            String? commentaryUrl,
            String? trackName,
            List<String>? trackArtists,
            String? trackImageUrl)
        connected,
    required TResult Function() loading,
    required TResult Function(String message) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(
            String sessionId,
            String reconnectToken,
            String hostId,
            String trackId,
            int positionMs,
            Track? upcomingTrack,
            String? commentaryUrl,
            String? trackName,
            List<String>? trackArtists,
            String? trackImageUrl)?
        connected,
    TResult? Function()? loading,
    TResult? Function(String message)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(
            String sessionId,
            String reconnectToken,
            String hostId,
            String trackId,
            int positionMs,
            Track? upcomingTrack,
            String? commentaryUrl,
            String? trackName,
            List<String>? trackArtists,
            String? trackImageUrl)?
        connected,
    TResult Function()? loading,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_PlaybackStateInitial value) initial,
    required TResult Function(_PlaybackStateConnected value) connected,
    required TResult Function(_PlaybackStateLoading value) loading,
    required TResult Function(_PlaybackStateError value) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_PlaybackStateInitial value)? initial,
    TResult? Function(_PlaybackStateConnected value)? connected,
    TResult? Function(_PlaybackStateLoading value)? loading,
    TResult? Function(_PlaybackStateError value)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_PlaybackStateInitial value)? initial,
    TResult Function(_PlaybackStateConnected value)? connected,
    TResult Function(_PlaybackStateLoading value)? loading,
    TResult Function(_PlaybackStateError value)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PlaybackStateCopyWith<$Res> {
  factory $PlaybackStateCopyWith(
          PlaybackState value, $Res Function(PlaybackState) then) =
      _$PlaybackStateCopyWithImpl<$Res, PlaybackState>;
}

/// @nodoc
class _$PlaybackStateCopyWithImpl<$Res, $Val extends PlaybackState>
    implements $PlaybackStateCopyWith<$Res> {
  _$PlaybackStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PlaybackState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$PlaybackStateInitialImplCopyWith<$Res> {
  factory _$$PlaybackStateInitialImplCopyWith(_$PlaybackStateInitialImpl value,
          $Res Function(_$PlaybackStateInitialImpl) then) =
      __$$PlaybackStateInitialImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$PlaybackStateInitialImplCopyWithImpl<$Res>
    extends _$PlaybackStateCopyWithImpl<$Res, _$PlaybackStateInitialImpl>
    implements _$$PlaybackStateInitialImplCopyWith<$Res> {
  __$$PlaybackStateInitialImplCopyWithImpl(_$PlaybackStateInitialImpl _value,
      $Res Function(_$PlaybackStateInitialImpl) _then)
      : super(_value, _then);

  /// Create a copy of PlaybackState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$PlaybackStateInitialImpl implements _PlaybackStateInitial {
  const _$PlaybackStateInitialImpl();

  @override
  String toString() {
    return 'PlaybackState.initial()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PlaybackStateInitialImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(
            String sessionId,
            String reconnectToken,
            String hostId,
            String trackId,
            int positionMs,
            Track? upcomingTrack,
            String? commentaryUrl,
            String? trackName,
            List<String>? trackArtists,
            String? trackImageUrl)
        connected,
    required TResult Function() loading,
    required TResult Function(String message) error,
  }) {
    return initial();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(
            String sessionId,
            String reconnectToken,
            String hostId,
            String trackId,
            int positionMs,
            Track? upcomingTrack,
            String? commentaryUrl,
            String? trackName,
            List<String>? trackArtists,
            String? trackImageUrl)?
        connected,
    TResult? Function()? loading,
    TResult? Function(String message)? error,
  }) {
    return initial?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(
            String sessionId,
            String reconnectToken,
            String hostId,
            String trackId,
            int positionMs,
            Track? upcomingTrack,
            String? commentaryUrl,
            String? trackName,
            List<String>? trackArtists,
            String? trackImageUrl)?
        connected,
    TResult Function()? loading,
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
    required TResult Function(_PlaybackStateInitial value) initial,
    required TResult Function(_PlaybackStateConnected value) connected,
    required TResult Function(_PlaybackStateLoading value) loading,
    required TResult Function(_PlaybackStateError value) error,
  }) {
    return initial(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_PlaybackStateInitial value)? initial,
    TResult? Function(_PlaybackStateConnected value)? connected,
    TResult? Function(_PlaybackStateLoading value)? loading,
    TResult? Function(_PlaybackStateError value)? error,
  }) {
    return initial?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_PlaybackStateInitial value)? initial,
    TResult Function(_PlaybackStateConnected value)? connected,
    TResult Function(_PlaybackStateLoading value)? loading,
    TResult Function(_PlaybackStateError value)? error,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial(this);
    }
    return orElse();
  }
}

abstract class _PlaybackStateInitial implements PlaybackState {
  const factory _PlaybackStateInitial() = _$PlaybackStateInitialImpl;
}

/// @nodoc
abstract class _$$PlaybackStateConnectedImplCopyWith<$Res> {
  factory _$$PlaybackStateConnectedImplCopyWith(
          _$PlaybackStateConnectedImpl value,
          $Res Function(_$PlaybackStateConnectedImpl) then) =
      __$$PlaybackStateConnectedImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {String sessionId,
      String reconnectToken,
      String hostId,
      String trackId,
      int positionMs,
      Track? upcomingTrack,
      String? commentaryUrl,
      String? trackName,
      List<String>? trackArtists,
      String? trackImageUrl});

  $TrackCopyWith<$Res>? get upcomingTrack;
}

/// @nodoc
class __$$PlaybackStateConnectedImplCopyWithImpl<$Res>
    extends _$PlaybackStateCopyWithImpl<$Res, _$PlaybackStateConnectedImpl>
    implements _$$PlaybackStateConnectedImplCopyWith<$Res> {
  __$$PlaybackStateConnectedImplCopyWithImpl(
      _$PlaybackStateConnectedImpl _value,
      $Res Function(_$PlaybackStateConnectedImpl) _then)
      : super(_value, _then);

  /// Create a copy of PlaybackState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? reconnectToken = null,
    Object? hostId = null,
    Object? trackId = null,
    Object? positionMs = null,
    Object? upcomingTrack = freezed,
    Object? commentaryUrl = freezed,
    Object? trackName = freezed,
    Object? trackArtists = freezed,
    Object? trackImageUrl = freezed,
  }) {
    return _then(_$PlaybackStateConnectedImpl(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      reconnectToken: null == reconnectToken
          ? _value.reconnectToken
          : reconnectToken // ignore: cast_nullable_to_non_nullable
              as String,
      hostId: null == hostId
          ? _value.hostId
          : hostId // ignore: cast_nullable_to_non_nullable
              as String,
      trackId: null == trackId
          ? _value.trackId
          : trackId // ignore: cast_nullable_to_non_nullable
              as String,
      positionMs: null == positionMs
          ? _value.positionMs
          : positionMs // ignore: cast_nullable_to_non_nullable
              as int,
      upcomingTrack: freezed == upcomingTrack
          ? _value.upcomingTrack
          : upcomingTrack // ignore: cast_nullable_to_non_nullable
              as Track?,
      commentaryUrl: freezed == commentaryUrl
          ? _value.commentaryUrl
          : commentaryUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      trackName: freezed == trackName
          ? _value.trackName
          : trackName // ignore: cast_nullable_to_non_nullable
              as String?,
      trackArtists: freezed == trackArtists
          ? _value._trackArtists
          : trackArtists // ignore: cast_nullable_to_non_nullable
              as List<String>?,
      trackImageUrl: freezed == trackImageUrl
          ? _value.trackImageUrl
          : trackImageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of PlaybackState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TrackCopyWith<$Res>? get upcomingTrack {
    if (_value.upcomingTrack == null) {
      return null;
    }

    return $TrackCopyWith<$Res>(_value.upcomingTrack!, (value) {
      return _then(_value.copyWith(upcomingTrack: value));
    });
  }
}

/// @nodoc

class _$PlaybackStateConnectedImpl implements _PlaybackStateConnected {
  const _$PlaybackStateConnectedImpl(
      {required this.sessionId,
      required this.reconnectToken,
      required this.hostId,
      required this.trackId,
      required this.positionMs,
      this.upcomingTrack,
      this.commentaryUrl,
      this.trackName,
      final List<String>? trackArtists,
      this.trackImageUrl})
      : _trackArtists = trackArtists;

  @override
  final String sessionId;
  @override
  final String reconnectToken;
  @override
  final String hostId;
  @override
  final String trackId;
  @override
  final int positionMs;
  @override
  final Track? upcomingTrack;
  @override
  final String? commentaryUrl;
  @override
  final String? trackName;
  final List<String>? _trackArtists;
  @override
  List<String>? get trackArtists {
    final value = _trackArtists;
    if (value == null) return null;
    if (_trackArtists is EqualUnmodifiableListView) return _trackArtists;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  final String? trackImageUrl;

  @override
  String toString() {
    return 'PlaybackState.connected(sessionId: $sessionId, reconnectToken: $reconnectToken, hostId: $hostId, trackId: $trackId, positionMs: $positionMs, upcomingTrack: $upcomingTrack, commentaryUrl: $commentaryUrl, trackName: $trackName, trackArtists: $trackArtists, trackImageUrl: $trackImageUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PlaybackStateConnectedImpl &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.reconnectToken, reconnectToken) ||
                other.reconnectToken == reconnectToken) &&
            (identical(other.hostId, hostId) || other.hostId == hostId) &&
            (identical(other.trackId, trackId) || other.trackId == trackId) &&
            (identical(other.positionMs, positionMs) ||
                other.positionMs == positionMs) &&
            (identical(other.upcomingTrack, upcomingTrack) ||
                other.upcomingTrack == upcomingTrack) &&
            (identical(other.commentaryUrl, commentaryUrl) ||
                other.commentaryUrl == commentaryUrl) &&
            (identical(other.trackName, trackName) ||
                other.trackName == trackName) &&
            const DeepCollectionEquality()
                .equals(other._trackArtists, _trackArtists) &&
            (identical(other.trackImageUrl, trackImageUrl) ||
                other.trackImageUrl == trackImageUrl));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      sessionId,
      reconnectToken,
      hostId,
      trackId,
      positionMs,
      upcomingTrack,
      commentaryUrl,
      trackName,
      const DeepCollectionEquality().hash(_trackArtists),
      trackImageUrl);

  /// Create a copy of PlaybackState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PlaybackStateConnectedImplCopyWith<_$PlaybackStateConnectedImpl>
      get copyWith => __$$PlaybackStateConnectedImplCopyWithImpl<
          _$PlaybackStateConnectedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(
            String sessionId,
            String reconnectToken,
            String hostId,
            String trackId,
            int positionMs,
            Track? upcomingTrack,
            String? commentaryUrl,
            String? trackName,
            List<String>? trackArtists,
            String? trackImageUrl)
        connected,
    required TResult Function() loading,
    required TResult Function(String message) error,
  }) {
    return connected(sessionId, reconnectToken, hostId, trackId, positionMs,
        upcomingTrack, commentaryUrl, trackName, trackArtists, trackImageUrl);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(
            String sessionId,
            String reconnectToken,
            String hostId,
            String trackId,
            int positionMs,
            Track? upcomingTrack,
            String? commentaryUrl,
            String? trackName,
            List<String>? trackArtists,
            String? trackImageUrl)?
        connected,
    TResult? Function()? loading,
    TResult? Function(String message)? error,
  }) {
    return connected?.call(
        sessionId,
        reconnectToken,
        hostId,
        trackId,
        positionMs,
        upcomingTrack,
        commentaryUrl,
        trackName,
        trackArtists,
        trackImageUrl);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(
            String sessionId,
            String reconnectToken,
            String hostId,
            String trackId,
            int positionMs,
            Track? upcomingTrack,
            String? commentaryUrl,
            String? trackName,
            List<String>? trackArtists,
            String? trackImageUrl)?
        connected,
    TResult Function()? loading,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (connected != null) {
      return connected(sessionId, reconnectToken, hostId, trackId, positionMs,
          upcomingTrack, commentaryUrl, trackName, trackArtists, trackImageUrl);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_PlaybackStateInitial value) initial,
    required TResult Function(_PlaybackStateConnected value) connected,
    required TResult Function(_PlaybackStateLoading value) loading,
    required TResult Function(_PlaybackStateError value) error,
  }) {
    return connected(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_PlaybackStateInitial value)? initial,
    TResult? Function(_PlaybackStateConnected value)? connected,
    TResult? Function(_PlaybackStateLoading value)? loading,
    TResult? Function(_PlaybackStateError value)? error,
  }) {
    return connected?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_PlaybackStateInitial value)? initial,
    TResult Function(_PlaybackStateConnected value)? connected,
    TResult Function(_PlaybackStateLoading value)? loading,
    TResult Function(_PlaybackStateError value)? error,
    required TResult orElse(),
  }) {
    if (connected != null) {
      return connected(this);
    }
    return orElse();
  }
}

abstract class _PlaybackStateConnected implements PlaybackState {
  const factory _PlaybackStateConnected(
      {required final String sessionId,
      required final String reconnectToken,
      required final String hostId,
      required final String trackId,
      required final int positionMs,
      final Track? upcomingTrack,
      final String? commentaryUrl,
      final String? trackName,
      final List<String>? trackArtists,
      final String? trackImageUrl}) = _$PlaybackStateConnectedImpl;

  String get sessionId;
  String get reconnectToken;
  String get hostId;
  String get trackId;
  int get positionMs;
  Track? get upcomingTrack;
  String? get commentaryUrl;
  String? get trackName;
  List<String>? get trackArtists;
  String? get trackImageUrl;

  /// Create a copy of PlaybackState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PlaybackStateConnectedImplCopyWith<_$PlaybackStateConnectedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$PlaybackStateLoadingImplCopyWith<$Res> {
  factory _$$PlaybackStateLoadingImplCopyWith(_$PlaybackStateLoadingImpl value,
          $Res Function(_$PlaybackStateLoadingImpl) then) =
      __$$PlaybackStateLoadingImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$PlaybackStateLoadingImplCopyWithImpl<$Res>
    extends _$PlaybackStateCopyWithImpl<$Res, _$PlaybackStateLoadingImpl>
    implements _$$PlaybackStateLoadingImplCopyWith<$Res> {
  __$$PlaybackStateLoadingImplCopyWithImpl(_$PlaybackStateLoadingImpl _value,
      $Res Function(_$PlaybackStateLoadingImpl) _then)
      : super(_value, _then);

  /// Create a copy of PlaybackState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$PlaybackStateLoadingImpl implements _PlaybackStateLoading {
  const _$PlaybackStateLoadingImpl();

  @override
  String toString() {
    return 'PlaybackState.loading()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PlaybackStateLoadingImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(
            String sessionId,
            String reconnectToken,
            String hostId,
            String trackId,
            int positionMs,
            Track? upcomingTrack,
            String? commentaryUrl,
            String? trackName,
            List<String>? trackArtists,
            String? trackImageUrl)
        connected,
    required TResult Function() loading,
    required TResult Function(String message) error,
  }) {
    return loading();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(
            String sessionId,
            String reconnectToken,
            String hostId,
            String trackId,
            int positionMs,
            Track? upcomingTrack,
            String? commentaryUrl,
            String? trackName,
            List<String>? trackArtists,
            String? trackImageUrl)?
        connected,
    TResult? Function()? loading,
    TResult? Function(String message)? error,
  }) {
    return loading?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(
            String sessionId,
            String reconnectToken,
            String hostId,
            String trackId,
            int positionMs,
            Track? upcomingTrack,
            String? commentaryUrl,
            String? trackName,
            List<String>? trackArtists,
            String? trackImageUrl)?
        connected,
    TResult Function()? loading,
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
    required TResult Function(_PlaybackStateInitial value) initial,
    required TResult Function(_PlaybackStateConnected value) connected,
    required TResult Function(_PlaybackStateLoading value) loading,
    required TResult Function(_PlaybackStateError value) error,
  }) {
    return loading(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_PlaybackStateInitial value)? initial,
    TResult? Function(_PlaybackStateConnected value)? connected,
    TResult? Function(_PlaybackStateLoading value)? loading,
    TResult? Function(_PlaybackStateError value)? error,
  }) {
    return loading?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_PlaybackStateInitial value)? initial,
    TResult Function(_PlaybackStateConnected value)? connected,
    TResult Function(_PlaybackStateLoading value)? loading,
    TResult Function(_PlaybackStateError value)? error,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading(this);
    }
    return orElse();
  }
}

abstract class _PlaybackStateLoading implements PlaybackState {
  const factory _PlaybackStateLoading() = _$PlaybackStateLoadingImpl;
}

/// @nodoc
abstract class _$$PlaybackStateErrorImplCopyWith<$Res> {
  factory _$$PlaybackStateErrorImplCopyWith(_$PlaybackStateErrorImpl value,
          $Res Function(_$PlaybackStateErrorImpl) then) =
      __$$PlaybackStateErrorImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String message});
}

/// @nodoc
class __$$PlaybackStateErrorImplCopyWithImpl<$Res>
    extends _$PlaybackStateCopyWithImpl<$Res, _$PlaybackStateErrorImpl>
    implements _$$PlaybackStateErrorImplCopyWith<$Res> {
  __$$PlaybackStateErrorImplCopyWithImpl(_$PlaybackStateErrorImpl _value,
      $Res Function(_$PlaybackStateErrorImpl) _then)
      : super(_value, _then);

  /// Create a copy of PlaybackState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
  }) {
    return _then(_$PlaybackStateErrorImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$PlaybackStateErrorImpl implements _PlaybackStateError {
  const _$PlaybackStateErrorImpl({required this.message});

  @override
  final String message;

  @override
  String toString() {
    return 'PlaybackState.error(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PlaybackStateErrorImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of PlaybackState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PlaybackStateErrorImplCopyWith<_$PlaybackStateErrorImpl> get copyWith =>
      __$$PlaybackStateErrorImplCopyWithImpl<_$PlaybackStateErrorImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(
            String sessionId,
            String reconnectToken,
            String hostId,
            String trackId,
            int positionMs,
            Track? upcomingTrack,
            String? commentaryUrl,
            String? trackName,
            List<String>? trackArtists,
            String? trackImageUrl)
        connected,
    required TResult Function() loading,
    required TResult Function(String message) error,
  }) {
    return error(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(
            String sessionId,
            String reconnectToken,
            String hostId,
            String trackId,
            int positionMs,
            Track? upcomingTrack,
            String? commentaryUrl,
            String? trackName,
            List<String>? trackArtists,
            String? trackImageUrl)?
        connected,
    TResult? Function()? loading,
    TResult? Function(String message)? error,
  }) {
    return error?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(
            String sessionId,
            String reconnectToken,
            String hostId,
            String trackId,
            int positionMs,
            Track? upcomingTrack,
            String? commentaryUrl,
            String? trackName,
            List<String>? trackArtists,
            String? trackImageUrl)?
        connected,
    TResult Function()? loading,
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
    required TResult Function(_PlaybackStateInitial value) initial,
    required TResult Function(_PlaybackStateConnected value) connected,
    required TResult Function(_PlaybackStateLoading value) loading,
    required TResult Function(_PlaybackStateError value) error,
  }) {
    return error(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_PlaybackStateInitial value)? initial,
    TResult? Function(_PlaybackStateConnected value)? connected,
    TResult? Function(_PlaybackStateLoading value)? loading,
    TResult? Function(_PlaybackStateError value)? error,
  }) {
    return error?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_PlaybackStateInitial value)? initial,
    TResult Function(_PlaybackStateConnected value)? connected,
    TResult Function(_PlaybackStateLoading value)? loading,
    TResult Function(_PlaybackStateError value)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(this);
    }
    return orElse();
  }
}

abstract class _PlaybackStateError implements PlaybackState {
  const factory _PlaybackStateError({required final String message}) =
      _$PlaybackStateErrorImpl;

  String get message;

  /// Create a copy of PlaybackState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PlaybackStateErrorImplCopyWith<_$PlaybackStateErrorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
