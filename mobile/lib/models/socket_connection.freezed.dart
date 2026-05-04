// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'socket_connection.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$SocketConnectionState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() connected,
    required TResult Function(String? reason) disconnected,
    required TResult Function() connecting,
    required TResult Function(int attempt, Duration nextRetryIn) reconnecting,
    required TResult Function(String message) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? connected,
    TResult? Function(String? reason)? disconnected,
    TResult? Function()? connecting,
    TResult? Function(int attempt, Duration nextRetryIn)? reconnecting,
    TResult? Function(String message)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? connected,
    TResult Function(String? reason)? disconnected,
    TResult Function()? connecting,
    TResult Function(int attempt, Duration nextRetryIn)? reconnecting,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_SocketConnectionStateConnected value) connected,
    required TResult Function(_SocketConnectionStateDisconnected value)
        disconnected,
    required TResult Function(_SocketConnectionStateConnecting value)
        connecting,
    required TResult Function(_SocketConnectionStateReconnecting value)
        reconnecting,
    required TResult Function(_SocketConnectionStateError value) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_SocketConnectionStateConnected value)? connected,
    TResult? Function(_SocketConnectionStateDisconnected value)? disconnected,
    TResult? Function(_SocketConnectionStateConnecting value)? connecting,
    TResult? Function(_SocketConnectionStateReconnecting value)? reconnecting,
    TResult? Function(_SocketConnectionStateError value)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_SocketConnectionStateConnected value)? connected,
    TResult Function(_SocketConnectionStateDisconnected value)? disconnected,
    TResult Function(_SocketConnectionStateConnecting value)? connecting,
    TResult Function(_SocketConnectionStateReconnecting value)? reconnecting,
    TResult Function(_SocketConnectionStateError value)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SocketConnectionStateCopyWith<$Res> {
  factory $SocketConnectionStateCopyWith(SocketConnectionState value,
          $Res Function(SocketConnectionState) then) =
      _$SocketConnectionStateCopyWithImpl<$Res, SocketConnectionState>;
}

/// @nodoc
class _$SocketConnectionStateCopyWithImpl<$Res,
        $Val extends SocketConnectionState>
    implements $SocketConnectionStateCopyWith<$Res> {
  _$SocketConnectionStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SocketConnectionState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$SocketConnectionStateConnectedImplCopyWith<$Res> {
  factory _$$SocketConnectionStateConnectedImplCopyWith(
          _$SocketConnectionStateConnectedImpl value,
          $Res Function(_$SocketConnectionStateConnectedImpl) then) =
      __$$SocketConnectionStateConnectedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$SocketConnectionStateConnectedImplCopyWithImpl<$Res>
    extends _$SocketConnectionStateCopyWithImpl<$Res,
        _$SocketConnectionStateConnectedImpl>
    implements _$$SocketConnectionStateConnectedImplCopyWith<$Res> {
  __$$SocketConnectionStateConnectedImplCopyWithImpl(
      _$SocketConnectionStateConnectedImpl _value,
      $Res Function(_$SocketConnectionStateConnectedImpl) _then)
      : super(_value, _then);

  /// Create a copy of SocketConnectionState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$SocketConnectionStateConnectedImpl
    extends _SocketConnectionStateConnected {
  const _$SocketConnectionStateConnectedImpl() : super._();

  @override
  String toString() {
    return 'SocketConnectionState.connected()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SocketConnectionStateConnectedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() connected,
    required TResult Function(String? reason) disconnected,
    required TResult Function() connecting,
    required TResult Function(int attempt, Duration nextRetryIn) reconnecting,
    required TResult Function(String message) error,
  }) {
    return connected();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? connected,
    TResult? Function(String? reason)? disconnected,
    TResult? Function()? connecting,
    TResult? Function(int attempt, Duration nextRetryIn)? reconnecting,
    TResult? Function(String message)? error,
  }) {
    return connected?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? connected,
    TResult Function(String? reason)? disconnected,
    TResult Function()? connecting,
    TResult Function(int attempt, Duration nextRetryIn)? reconnecting,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (connected != null) {
      return connected();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_SocketConnectionStateConnected value) connected,
    required TResult Function(_SocketConnectionStateDisconnected value)
        disconnected,
    required TResult Function(_SocketConnectionStateConnecting value)
        connecting,
    required TResult Function(_SocketConnectionStateReconnecting value)
        reconnecting,
    required TResult Function(_SocketConnectionStateError value) error,
  }) {
    return connected(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_SocketConnectionStateConnected value)? connected,
    TResult? Function(_SocketConnectionStateDisconnected value)? disconnected,
    TResult? Function(_SocketConnectionStateConnecting value)? connecting,
    TResult? Function(_SocketConnectionStateReconnecting value)? reconnecting,
    TResult? Function(_SocketConnectionStateError value)? error,
  }) {
    return connected?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_SocketConnectionStateConnected value)? connected,
    TResult Function(_SocketConnectionStateDisconnected value)? disconnected,
    TResult Function(_SocketConnectionStateConnecting value)? connecting,
    TResult Function(_SocketConnectionStateReconnecting value)? reconnecting,
    TResult Function(_SocketConnectionStateError value)? error,
    required TResult orElse(),
  }) {
    if (connected != null) {
      return connected(this);
    }
    return orElse();
  }
}

