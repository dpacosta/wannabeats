// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'playback_session_recovery.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$PlaybackRecoveryState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function(
            String sessionId, String reconnectToken, String stationId)
        activeSession,
    required TResult Function(
            String sessionId, String reconnectToken, String stationId)
        recovering,
    required TResult Function(String reason, String lastSessionId)
        recoveryFailed,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function(
            String sessionId, String reconnectToken, String stationId)?
        activeSession,
    TResult? Function(
            String sessionId, String reconnectToken, String stationId)?
        recovering,
    TResult? Function(String reason, String lastSessionId)? recoveryFailed,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function(String sessionId, String reconnectToken, String stationId)?
        activeSession,
    TResult Function(String sessionId, String reconnectToken, String stationId)?
        recovering,
    TResult Function(String reason, String lastSessionId)? recoveryFailed,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_PlaybackRecoveryStateIdle value) idle,
    required TResult Function(_PlaybackRecoveryStateActiveSession value)
        activeSession,
    required TResult Function(_PlaybackRecoveryStateRecovering value)
        recovering,
    required TResult Function(_PlaybackRecoveryStateRecoveryFailed value)
        recoveryFailed,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_PlaybackRecoveryStateIdle value)? idle,
    TResult? Function(_PlaybackRecoveryStateActiveSession value)? activeSession,
    TResult? Function(_PlaybackRecoveryStateRecovering value)? recovering,
    TResult? Function(_PlaybackRecoveryStateRecoveryFailed value)?
        recoveryFailed,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_PlaybackRecoveryStateIdle value)? idle,
    TResult Function(_PlaybackRecoveryStateActiveSession value)? activeSession,
    TResult Function(_PlaybackRecoveryStateRecovering value)? recovering,
    TResult Function(_PlaybackRecoveryStateRecoveryFailed value)?
        recoveryFailed,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PlaybackRecoveryStateCopyWith<$Res> {
  factory $PlaybackRecoveryStateCopyWith(PlaybackRecoveryState value,
          $Res Function(PlaybackRecoveryState) then) =
      _$PlaybackRecoveryStateCopyWithImpl<$Res, PlaybackRecoveryState>;
}

/// @nodoc
class _$PlaybackRecoveryStateCopyWithImpl<$Res,
        $Val extends PlaybackRecoveryState>
    implements $PlaybackRecoveryStateCopyWith<$Res> {
  _$PlaybackRecoveryStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PlaybackRecoveryState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$PlaybackRecoveryStateIdleImplCopyWith<$Res> {
  factory _$$PlaybackRecoveryStateIdleImplCopyWith(
          _$PlaybackRecoveryStateIdleImpl value,
          $Res Function(_$PlaybackRecoveryStateIdleImpl) then) =
      __$$PlaybackRecoveryStateIdleImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$PlaybackRecoveryStateIdleImplCopyWithImpl<$Res>
    extends _$PlaybackRecoveryStateCopyWithImpl<$Res,
        _$PlaybackRecoveryStateIdleImpl>
    implements _$$PlaybackRecoveryStateIdleImplCopyWith<$Res> {
  __$$PlaybackRecoveryStateIdleImplCopyWithImpl(
      _$PlaybackRecoveryStateIdleImpl _value,
      $Res Function(_$PlaybackRecoveryStateIdleImpl) _then)
      : super(_value, _then);

  /// Create a copy of PlaybackRecoveryState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$PlaybackRecoveryStateIdleImpl extends _PlaybackRecoveryStateIdle {
  const _$PlaybackRecoveryStateIdleImpl() : super._();

  @override
  String toString() {
    return 'PlaybackRecoveryState.idle()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PlaybackRecoveryStateIdleImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function(
            String sessionId, String reconnectToken, String stationId)
        activeSession,
    required TResult Function(
            String sessionId, String reconnectToken, String stationId)
        recovering,
    required TResult Function(String reason, String lastSessionId)
        recoveryFailed,
  }) {
    return idle();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function(
            String sessionId, String reconnectToken, String stationId)?
        activeSession,
    TResult? Function(
            String sessionId, String reconnectToken, String stationId)?
        recovering,
    TResult? Function(String reason, String lastSessionId)? recoveryFailed,
  }) {
    return idle?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function(String sessionId, String reconnectToken, String stationId)?
        activeSession,
    TResult Function(String sessionId, String reconnectToken, String stationId)?
        recovering,
    TResult Function(String reason, String lastSessionId)? recoveryFailed,
    required TResult orElse(),
  }) {
    if (idle != null) {
      return idle();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_PlaybackRecoveryStateIdle value) idle,
    required TResult Function(_PlaybackRecoveryStateActiveSession value)
        activeSession,
    required TResult Function(_PlaybackRecoveryStateRecovering value)
        recovering,
    required TResult Function(_PlaybackRecoveryStateRecoveryFailed value)
        recoveryFailed,
  }) {
    return idle(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_PlaybackRecoveryStateIdle value)? idle,
    TResult? Function(_PlaybackRecoveryStateActiveSession value)? activeSession,
    TResult? Function(_PlaybackRecoveryStateRecovering value)? recovering,
    TResult? Function(_PlaybackRecoveryStateRecoveryFailed value)?
        recoveryFailed,
  }) {
    return idle?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_PlaybackRecoveryStateIdle value)? idle,
    TResult Function(_PlaybackRecoveryStateActiveSession value)? activeSession,
    TResult Function(_PlaybackRecoveryStateRecovering value)? recovering,
    TResult Function(_PlaybackRecoveryStateRecoveryFailed value)?
        recoveryFailed,
    required TResult orElse(),
  }) {
    if (idle != null) {
      return idle(this);
    }
    return orElse();
  }
}

