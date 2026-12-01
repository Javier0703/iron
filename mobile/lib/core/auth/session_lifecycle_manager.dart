import 'dart:async';

import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:flutter/services.dart' show MissingPluginException;

import 'package:iron_mobile/core/auth/token_storage.dart';
import 'package:iron_mobile/core/database/app_database.dart';

/// Authentication session lifecycle state exposed to router guards and providers.
enum AuthSessionStatus {
  unknown,
  authenticated,
  unauthenticated,
}

/// Immutable snapshot of the active user's session status.
final class AuthSessionState {
  const AuthSessionState({
    required this.status,
    this.userId,
  });

  const AuthSessionState.unknown() : this(status: AuthSessionStatus.unknown);

  const AuthSessionState.authenticated(String userId)
      : this(status: AuthSessionStatus.authenticated, userId: userId);

  const AuthSessionState.unauthenticated()
      : this(status: AuthSessionStatus.unauthenticated);

  final AuthSessionStatus status;
  final String? userId;

  bool get isAuthenticated => status == AuthSessionStatus.authenticated;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AuthSessionState &&
            other.status == status &&
            other.userId == userId;
  }

  @override
  int get hashCode => Object.hash(status, userId);
}

/// Coordinates deterministic session revocation across timers, stream subscriptions,
/// secure token storage, and private Drift tables (Rule 03-sync-and-security).
final class SessionLifecycleManager {
  SessionLifecycleManager({
    required TokenStorage tokenStorage,
    required AppDatabase db,
  })  : _tokenStorage = tokenStorage,
        _db = db;

  final TokenStorage _tokenStorage;
  final AppDatabase _db;

  final Set<Timer> _activeTimers = <Timer>{};
  final Set<StreamSubscription<Object?>> _activeSubscriptions =
      <StreamSubscription<Object?>>{};
  final List<FutureOr<void> Function()> _cleanupCallbacks =
      <FutureOr<void> Function()>[];

  final StreamController<AuthSessionState> _stateController =
      StreamController<AuthSessionState>.broadcast();

  AuthSessionState _currentState = const AuthSessionState.unknown();
  Future<void>? _inFlightRevocation;
  bool _disposed = false;

  AuthSessionState get currentState => _currentState;

  Stream<AuthSessionState> get onStateChanged => _stateController.stream;

  /// Restores initial session state from secure storage at bootstrap.
  Future<AuthSessionState> restoreSession() async {
    AuthTokens? tokens;
    try {
      tokens = await _tokenStorage.readTokens();
    } on MissingPluginException {
      _emitState(const AuthSessionState.unauthenticated());
      return _currentState;
    }
    if (tokens == null) {
      _emitState(const AuthSessionState.unauthenticated());
      return _currentState;
    }
    _emitState(AuthSessionState.authenticated(tokens.userId));
    return _currentState;
  }

  /// Registers an active [Timer] so logout/revocation cancels it immediately.
  void registerTimer(Timer timer) {
    if (_disposed) {
      timer.cancel();
      return;
    }
    _activeTimers.add(timer);
  }

  /// Unregisters a previously registered [Timer].
  void unregisterTimer(Timer timer) {
    _activeTimers.remove(timer);
  }

  /// Registers an active [StreamSubscription] so logout/revocation cancels it immediately.
  void registerSubscription(StreamSubscription<Object?> subscription) {
    if (_disposed) {
      unawaited(subscription.cancel());
      return;
    }
    _activeSubscriptions.add(subscription);
  }

  /// Unregisters a previously registered [StreamSubscription].
  void unregisterSubscription(StreamSubscription<Object?> subscription) {
    _activeSubscriptions.remove(subscription);
  }

  /// Registers a cleanup callback (e.g., `SyncEngine.stop`, Riverpod invalidation)
  /// and returns an unregister closure.
  VoidCallback registerCleanupCallback(FutureOr<void> Function() callback) {
    _cleanupCallbacks.add(callback);
    return () => _cleanupCallbacks.remove(callback);
  }

  /// Marks the active session as authenticated for [userId].
  void markAuthenticated(String userId) {
    _emitState(AuthSessionState.authenticated(userId));
  }

  /// Cancels every registered timer/subscription, executes cleanup callbacks,
  /// clears secure tokens, and purges all private Drift tables while keeping
  /// public read-only catalogs (`ownerUserId == null`).
  Future<void> revokeSessionAndPurge() {
    final active = _inFlightRevocation;
    if (active != null) {
      return active;
    }
    final future = _executeRevocation();
    _inFlightRevocation = future;
    return future.whenComplete(() {
      if (identical(_inFlightRevocation, future)) {
        _inFlightRevocation = null;
      }
    });
  }

  Future<void> _executeRevocation() async {
    final errors = <Object>[];

    final timers = _activeTimers.toList(growable: false);
    _activeTimers.clear();
    for (final timer in timers) {
      timer.cancel();
    }

    final subscriptions = _activeSubscriptions.toList(growable: false);
    _activeSubscriptions.clear();
    for (final sub in subscriptions) {
      try {
        await sub.cancel();
      } on Object catch (err) {
        errors.add(err);
      }
    }

    final callbacks = _cleanupCallbacks.toList(growable: false);
    for (final cb in callbacks) {
      try {
        await cb();
      } on Object catch (err) {
        errors.add(err);
      }
    }

    try {
      await _tokenStorage.clearTokens();
    } on Object catch (err) {
      errors.add(err);
    }

    try {
      await _db.purgeUserSessionData();
    } on Object catch (err) {
      errors.add(err);
    }

    _emitState(const AuthSessionState.unauthenticated());

    if (errors.isNotEmpty) {
      throw StateError(
        'SessionLifecycleManager.revokeSessionAndPurge completed with ${errors.length} error(s): ${errors.first}',
      );
    }
  }

  void _emitState(AuthSessionState next) {
    _currentState = next;
    if (!_disposed && !_stateController.isClosed) {
      _stateController.add(next);
    }
  }

  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    for (final timer in _activeTimers.toList(growable: false)) {
      timer.cancel();
    }
    _activeTimers.clear();
    for (final sub in _activeSubscriptions.toList(growable: false)) {
      await sub.cancel();
    }
    _activeSubscriptions.clear();
    _cleanupCallbacks.clear();
    await _stateController.close();
  }
}