abstract class _SocketConnectionStateConnected extends SocketConnectionState {
  const factory _SocketConnectionStateConnected() =
      _$SocketConnectionStateConnectedImpl;
  const _SocketConnectionStateConnected._() : super._();
}

/// @nodoc
abstract class _$$SocketConnectionStateDisconnectedImplCopyWith<$Res> {
  factory _$$SocketConnectionStateDisconnectedImplCopyWith(
          _$SocketConnectionStateDisconnectedImpl value,
          $Res Function(_$SocketConnectionStateDisconnectedImpl) then) =
      __$$SocketConnectionStateDisconnectedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String? reason});
}

/// @nodoc
class __$$SocketConnectionStateDisconnectedImplCopyWithImpl<$Res>
    extends _$SocketConnectionStateCopyWithImpl<$Res,
        _$SocketConnectionStateDisconnectedImpl>
    implements _$$SocketConnectionStateDisconnectedImplCopyWith<$Res> {
  __$$SocketConnectionStateDisconnectedImplCopyWithImpl(
      _$SocketConnectionStateDisconnectedImpl _value,
      $Res Function(_$SocketConnectionStateDisconnectedImpl) _then)
      : super(_value, _then);

  /// Create a copy of SocketConnectionState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? reason = freezed,
  }) {
    return _then(_$SocketConnectionStateDisconnectedImpl(
      reason: freezed == reason
          ? _value.reason
          : reason // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$SocketConnectionStateDisconnectedImpl
    extends _SocketConnectionStateDisconnected {
  const _$SocketConnectionStateDisconnectedImpl({this.reason}) : super._();

  @override
  final String? reason;

  @override
  String toString() {
    return 'SocketConnectionState.disconnected(reason: $reason)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SocketConnectionStateDisconnectedImpl &&
            (identical(other.reason, reason) || other.reason == reason));
  }

  @override
  int get hashCode => Object.hash(runtimeType, reason);

  /// Create a copy of SocketConnectionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SocketConnectionStateDisconnectedImplCopyWith<
          _$SocketConnectionStateDisconnectedImpl>
      get copyWith => __$$SocketConnectionStateDisconnectedImplCopyWithImpl<
          _$SocketConnectionStateDisconnectedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() connected,
    required TResult Function(String? reason) disconnected,
    required TResult Function() connecting,
    required TResult Function(int attempt, Duration nextRetryIn) reconnecting,
    required TResult Function(String message) error,
  }) {
    return disconnected(reason);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? connected,
    TResult? Function(String? reason)? disconnected,
    TResult? Function()? connecting,
    TResult? Function(int attempt, Duration nextRetryIn)? reconnecting,
    TResult? Function(String message)? error,
  }) {
    return disconnected?.call(reason);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? connected,
    TResult Function(String? reason)? disconnected,
    TResult Function()? connecting,
    TResult Function(int attempt, Duration nextRetryIn)? reconnecting,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (disconnected != null) {
      return disconnected(reason);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_SocketConnectionStateConnected value) connected,
    required TResult Function(_SocketConnectionStateDisconnected value)
        disconnected,
    required TResult Function(_SocketConnectionStateConnecting value)
        connecting,
    required TResult Function(_SocketConnectionStateReconnecting value)
        reconnecting,
    required TResult Function(_SocketConnectionStateError value) error,
  }) {
    return disconnected(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_SocketConnectionStateConnected value)? connected,
    TResult? Function(_SocketConnectionStateDisconnected value)? disconnected,
    TResult? Function(_SocketConnectionStateConnecting value)? connecting,
    TResult? Function(_SocketConnectionStateReconnecting value)? reconnecting,
    TResult? Function(_SocketConnectionStateError value)? error,
  }) {
    return disconnected?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_SocketConnectionStateConnected value)? connected,
    TResult Function(_SocketConnectionStateDisconnected value)? disconnected,
    TResult Function(_SocketConnectionStateConnecting value)? connecting,
    TResult Function(_SocketConnectionStateReconnecting value)? reconnecting,
    TResult Function(_SocketConnectionStateError value)? error,
    required TResult orElse(),
  }) {
    if (disconnected != null) {
      return disconnected(this);
    }
    return orElse();
  }
}

