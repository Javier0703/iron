import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show VoidCallback;

import 'package:iron_mobile/core/auth/session_lifecycle_manager.dart';
import 'package:iron_mobile/core/auth/token_storage.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/network/dio_client.dart';
import 'package:iron_mobile/core/sync/connectivity_monitor.dart';
import 'package:iron_mobile/core/sync/outbox_manager.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:iron_mobile/core/sync/sync_entity_applier.dart';
import 'package:iron_mobile/core/sync/sync_models.dart';
import 'package:iron_mobile/core/time/iron_clock.dart';

/// Offline-First synchronization engine orchestrating topologically ordered
/// `POST /api/v1/sync/push` and keyset-paginated `GET /api/v1/sync/pull`
/// with anti-race mutex, connectivity listener, exponential backoff, and clean revocation.
final class SyncEngine {
  SyncEngine({
    required AppDatabase db,
    required Dio dio,
    required TokenStorage tokenStorage,
    required ConnectivityMonitor connectivity,
    required IronClock clock,
    SessionLifecycleManager? sessionLifecycle,
    OutboxManager? outboxManager,
    SyncEntityApplier? applier,
    int pushBatchSize = 100,
    int pullPageLimit = 200,
    Duration initialBackoff = const Duration(seconds: 2),
    Duration maxBackoff = const Duration(minutes: 2),
    Duration outboxDebounce = const Duration(milliseconds: 250),
  })  : _db = db,
        _dio = dio,
        _tokenStorage = tokenStorage,
        _connectivity = connectivity,
        _clock = clock,
        _sessionLifecycle = sessionLifecycle,
        _outbox = outboxManager ?? OutboxManager(db),
        _pushBatchSize = pushBatchSize.clamp(1, 100),
        _pullPageLimit = pullPageLimit.clamp(1, 500),
        _initialBackoff = initialBackoff,
        _maxBackoff = maxBackoff,
        _outboxDebounce = outboxDebounce {
    _applier = applier ?? SyncEntityApplier(db, _outbox);
  }

  final AppDatabase _db;
  final Dio _dio;
  final TokenStorage _tokenStorage;
  final ConnectivityMonitor _connectivity;
  final IronClock _clock;
  final SessionLifecycleManager? _sessionLifecycle;
  final OutboxManager _outbox;
  late final SyncEntityApplier _applier;

  final int _pushBatchSize;
  final int _pullPageLimit;
  final Duration _initialBackoff;
  final Duration _maxBackoff;
  final Duration _outboxDebounce;

  bool _isSyncing = false;
  bool _started = false;
  bool _disposed = false;
  int _consecutiveFailures = 0;
  int _sessionGeneration = 0;
  int _lastKnownPendingCount = 0;
  CancelToken? _activeCancelToken;

  StreamSubscription<bool>? _connectivitySub;
  StreamSubscription<int>? _outboxSub;
  Timer? _backoffTimer;
  Timer? _debounceTimer;
  VoidCallback? _unregisterLifecycleCleanup;

  bool get isSyncing => _isSyncing;

  /// Starts connectivity and outbox observers and registers cleanup with [SessionLifecycleManager].
  Future<void> start() async {
    if (_disposed || _started) {
      return;
    }
    _started = true;
    await _outbox.resetInFlightToPending();

    _unregisterLifecycleCleanup ??=
        _sessionLifecycle?.registerCleanupCallback(stop);

    _connectivitySub = _connectivity.onConnectivityChanged.listen((bool isOnline) {
      if (isOnline && !_disposed && _started) {
        _consecutiveFailures = 0;
        _cancelBackoffTimer();
        unawaited(_triggerBackgroundSync());
      }
    });

    _outboxSub = _db.watchPendingOutboxCount().listen((int pendingCount) {
      final previousPending = _lastKnownPendingCount;
      _lastKnownPendingCount = pendingCount;
      final hasNewLocalMutation = pendingCount > previousPending;
      if (pendingCount > 0 &&
          !_disposed &&
          _started &&
          !_isSyncing &&
          ((_consecutiveFailures == 0 && _backoffTimer == null) ||
              hasNewLocalMutation)) {
        _scheduleDebouncedSync();
      }
    });
  }