abstract class _PlaybackRecoveryStateIdle extends PlaybackRecoveryState {
  const factory _PlaybackRecoveryStateIdle() = _$PlaybackRecoveryStateIdleImpl;
  const _PlaybackRecoveryStateIdle._() : super._();
}

/// @nodoc
abstract class _$$PlaybackRecoveryStateActiveSessionImplCopyWith<$Res> {
  factory _$$PlaybackRecoveryStateActiveSessionImplCopyWith(
          _$PlaybackRecoveryStateActiveSessionImpl value,
          $Res Function(_$PlaybackRecoveryStateActiveSessionImpl) then) =
      __$$PlaybackRecoveryStateActiveSessionImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String sessionId, String reconnectToken, String stationId});
}

/// @nodoc
class __$$PlaybackRecoveryStateActiveSessionImplCopyWithImpl<$Res>
    extends _$PlaybackRecoveryStateCopyWithImpl<$Res,
        _$PlaybackRecoveryStateActiveSessionImpl>
    implements _$$PlaybackRecoveryStateActiveSessionImplCopyWith<$Res> {
  __$$PlaybackRecoveryStateActiveSessionImplCopyWithImpl(
      _$PlaybackRecoveryStateActiveSessionImpl _value,
      $Res Function(_$PlaybackRecoveryStateActiveSessionImpl) _then)
      : super(_value, _then);

  /// Create a copy of PlaybackRecoveryState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? reconnectToken = null,
    Object? stationId = null,
  }) {
    return _then(_$PlaybackRecoveryStateActiveSessionImpl(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      reconnectToken: null == reconnectToken
          ? _value.reconnectToken
          : reconnectToken // ignore: cast_nullable_to_non_nullable
              as String,
      stationId: null == stationId
          ? _value.stationId
          : stationId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$PlaybackRecoveryStateActiveSessionImpl
    extends _PlaybackRecoveryStateActiveSession {
  const _$PlaybackRecoveryStateActiveSessionImpl(
      {required this.sessionId,
      required this.reconnectToken,
      required this.stationId})
      : super._();

  @override
  final String sessionId;
  @override
  final String reconnectToken;
  @override
  final String stationId;

  @override
  String toString() {
    return 'PlaybackRecoveryState.activeSession(sessionId: $sessionId, reconnectToken: $reconnectToken, stationId: $stationId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PlaybackRecoveryStateActiveSessionImpl &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.reconnectToken, reconnectToken) ||
                other.reconnectToken == reconnectToken) &&
            (identical(other.stationId, stationId) ||
                other.stationId == stationId));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, sessionId, reconnectToken, stationId);

  /// Create a copy of PlaybackRecoveryState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PlaybackRecoveryStateActiveSessionImplCopyWith<
          _$PlaybackRecoveryStateActiveSessionImpl>
      get copyWith => __$$PlaybackRecoveryStateActiveSessionImplCopyWithImpl<
          _$PlaybackRecoveryStateActiveSessionImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function(
            String sessionId, String reconnectToken, String stationId)
        activeSession,
    required TResult Function(
            String sessionId, String reconnectToken, String stationId)
        recovering,
    required TResult Function(String reason, String lastSessionId)
        recoveryFailed,
  }) {
    return activeSession(sessionId, reconnectToken, stationId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function(
            String sessionId, String reconnectToken, String stationId)?
        activeSession,
    TResult? Function(
            String sessionId, String reconnectToken, String stationId)?
        recovering,
    TResult? Function(String reason, String lastSessionId)? recoveryFailed,
  }) {
    return activeSession?.call(sessionId, reconnectToken, stationId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function(String sessionId, String reconnectToken, String stationId)?
        activeSession,
    TResult Function(String sessionId, String reconnectToken, String stationId)?
        recovering,
    TResult Function(String reason, String lastSessionId)? recoveryFailed,
    required TResult orElse(),
  }) {
    if (activeSession != null) {
      return activeSession(sessionId, reconnectToken, stationId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_PlaybackRecoveryStateIdle value) idle,
    required TResult Function(_PlaybackRecoveryStateActiveSession value)
        activeSession,
    required TResult Function(_PlaybackRecoveryStateRecovering value)
        recovering,
    required TResult Function(_PlaybackRecoveryStateRecoveryFailed value)
        recoveryFailed,
  }) {
    return activeSession(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_PlaybackRecoveryStateIdle value)? idle,
    TResult? Function(_PlaybackRecoveryStateActiveSession value)? activeSession,
    TResult? Function(_PlaybackRecoveryStateRecovering value)? recovering,
    TResult? Function(_PlaybackRecoveryStateRecoveryFailed value)?
        recoveryFailed,
  }) {
    return activeSession?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_PlaybackRecoveryStateIdle value)? idle,
    TResult Function(_PlaybackRecoveryStateActiveSession value)? activeSession,
    TResult Function(_PlaybackRecoveryStateRecovering value)? recovering,
    TResult Function(_PlaybackRecoveryStateRecoveryFailed value)?
        recoveryFailed,
    required TResult orElse(),
  }) {
    if (activeSession != null) {
      return activeSession(this);
    }
    return orElse();
  }
}