abstract class _SocketConnectionStateDisconnected
    extends SocketConnectionState {
  const factory _SocketConnectionStateDisconnected({final String? reason}) =
      _$SocketConnectionStateDisconnectedImpl;
  const _SocketConnectionStateDisconnected._() : super._();

  String? get reason;

  /// Create a copy of SocketConnectionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SocketConnectionStateDisconnectedImplCopyWith<
          _$SocketConnectionStateDisconnectedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$SocketConnectionStateConnectingImplCopyWith<$Res> {
  factory _$$SocketConnectionStateConnectingImplCopyWith(
          _$SocketConnectionStateConnectingImpl value,
          $Res Function(_$SocketConnectionStateConnectingImpl) then) =
      __$$SocketConnectionStateConnectingImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$SocketConnectionStateConnectingImplCopyWithImpl<$Res>
    extends _$SocketConnectionStateCopyWithImpl<$Res,
        _$SocketConnectionStateConnectingImpl>
    implements _$$SocketConnectionStateConnectingImplCopyWith<$Res> {
  __$$SocketConnectionStateConnectingImplCopyWithImpl(
      _$SocketConnectionStateConnectingImpl _value,
      $Res Function(_$SocketConnectionStateConnectingImpl) _then)
      : super(_value, _then);

  /// Create a copy of SocketConnectionState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$SocketConnectionStateConnectingImpl
    extends _SocketConnectionStateConnecting {
  const _$SocketConnectionStateConnectingImpl() : super._();

  @override
  String toString() {
    return 'SocketConnectionState.connecting()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SocketConnectionStateConnectingImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() connected,
    required TResult Function(String? reason) disconnected,
    required TResult Function() connecting,
    required TResult Function(int attempt, Duration nextRetryIn) reconnecting,
    required TResult Function(String message) error,
  }) {
    return connecting();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? connected,
    TResult? Function(String? reason)? disconnected,
    TResult? Function()? connecting,
    TResult? Function(int attempt, Duration nextRetryIn)? reconnecting,
    TResult? Function(String message)? error,
  }) {
    return connecting?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? connected,
    TResult Function(String? reason)? disconnected,
    TResult Function()? connecting,
    TResult Function(int attempt, Duration nextRetryIn)? reconnecting,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (connecting != null) {
      return connecting();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_SocketConnectionStateConnected value) connected,
    required TResult Function(_SocketConnectionStateDisconnected value)
        disconnected,
    required TResult Function(_SocketConnectionStateConnecting value)
        connecting,
    required TResult Function(_SocketConnectionStateReconnecting value)
        reconnecting,
    required TResult Function(_SocketConnectionStateError value) error,
  }) {
    return connecting(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_SocketConnectionStateConnected value)? connected,
    TResult? Function(_SocketConnectionStateDisconnected value)? disconnected,
    TResult? Function(_SocketConnectionStateConnecting value)? connecting,
    TResult? Function(_SocketConnectionStateReconnecting value)? reconnecting,
    TResult? Function(_SocketConnectionStateError value)? error,
  }) {
    return connecting?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_SocketConnectionStateConnected value)? connected,
    TResult Function(_SocketConnectionStateDisconnected value)? disconnected,
    TResult Function(_SocketConnectionStateConnecting value)? connecting,
    TResult Function(_SocketConnectionStateReconnecting value)? reconnecting,
    TResult Function(_SocketConnectionStateError value)? error,
    required TResult orElse(),
  }) {
    if (connecting != null) {
      return connecting(this);
    }
    return orElse();
  }
}

abstract class _SocketConnectionStateConnecting extends SocketConnectionState {
  const factory _SocketConnectionStateConnecting() =
      _$SocketConnectionStateConnectingImpl;
  const _SocketConnectionStateConnecting._() : super._();
}