  /// Stops background listeners, cancels active HTTP sync requests, and clears pending timers.
  Future<void> stop() async {
    _started = false;
    _sessionGeneration++;
    _consecutiveFailures = 0;
    _lastKnownPendingCount = 0;
    _cancelBackoffTimer();
    _cancelDebounceTimer();

    final activeCancel = _activeCancelToken;
    _activeCancelToken = null;
    if (activeCancel != null && !activeCancel.isCancelled) {
      activeCancel.cancel('SyncEngine stopped');
    }

    if (_connectivitySub != null) {
      unawaited(_connectivitySub?.cancel());
      _connectivitySub = null;
    }

    if (_outboxSub != null) {
      unawaited(_outboxSub?.cancel());
      _outboxSub = null;
    }
  }

  /// Releases all resources permanently.
  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    await stop();
    final unregister = _unregisterLifecycleCleanup;
    _unregisterLifecycleCleanup = null;
    unregister?.call();
  }

  /// Runs a full push-then-pull cycle protected by an anti-race mutex.
  Future<SyncRunResult> syncNow() {
    return _runUnderMutex(
      (String userId, int generation, CancelToken cancelToken) async {
        final pushRes = await _pushInternal(
          userId: userId,
          generation: generation,
          cancelToken: cancelToken,
        );
        if (_disposed || generation != _sessionGeneration) {
          return const SyncRunResult.skippedUnauthenticated();
        }
        final pullRes = await _pullInternal(
          userId: userId,
          generation: generation,
          cancelToken: cancelToken,
        );
        if (_disposed || generation != _sessionGeneration) {
          return const SyncRunResult.skippedUnauthenticated();
        }
        _consecutiveFailures = 0;
        _cancelBackoffTimer();
        return SyncRunResult(
          skippedBusy: false,
          skippedUnauthenticated: false,
          skippedOffline: false,
          pushedApplied: pushRes.pushedApplied,
          pushedDuplicateIgnored: pushRes.pushedDuplicateIgnored,
          pushedStaleConflicts: pushRes.pushedStaleConflicts,
          pushedRejected: pushRes.pushedRejected,
          pulledChanges: pullRes.pulledChanges,
          nextCursorTs: pullRes.nextCursorTs,
          nextCursorId: pullRes.nextCursorId,
        );
      },
    );
  }

  /// Drains pending `sync_outbox` mutations via `POST /api/v1/sync/push` under mutex.
  Future<SyncRunResult> push() {
    return _runUnderMutex(
      (String userId, int generation, CancelToken cancelToken) => _pushInternal(
        userId: userId,
        generation: generation,
        cancelToken: cancelToken,
      ),
    );
  }

  /// Pulls incremental server deltas via `GET /api/v1/sync/pull` under mutex.
  Future<SyncRunResult> pull() {
    return _runUnderMutex(
      (String userId, int generation, CancelToken cancelToken) => _pullInternal(
        userId: userId,
        generation: generation,
        cancelToken: cancelToken,
      ),
    );
  }

  Future<SyncRunResult> _runUnderMutex(
    Future<SyncRunResult> Function(
      String userId,
      int generation,
      CancelToken cancelToken,
    ) action,
  ) async {
    if (_disposed) {
      return const SyncRunResult.skippedOffline();
    }
    if (_isSyncing) {
      return const SyncRunResult.skippedBusy();
    }

    _isSyncing = true;
    final generation = _sessionGeneration;
    final cancelToken = CancelToken();
    _activeCancelToken = cancelToken;
    try {
      final tokens = await _tokenStorage.readTokens();
      if (tokens == null ||
          tokens.accessToken.isEmpty ||
          generation != _sessionGeneration) {
        return const SyncRunResult.skippedUnauthenticated();
      }
      final isOnline = await _connectivity.checkOnline();
      if (_disposed || generation != _sessionGeneration) {
        return const SyncRunResult.skippedUnauthenticated();
      }
      if (!isOnline) {
        return const SyncRunResult.skippedOffline();
      }
      return await action(tokens.userId, generation, cancelToken);
    } finally {
      if (identical(_activeCancelToken, cancelToken)) {
        _activeCancelToken = null;
      }
      _isSyncing = false;
    }
  }

  Future<bool> _isSessionStillActive(String expectedUserId, int generation) async {
    if (_disposed || generation != _sessionGeneration) {
      return false;
    }
    final tokens = await _tokenStorage.readTokens();
    return tokens != null &&
        tokens.accessToken.isNotEmpty &&
        tokens.userId == expectedUserId &&
        !_disposed &&
        generation == _sessionGeneration;
  }

  Future<SyncRunResult> _pushInternal({
    required String userId,
    required int generation,
    required CancelToken cancelToken,
  }) async {
    var appliedCount = 0;
    var duplicateCount = 0;
    var staleCount = 0;
    var rejectedCount = 0;

    while (!_disposed && generation == _sessionGeneration) {
      final batch = await _outbox.selectOrderedPendingBatch(
        limit: _pushBatchSize,
      );
      if (batch.isEmpty) {
        _lastKnownPendingCount = 0;
        break;
      }

      final opIds =
          batch.map((SyncOutboxData r) => r.operationId).toList(growable: false);
      final byOpId = <String, SyncOutboxData>{
        for (final row in batch) row.operationId: row,
      };

      await _outbox.markInFlight(opIds);

      final operations = batch
          .map(_rowToPushOperation)
          .toList(growable: false);

      SyncPushResponseDto pushResponse;
      try {
        final response = await _dio.post<Map<String, Object?>>(
          '/sync/push',
          cancelToken: cancelToken,
          data: <String, Object?>{
            'operations': operations
                .map((SyncPushOperationDto op) => op.toJson())
                .toList(growable: false),
          },
        );
        final data = response.data;
        if (data == null) {
          throw const FormatException('Empty /sync/push response body.');
        }
        pushResponse = SyncPushResponseDto.fromJson(data);
      } on DioException catch (err) {
        if (err.type == DioExceptionType.cancel ||
            _disposed ||
            generation != _sessionGeneration) {
          return const SyncRunResult.skippedUnauthenticated();
        }
        final failure = ApiFailure.fromDioException(err);
        _lastKnownPendingCount = math.max(_lastKnownPendingCount, opIds.length);
        await _outbox.revertBatchToPending(
          opIds,
          errorMessage: failure.message,
        );
        throw failure;
      } on FormatException catch (err) {
        if (_disposed || generation != _sessionGeneration) {
          return const SyncRunResult.skippedUnauthenticated();
        }
        _lastKnownPendingCount = math.max(_lastKnownPendingCount, opIds.length);
        await _outbox.revertBatchToPending(opIds, errorMessage: err.message);
        throw ApiFailure(code: 'INVALID_RESPONSE', message: err.message);
      }

      if (!await _isSessionStillActive(userId, generation)) {
        return const SyncRunResult.skippedUnauthenticated();
      }

      final ackedOperationIds = <String>[];
      var abortedByLogout = false;
      await _db.transaction(() async {
        if (!await _isSessionStillActive(userId, generation)) {
          abortedByLogout = true;
          return;
        }
        for (final result in pushResponse.results) {
          final original = byOpId[result.operationId];
          if (original == null) {
            continue;
          }

          switch (result.status) {
            case SyncPushResultStatus.applied:
              appliedCount++;
              ackedOperationIds.add(result.operationId);
              if (result.serverSnapshot != null) {
                final hasNewer = await _outbox.hasNewerLocalMutation(
                  entityType: original.entityType,
                  entityId: original.entityId,
                  updatedAtMs: result.serverUpdatedAtMs,
                );
                if (!hasNewer) {
                  await _applier.applyAuthoritativeSnapshot(
                    entityType: original.entityType,
                    entityId: original.entityId,
                    snapshot: result.serverSnapshot!,
                    userId: userId,
                    serverVersion: result.serverVersion,
                    serverUpdatedAtMs: result.serverUpdatedAtMs,
                  );
                }
              } else {
                await _applier.markSyncedVersion(
                  entityType: original.entityType,
                  entityId: original.entityId,
                  version: result.serverVersion,
                  updatedAtMs: result.serverUpdatedAtMs,
                );
              }
            case SyncPushResultStatus.duplicateIgnored:
              duplicateCount++;
              ackedOperationIds.add(result.operationId);
              await _applier.markSyncedVersion(
                entityType: original.entityType,
                entityId: original.entityId,
                version: result.serverVersion,
                updatedAtMs: result.serverUpdatedAtMs,
              );
            case SyncPushResultStatus.staleConflict:
              staleCount++;
              ackedOperationIds.add(result.operationId);
              if (result.serverSnapshot != null) {
                final hasNewer = await _outbox.hasNewerLocalMutation(
                  entityType: original.entityType,
                  entityId: original.entityId,
                  updatedAtMs: result.serverUpdatedAtMs,
                );
                if (!hasNewer) {
                  await _applier.applyAuthoritativeSnapshot(
                    entityType: original.entityType,
                    entityId: original.entityId,
                    snapshot: result.serverSnapshot!,
                    userId: userId,
                    serverVersion: result.serverVersion,
                    serverUpdatedAtMs: result.serverUpdatedAtMs,
                  );
                }
              }
            case SyncPushResultStatus.rejected:
              rejectedCount++;
              await (_db.update(_db.syncOutbox)
                    ..where(
                      ($SyncOutboxTable t) =>
                          t.operationId.equals(result.operationId),
                    ))
                  .write(
                SyncOutboxCompanion(
                  status: const Value<String>(SyncOutboxStatus.failedPermanent),
                  retryCount: Value<int>(original.retryCount + 1),
                  lastError: Value<String?>(result.errorCode ?? 'REJECTED'),
                ),
              );
            default:
              await (_db.update(_db.syncOutbox)
                    ..where(
                      ($SyncOutboxTable t) =>
                          t.operationId.equals(result.operationId),
                    ))
                  .write(
                SyncOutboxCompanion(
                  status: const Value<String>(SyncOutboxStatus.pending),
                  retryCount: Value<int>(original.retryCount + 1),
                  lastError: Value<String?>('UNKNOWN_STATUS_${result.status}'),
                ),
              );
          }
        }

        if (ackedOperationIds.isNotEmpty) {
          await (_db.delete(_db.syncOutbox)
                ..where(
                  ($SyncOutboxTable t) => t.operationId.isIn(ackedOperationIds),
                ))
              .go();
        }

        await _updateWatermark(lastPushedAtMs: _clock.nowUtcMs());
      });

      if (abortedByLogout || _disposed || generation != _sessionGeneration) {
        return const SyncRunResult.skippedUnauthenticated();
      }

      if (batch.length < _pushBatchSize) {
        break;
      }
    }

    return SyncRunResult(
      skippedBusy: false,
      skippedUnauthenticated: false,
      skippedOffline: false,
      pushedApplied: appliedCount,
      pushedDuplicateIgnored: duplicateCount,
      pushedStaleConflicts: staleCount,
      pushedRejected: rejectedCount,
      pulledChanges: 0,
    );
  }

  Future<SyncRunResult> _pullInternal({
    required String userId,
    required int generation,
    required CancelToken cancelToken,
  }) async {
    final existingMeta = await (_db.select(_db.syncMetadata)
          ..where(
            ($SyncMetadataTable t) =>
                t.streamKey.equals(SyncStreamKeys.userSync),
          ))
        .getSingleOrNull();

    var cursorTs = existingMeta?.cursorTs;
    var cursorId = existingMeta?.cursorId;
    var pulledCount = 0;

    while (!_disposed && generation == _sessionGeneration) {
      final queryParams = <String, Object?>{'limit': _pullPageLimit};
      if (cursorTs != null && cursorTs.isNotEmpty) {
        if (!isValidRfc3339Milli(cursorTs)) {
          throw FormatException('Invalid stored cursor_ts: $cursorTs');
        }
        queryParams['since'] = cursorTs;
        if (cursorId != null && cursorId.isNotEmpty) {
          queryParams['cursor_id'] = cursorId;
        }
      }

      SyncPullResponseDto pullResponse;
      try {
        final response = await _dio.get<Map<String, Object?>>(
          '/sync/pull',
          cancelToken: cancelToken,
          queryParameters: queryParams,
        );
        final data = response.data;
        if (data == null) {
          throw const FormatException('Empty /sync/pull response body.');
        }
        pullResponse = SyncPullResponseDto.fromJson(data);
      } on DioException catch (err) {
        if (err.type == DioExceptionType.cancel ||
            _disposed ||
            generation != _sessionGeneration) {
          return const SyncRunResult.skippedUnauthenticated();
        }
        throw ApiFailure.fromDioException(err);
      } on FormatException catch (err) {
        if (_disposed || generation != _sessionGeneration) {
          return const SyncRunResult.skippedUnauthenticated();
        }
        throw ApiFailure(code: 'INVALID_RESPONSE', message: err.message);
      }

      if (!await _isSessionStillActive(userId, generation)) {
        return const SyncRunResult.skippedUnauthenticated();
      }

      final nextTs = pullResponse.nextCursorTs ?? cursorTs;
      final nextId = pullResponse.nextCursorId ?? cursorId;
      if (nextTs != null && !isValidRfc3339Milli(nextTs)) {
        throw ApiFailure(
          code: 'INVALID_RESPONSE',
          message: 'Server returned non-RFC3339Milli cursor_ts: $nextTs',
        );
      }

      var abortedByLogout = false;
      await _db.transaction(() async {
        if (!await _isSessionStillActive(userId, generation)) {
          abortedByLogout = true;
          return;
        }
        for (final change in pullResponse.changes) {
          final applied = await _applier.applyPulledChange(
            change,
            userId: userId,
          );
          if (applied) {
            pulledCount++;
          }
        }

        await _updateWatermark(
          cursorTs: nextTs,
          cursorId: nextId,
          lastPulledAtMs: _clock.nowUtcMs(),
        );
      });

      if (abortedByLogout || _disposed || generation != _sessionGeneration) {
        return const SyncRunResult.skippedUnauthenticated();
      }

      final cursorAdvanced = nextTs != cursorTs || nextId != cursorId;
      cursorTs = nextTs;
      cursorId = nextId;

      if (!pullResponse.hasMore ||
          pullResponse.changes.isEmpty ||
          !cursorAdvanced) {
        break;
      }
    }

    return SyncRunResult(
      skippedBusy: false,
      skippedUnauthenticated: false,
      skippedOffline: false,
      pushedApplied: 0,
      pushedDuplicateIgnored: 0,
      pushedStaleConflicts: 0,
      pushedRejected: 0,
      pulledChanges: pulledCount,
      nextCursorTs: cursorTs,
      nextCursorId: cursorId,
    );
  }

  SyncPushOperationDto _rowToPushOperation(SyncOutboxData row) {
    Map<String, Object?>? payload;
    if (row.opType == SyncOpTypes.upsert) {
      final decoded = jsonDecode(row.payloadJson);
      if (decoded is Map<String, Object?>) {
        payload = decoded;
      }
    }
    return SyncPushOperationDto(
      operationId: row.operationId,
      entityType: row.entityType,
      entityId: row.entityId,
      opType: row.opType,
      baseVersion: row.baseVersion,
      clientUpdatedAtMs: row.clientUpdatedAtMs,
      payload: payload,
    );
  }

  Future<void> _updateWatermark({
    String? cursorTs,
    String? cursorId,
    int? lastPulledAtMs,
    int? lastPushedAtMs,
  }) async {
    final existing = await (_db.select(_db.syncMetadata)
          ..where(
            ($SyncMetadataTable t) =>
                t.streamKey.equals(SyncStreamKeys.userSync),
          ))
        .getSingleOrNull();

    await _db.into(_db.syncMetadata).insertOnConflictUpdate(
          SyncMetadataCompanion(
            streamKey: const Value<String>(SyncStreamKeys.userSync),
            cursorTs: Value<String?>(cursorTs ?? existing?.cursorTs),
            cursorId: Value<String?>(cursorId ?? existing?.cursorId),
            exercisesCatalogEtag: Value<String?>(
              existing?.exercisesCatalogEtag,
            ),
            foodsCatalogEtag: Value<String?>(
              existing?.foodsCatalogEtag,
            ),
            lastPulledAtMs: Value<int?>(
              lastPulledAtMs ?? existing?.lastPulledAtMs,
            ),
            lastPushedAtMs: Value<int?>(
              lastPushedAtMs ?? existing?.lastPushedAtMs,
            ),
          ),
        );
  }

  void _scheduleDebouncedSync() {
    _cancelDebounceTimer();
    late final Timer timer;
    timer = Timer(_outboxDebounce, () {
      _sessionLifecycle?.unregisterTimer(timer);
      if (identical(_debounceTimer, timer)) {
        _debounceTimer = null;
      }
      if (_started && !_disposed) {
        unawaited(_triggerBackgroundSync());
      }
    });
    _debounceTimer = timer;
    _sessionLifecycle?.registerTimer(timer);
  }

  Future<void> _triggerBackgroundSync() async {
    if (_disposed || !_started) {
      return;
    }
    try {
      final result = await syncNow();
      if (!result.skippedBusy && !result.skippedOffline) {
        _consecutiveFailures = 0;
        _cancelBackoffTimer();
      }
    } on ApiFailure {
      _scheduleBackoffRetry();
    } on Object {
      _scheduleBackoffRetry();
    }
  }

  void _scheduleBackoffRetry() {
    if (_disposed || !_started) {
      return;
    }
    _consecutiveFailures++;
    final exponent = math.min(_consecutiveFailures - 1, 10);
    final rawMs = _initialBackoff.inMilliseconds * (1 << exponent);
    final clampedMs = math.min(rawMs, _maxBackoff.inMilliseconds);
    final delay = Duration(milliseconds: clampedMs);

    _cancelBackoffTimer();
    late final Timer timer;
    timer = Timer(delay, () {
      _sessionLifecycle?.unregisterTimer(timer);
      if (identical(_backoffTimer, timer)) {
        _backoffTimer = null;
      }
      if (_started && !_disposed) {
        unawaited(_triggerBackgroundSync());
      }
    });
    _backoffTimer = timer;
    _sessionLifecycle?.registerTimer(timer);
  }

  void _cancelBackoffTimer() {
    final timer = _backoffTimer;
    _backoffTimer = null;
    if (timer != null) {
      timer.cancel();
      _sessionLifecycle?.unregisterTimer(timer);
    }
  }

  void _cancelDebounceTimer() {
    final timer = _debounceTimer;
    _debounceTimer = null;
    if (timer != null) {
      timer.cancel();
      _sessionLifecycle?.unregisterTimer(timer);
    }
  }
}
