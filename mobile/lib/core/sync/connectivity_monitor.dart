import 'dart:async';

import 'package:flutter/foundation.dart' show visibleForTesting;

/// Abstraction over network reachability for [SyncEngine] offline-first scheduling.
abstract interface class ConnectivityMonitor {
  Stream<bool> get onConnectivityChanged;
  Future<bool> checkOnline();
  void dispose();
}

/// Injectable connectivity monitor supporting deterministic probes and manual
/// online/offline reporting without native platform channel coupling.
final class NetworkConnectivityMonitor implements ConnectivityMonitor {
  NetworkConnectivityMonitor({
    Future<bool> Function()? onlineProbe,
    bool initialOnline = true,
  })  : _onlineProbe = onlineProbe,
        _lastKnownOnline = initialOnline;

  final Future<bool> Function()? _onlineProbe;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  bool _lastKnownOnline;
  bool _disposed = false;

  bool get lastKnownOnline => _lastKnownOnline;

  @override
  Stream<bool> get onConnectivityChanged => _controller.stream;

  @override
  Future<bool> checkOnline() async {
    final probe = _onlineProbe;
    if (probe == null) {
      return _lastKnownOnline;
    }
    try {
      final online = await probe();
      reportConnectivity(online);
      return online;
    } on Object {
      reportConnectivity(false);
      return false;
    }
  }

  /// Publishes a connectivity state transition (deduplicated).
  void reportConnectivity(bool isOnline) {
    if (_disposed) {
      return;
    }
    if (_lastKnownOnline != isOnline) {
      _lastKnownOnline = isOnline;
      if (!_controller.isClosed) {
        _controller.add(isOnline);
      }
    }
  }

  @visibleForTesting
  void emitForTest(bool isOnline) {
    if (_disposed || _controller.isClosed) {
      return;
    }
    _lastKnownOnline = isOnline;
    _controller.add(isOnline);
  }

  @override
  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    unawaited(_controller.close());
  }
}