/// @nodoc
abstract class _$$SocketConnectionStateReconnectingImplCopyWith<$Res> {
  factory _$$SocketConnectionStateReconnectingImplCopyWith(
          _$SocketConnectionStateReconnectingImpl value,
          $Res Function(_$SocketConnectionStateReconnectingImpl) then) =
      __$$SocketConnectionStateReconnectingImplCopyWithImpl<$Res>;
  @useResult
  $Res call({int attempt, Duration nextRetryIn});
}

/// @nodoc
class __$$SocketConnectionStateReconnectingImplCopyWithImpl<$Res>
    extends _$SocketConnectionStateCopyWithImpl<$Res,
        _$SocketConnectionStateReconnectingImpl>
    implements _$$SocketConnectionStateReconnectingImplCopyWith<$Res> {
  __$$SocketConnectionStateReconnectingImplCopyWithImpl(
      _$SocketConnectionStateReconnectingImpl _value,
      $Res Function(_$SocketConnectionStateReconnectingImpl) _then)
      : super(_value, _then);

  /// Create a copy of SocketConnectionState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? attempt = null,
    Object? nextRetryIn = null,
  }) {
    return _then(_$SocketConnectionStateReconnectingImpl(
      attempt: null == attempt
          ? _value.attempt
          : attempt // ignore: cast_nullable_to_non_nullable
              as int,
      nextRetryIn: null == nextRetryIn
          ? _value.nextRetryIn
          : nextRetryIn // ignore: cast_nullable_to_non_nullable
              as Duration,
    ));
  }
}

/// @nodoc

class _$SocketConnectionStateReconnectingImpl
    extends _SocketConnectionStateReconnecting {
  const _$SocketConnectionStateReconnectingImpl(
      {required this.attempt, required this.nextRetryIn})
      : super._();

  @override
  final int attempt;
  @override
  final Duration nextRetryIn;

  @override
  String toString() {
    return 'SocketConnectionState.reconnecting(attempt: $attempt, nextRetryIn: $nextRetryIn)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SocketConnectionStateReconnectingImpl &&
            (identical(other.attempt, attempt) || other.attempt == attempt) &&
            (identical(other.nextRetryIn, nextRetryIn) ||
                other.nextRetryIn == nextRetryIn));
  }

  @override
  int get hashCode => Object.hash(runtimeType, attempt, nextRetryIn);

  /// Create a copy of SocketConnectionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SocketConnectionStateReconnectingImplCopyWith<
          _$SocketConnectionStateReconnectingImpl>
      get copyWith => __$$SocketConnectionStateReconnectingImplCopyWithImpl<
          _$SocketConnectionStateReconnectingImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() connected,
    required TResult Function(String? reason) disconnected,
    required TResult Function() connecting,
    required TResult Function(int attempt, Duration nextRetryIn) reconnecting,
    required TResult Function(String message) error,
  }) {
    return reconnecting(attempt, nextRetryIn);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? connected,
    TResult? Function(String? reason)? disconnected,
    TResult? Function()? connecting,
    TResult? Function(int attempt, Duration nextRetryIn)? reconnecting,
    TResult? Function(String message)? error,
  }) {
    return reconnecting?.call(attempt, nextRetryIn);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? connected,
    TResult Function(String? reason)? disconnected,
    TResult Function()? connecting,
    TResult Function(int attempt, Duration nextRetryIn)? reconnecting,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (reconnecting != null) {
      return reconnecting(attempt, nextRetryIn);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_SocketConnectionStateConnected value) connected,
    required TResult Function(_SocketConnectionStateDisconnected value)
        disconnected,
    required TResult Function(_SocketConnectionStateConnecting value)
        connecting,
    required TResult Function(_SocketConnectionStateReconnecting value)
        reconnecting,
    required TResult Function(_SocketConnectionStateError value) error,
  }) {
    return reconnecting(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_SocketConnectionStateConnected value)? connected,
    TResult? Function(_SocketConnectionStateDisconnected value)? disconnected,
    TResult? Function(_SocketConnectionStateConnecting value)? connecting,
    TResult? Function(_SocketConnectionStateReconnecting value)? reconnecting,
    TResult? Function(_SocketConnectionStateError value)? error,
  }) {
    return reconnecting?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_SocketConnectionStateConnected value)? connected,
    TResult Function(_SocketConnectionStateDisconnected value)? disconnected,
    TResult Function(_SocketConnectionStateConnecting value)? connecting,
    TResult Function(_SocketConnectionStateReconnecting value)? reconnecting,
    TResult Function(_SocketConnectionStateError value)? error,
    required TResult orElse(),
  }) {
    if (reconnecting != null) {
      return reconnecting(this);
    }
    return orElse();
  }
}