abstract class _PlaybackRecoveryStateActiveSession
    extends PlaybackRecoveryState {
  const factory _PlaybackRecoveryStateActiveSession(
          {required final String sessionId,
          required final String reconnectToken,
          required final String stationId}) =
      _$PlaybackRecoveryStateActiveSessionImpl;
  const _PlaybackRecoveryStateActiveSession._() : super._();

  String get sessionId;
  String get reconnectToken;
  String get stationId;

  /// Create a copy of PlaybackRecoveryState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PlaybackRecoveryStateActiveSessionImplCopyWith<
          _$PlaybackRecoveryStateActiveSessionImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$PlaybackRecoveryStateRecoveringImplCopyWith<$Res> {
  factory _$$PlaybackRecoveryStateRecoveringImplCopyWith(
          _$PlaybackRecoveryStateRecoveringImpl value,
          $Res Function(_$PlaybackRecoveryStateRecoveringImpl) then) =
      __$$PlaybackRecoveryStateRecoveringImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String sessionId, String reconnectToken, String stationId});
}

/// @nodoc
class __$$PlaybackRecoveryStateRecoveringImplCopyWithImpl<$Res>
    extends _$PlaybackRecoveryStateCopyWithImpl<$Res,
        _$PlaybackRecoveryStateRecoveringImpl>
    implements _$$PlaybackRecoveryStateRecoveringImplCopyWith<$Res> {
  __$$PlaybackRecoveryStateRecoveringImplCopyWithImpl(
      _$PlaybackRecoveryStateRecoveringImpl _value,
      $Res Function(_$PlaybackRecoveryStateRecoveringImpl) _then)
      : super(_value, _then);

  /// Create a copy of PlaybackRecoveryState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? reconnectToken = null,
    Object? stationId = null,
  }) {
    return _then(_$PlaybackRecoveryStateRecoveringImpl(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      reconnectToken: null == reconnectToken
          ? _value.reconnectToken
          : reconnectToken // ignore: cast_nullable_to_non_nullable
              as String,
      stationId: null == stationId
          ? _value.stationId
          : stationId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$PlaybackRecoveryStateRecoveringImpl
    extends _PlaybackRecoveryStateRecovering {
  const _$PlaybackRecoveryStateRecoveringImpl(
      {required this.sessionId,
      required this.reconnectToken,
      required this.stationId})
      : super._();

  @override
  final String sessionId;
  @override
  final String reconnectToken;
  @override
  final String stationId;

  @override
  String toString() {
    return 'PlaybackRecoveryState.recovering(sessionId: $sessionId, reconnectToken: $reconnectToken, stationId: $stationId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PlaybackRecoveryStateRecoveringImpl &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.reconnectToken, reconnectToken) ||
                other.reconnectToken == reconnectToken) &&
            (identical(other.stationId, stationId) ||
                other.stationId == stationId));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, sessionId, reconnectToken, stationId);

  /// Create a copy of PlaybackRecoveryState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PlaybackRecoveryStateRecoveringImplCopyWith<
          _$PlaybackRecoveryStateRecoveringImpl>
      get copyWith => __$$PlaybackRecoveryStateRecoveringImplCopyWithImpl<
          _$PlaybackRecoveryStateRecoveringImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function(
            String sessionId, String reconnectToken, String stationId)
        activeSession,
    required TResult Function(
            String sessionId, String reconnectToken, String stationId)
        recovering,
    required TResult Function(String reason, String lastSessionId)
        recoveryFailed,
  }) {
    return recovering(sessionId, reconnectToken, stationId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function(
            String sessionId, String reconnectToken, String stationId)?
        activeSession,
    TResult? Function(
            String sessionId, String reconnectToken, String stationId)?
        recovering,
    TResult? Function(String reason, String lastSessionId)? recoveryFailed,
  }) {
    return recovering?.call(sessionId, reconnectToken, stationId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function(String sessionId, String reconnectToken, String stationId)?
        activeSession,
    TResult Function(String sessionId, String reconnectToken, String stationId)?
        recovering,
    TResult Function(String reason, String lastSessionId)? recoveryFailed,
    required TResult orElse(),
  }) {
    if (recovering != null) {
      return recovering(sessionId, reconnectToken, stationId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_PlaybackRecoveryStateIdle value) idle,
    required TResult Function(_PlaybackRecoveryStateActiveSession value)
        activeSession,
    required TResult Function(_PlaybackRecoveryStateRecovering value)
        recovering,
    required TResult Function(_PlaybackRecoveryStateRecoveryFailed value)
        recoveryFailed,
  }) {
    return recovering(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_PlaybackRecoveryStateIdle value)? idle,
    TResult? Function(_PlaybackRecoveryStateActiveSession value)? activeSession,
    TResult? Function(_PlaybackRecoveryStateRecovering value)? recovering,
    TResult? Function(_PlaybackRecoveryStateRecoveryFailed value)?
        recoveryFailed,
  }) {
    return recovering?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_PlaybackRecoveryStateIdle value)? idle,
    TResult Function(_PlaybackRecoveryStateActiveSession value)? activeSession,
    TResult Function(_PlaybackRecoveryStateRecovering value)? recovering,
    TResult Function(_PlaybackRecoveryStateRecoveryFailed value)?
        recoveryFailed,
    required TResult orElse(),
  }) {
    if (recovering != null) {
      return recovering(this);
    }
    return orElse();
  }
}