abstract class _SocketConnectionStateReconnecting
    extends SocketConnectionState {
  const factory _SocketConnectionStateReconnecting(
          {required final int attempt, required final Duration nextRetryIn}) =
      _$SocketConnectionStateReconnectingImpl;
  const _SocketConnectionStateReconnecting._() : super._();

  int get attempt;
  Duration get nextRetryIn;

  /// Create a copy of SocketConnectionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SocketConnectionStateReconnectingImplCopyWith<
          _$SocketConnectionStateReconnectingImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$SocketConnectionStateErrorImplCopyWith<$Res> {
  factory _$$SocketConnectionStateErrorImplCopyWith(
          _$SocketConnectionStateErrorImpl value,
          $Res Function(_$SocketConnectionStateErrorImpl) then) =
      __$$SocketConnectionStateErrorImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String message});
}

/// @nodoc
class __$$SocketConnectionStateErrorImplCopyWithImpl<$Res>
    extends _$SocketConnectionStateCopyWithImpl<$Res,
        _$SocketConnectionStateErrorImpl>
    implements _$$SocketConnectionStateErrorImplCopyWith<$Res> {
  __$$SocketConnectionStateErrorImplCopyWithImpl(
      _$SocketConnectionStateErrorImpl _value,
      $Res Function(_$SocketConnectionStateErrorImpl) _then)
      : super(_value, _then);

  /// Create a copy of SocketConnectionState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
  }) {
    return _then(_$SocketConnectionStateErrorImpl(
      null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$SocketConnectionStateErrorImpl extends _SocketConnectionStateError {
  const _$SocketConnectionStateErrorImpl(this.message) : super._();

  @override
  final String message;

  @override
  String toString() {
    return 'SocketConnectionState.error(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SocketConnectionStateErrorImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of SocketConnectionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SocketConnectionStateErrorImplCopyWith<_$SocketConnectionStateErrorImpl>
      get copyWith => __$$SocketConnectionStateErrorImplCopyWithImpl<
          _$SocketConnectionStateErrorImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() connected,
    required TResult Function(String? reason) disconnected,
    required TResult Function() connecting,
    required TResult Function(int attempt, Duration nextRetryIn) reconnecting,
    required TResult Function(String message) error,
  }) {
    return error(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? connected,
    TResult? Function(String? reason)? disconnected,
    TResult? Function()? connecting,
    TResult? Function(int attempt, Duration nextRetryIn)? reconnecting,
    TResult? Function(String message)? error,
  }) {
    return error?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? connected,
    TResult Function(String? reason)? disconnected,
    TResult Function()? connecting,
    TResult Function(int attempt, Duration nextRetryIn)? reconnecting,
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
    required TResult Function(_SocketConnectionStateConnected value) connected,
    required TResult Function(_SocketConnectionStateDisconnected value)
        disconnected,
    required TResult Function(_SocketConnectionStateConnecting value)
        connecting,
    required TResult Function(_SocketConnectionStateReconnecting value)
        reconnecting,
    required TResult Function(_SocketConnectionStateError value) error,
  }) {
    return error(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_SocketConnectionStateConnected value)? connected,
    TResult? Function(_SocketConnectionStateDisconnected value)? disconnected,
    TResult? Function(_SocketConnectionStateConnecting value)? connecting,
    TResult? Function(_SocketConnectionStateReconnecting value)? reconnecting,
    TResult? Function(_SocketConnectionStateError value)? error,
  }) {
    return error?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_SocketConnectionStateConnected value)? connected,
    TResult Function(_SocketConnectionStateDisconnected value)? disconnected,
    TResult Function(_SocketConnectionStateConnecting value)? connecting,
    TResult Function(_SocketConnectionStateReconnecting value)? reconnecting,
    TResult Function(_SocketConnectionStateError value)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(this);
    }
    return orElse();
  }
}

abstract class _SocketConnectionStateError extends SocketConnectionState {
  const factory _SocketConnectionStateError(final String message) =
      _$SocketConnectionStateErrorImpl;
  const _SocketConnectionStateError._() : super._();

  String get message;

  /// Create a copy of SocketConnectionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SocketConnectionStateErrorImplCopyWith<_$SocketConnectionStateErrorImpl>
      get copyWith => throw _privateConstructorUsedError;
}