abstract class _PlaybackRecoveryStateRecovering extends PlaybackRecoveryState {
  const factory _PlaybackRecoveryStateRecovering(
      {required final String sessionId,
      required final String reconnectToken,
      required final String stationId}) = _$PlaybackRecoveryStateRecoveringImpl;
  const _PlaybackRecoveryStateRecovering._() : super._();

  String get sessionId;
  String get reconnectToken;
  String get stationId;

  /// Create a copy of PlaybackRecoveryState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PlaybackRecoveryStateRecoveringImplCopyWith<
          _$PlaybackRecoveryStateRecoveringImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$PlaybackRecoveryStateRecoveryFailedImplCopyWith<$Res> {
  factory _$$PlaybackRecoveryStateRecoveryFailedImplCopyWith(
          _$PlaybackRecoveryStateRecoveryFailedImpl value,
          $Res Function(_$PlaybackRecoveryStateRecoveryFailedImpl) then) =
      __$$PlaybackRecoveryStateRecoveryFailedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String reason, String lastSessionId});
}

/// @nodoc
class __$$PlaybackRecoveryStateRecoveryFailedImplCopyWithImpl<$Res>
    extends _$PlaybackRecoveryStateCopyWithImpl<$Res,
        _$PlaybackRecoveryStateRecoveryFailedImpl>
    implements _$$PlaybackRecoveryStateRecoveryFailedImplCopyWith<$Res> {
  __$$PlaybackRecoveryStateRecoveryFailedImplCopyWithImpl(
      _$PlaybackRecoveryStateRecoveryFailedImpl _value,
      $Res Function(_$PlaybackRecoveryStateRecoveryFailedImpl) _then)
      : super(_value, _then);

  /// Create a copy of PlaybackRecoveryState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? reason = null,
    Object? lastSessionId = null,
  }) {
    return _then(_$PlaybackRecoveryStateRecoveryFailedImpl(
      reason: null == reason
          ? _value.reason
          : reason // ignore: cast_nullable_to_non_nullable
              as String,
      lastSessionId: null == lastSessionId
          ? _value.lastSessionId
          : lastSessionId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$PlaybackRecoveryStateRecoveryFailedImpl
    extends _PlaybackRecoveryStateRecoveryFailed {
  const _$PlaybackRecoveryStateRecoveryFailedImpl(
      {required this.reason, required this.lastSessionId})
      : super._();

  @override
  final String reason;
  @override
  final String lastSessionId;

  @override
  String toString() {
    return 'PlaybackRecoveryState.recoveryFailed(reason: $reason, lastSessionId: $lastSessionId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PlaybackRecoveryStateRecoveryFailedImpl &&
            (identical(other.reason, reason) || other.reason == reason) &&
            (identical(other.lastSessionId, lastSessionId) ||
                other.lastSessionId == lastSessionId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, reason, lastSessionId);

  /// Create a copy of PlaybackRecoveryState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PlaybackRecoveryStateRecoveryFailedImplCopyWith<
          _$PlaybackRecoveryStateRecoveryFailedImpl>
      get copyWith => __$$PlaybackRecoveryStateRecoveryFailedImplCopyWithImpl<
          _$PlaybackRecoveryStateRecoveryFailedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function(
            String sessionId, String reconnectToken, String stationId)
        activeSession,
    required TResult Function(
            String sessionId, String reconnectToken, String stationId)
        recovering,
    required TResult Function(String reason, String lastSessionId)
        recoveryFailed,
  }) {
    return recoveryFailed(reason, lastSessionId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function(
            String sessionId, String reconnectToken, String stationId)?
        activeSession,
    TResult? Function(
            String sessionId, String reconnectToken, String stationId)?
        recovering,
    TResult? Function(String reason, String lastSessionId)? recoveryFailed,
  }) {
    return recoveryFailed?.call(reason, lastSessionId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function(String sessionId, String reconnectToken, String stationId)?
        activeSession,
    TResult Function(String sessionId, String reconnectToken, String stationId)?
        recovering,
    TResult Function(String reason, String lastSessionId)? recoveryFailed,
    required TResult orElse(),
  }) {
    if (recoveryFailed != null) {
      return recoveryFailed(reason, lastSessionId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_PlaybackRecoveryStateIdle value) idle,
    required TResult Function(_PlaybackRecoveryStateActiveSession value)
        activeSession,
    required TResult Function(_PlaybackRecoveryStateRecovering value)
        recovering,
    required TResult Function(_PlaybackRecoveryStateRecoveryFailed value)
        recoveryFailed,
  }) {
    return recoveryFailed(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_PlaybackRecoveryStateIdle value)? idle,
    TResult? Function(_PlaybackRecoveryStateActiveSession value)? activeSession,
    TResult? Function(_PlaybackRecoveryStateRecovering value)? recovering,
    TResult? Function(_PlaybackRecoveryStateRecoveryFailed value)?
        recoveryFailed,
  }) {
    return recoveryFailed?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_PlaybackRecoveryStateIdle value)? idle,
    TResult Function(_PlaybackRecoveryStateActiveSession value)? activeSession,
    TResult Function(_PlaybackRecoveryStateRecovering value)? recovering,
    TResult Function(_PlaybackRecoveryStateRecoveryFailed value)?
        recoveryFailed,
    required TResult orElse(),
  }) {
    if (recoveryFailed != null) {
      return recoveryFailed(this);
    }
    return orElse();
  }
}

abstract class _PlaybackRecoveryStateRecoveryFailed
    extends PlaybackRecoveryState {
  const factory _PlaybackRecoveryStateRecoveryFailed(
          {required final String reason, required final String lastSessionId}) =
      _$PlaybackRecoveryStateRecoveryFailedImpl;
  const _PlaybackRecoveryStateRecoveryFailed._() : super._();

  String get reason;
  String get lastSessionId;

  /// Create a copy of PlaybackRecoveryState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PlaybackRecoveryStateRecoveryFailedImplCopyWith<
          _$PlaybackRecoveryStateRecoveryFailedImpl>
      get copyWith => throw _privateConstructorUsedError;
}
