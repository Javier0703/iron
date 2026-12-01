/// Push operation DTO matching `#/components/schemas/SyncPushOperation`.
final class SyncPushOperationDto {
  const SyncPushOperationDto({
    required this.operationId,
    required this.entityType,
    required this.entityId,
    required this.opType,
    required this.baseVersion,
    required this.clientUpdatedAtMs,
    this.payload,
  });

  final String operationId;
  final String entityType;
  final String entityId;
  final String opType;
  final int baseVersion;
  final int clientUpdatedAtMs;
  final Map<String, Object?>? payload;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'operation_id': operationId,
      'entity_type': entityType,
      'entity_id': entityId,
      'op_type': opType,
      'base_version': baseVersion,
      'client_updated_at_ms': clientUpdatedAtMs,
      'payload': payload,
    };
  }
}

/// Per-operation ack item matching `#/components/schemas/SyncPushResultItem`.
final class SyncPushResultItemDto {
  const SyncPushResultItemDto({
    required this.operationId,
    required this.entityId,
    required this.status,
    required this.serverVersion,
    required this.serverUpdatedAtMs,
    this.errorCode,
    this.serverSnapshot,
  });

  factory SyncPushResultItemDto.fromJson(Map<String, Object?> json) {
    final operationId = json['operation_id'];
    final entityId = json['entity_id'];
    final status = json['status'];
    final serverVersion = _requireInt(json['server_version'], 'server_version');
    final serverUpdatedAtMs =
        _requireInt(json['server_updated_at_ms'], 'server_updated_at_ms');
    final errorCode = json['error_code'];
    final snapshotRaw = json['server_snapshot'];

    if (operationId is! String || entityId is! String || status is! String) {
      throw const FormatException('SyncPushResultItemDto: invalid required fields');
    }

    return SyncPushResultItemDto(
      operationId: operationId,
      entityId: entityId,
      status: status,
      serverVersion: serverVersion,
      serverUpdatedAtMs: serverUpdatedAtMs,
      errorCode: errorCode is String ? errorCode : null,
      serverSnapshot:
          snapshotRaw is Map<String, Object?> ? snapshotRaw : null,
    );
  }

  final String operationId;
  final String entityId;
  final String status;
  final int serverVersion;
  final int serverUpdatedAtMs;
  final String? errorCode;
  final Map<String, Object?>? serverSnapshot;
}

/// Push response matching `#/components/schemas/SyncPushResponse`.
final class SyncPushResponseDto {
  const SyncPushResponseDto({
    required this.results,
    required this.serverTimeMs,
  });

  factory SyncPushResponseDto.fromJson(Map<String, Object?> json) {
    final resultsRaw = json['results'];
    final serverTimeMs = _requireInt(json['server_time_ms'], 'server_time_ms');
    if (resultsRaw is! List<Object?>) {
      throw const FormatException('SyncPushResponseDto: missing results list');
    }
    final items = <SyncPushResultItemDto>[];
    for (final raw in resultsRaw) {
      if (raw is! Map<String, Object?>) {
        throw const FormatException('SyncPushResponseDto: malformed result item');
      }
      items.add(SyncPushResultItemDto.fromJson(raw));
    }
    return SyncPushResponseDto(results: items, serverTimeMs: serverTimeMs);
  }

  final List<SyncPushResultItemDto> results;
  final int serverTimeMs;
}

/// Pull change record matching `#/components/schemas/SyncChangeRecord`.
final class SyncChangeRecordDto {
  const SyncChangeRecordDto({
    required this.entityType,
    required this.entityId,
    required this.version,
    required this.updatedAt,
    required this.updatedAtMs,
    required this.isDeleted,
    this.deletedAtMs,
    this.data,
  });

  factory SyncChangeRecordDto.fromJson(Map<String, Object?> json) {
    final entityType = json['entity_type'];
    final entityId = json['entity_id'];
    final version = _requireInt(json['version'], 'version');
    final updatedAt = json['updated_at'];
    final updatedAtMs = _requireInt(json['updated_at_ms'], 'updated_at_ms');
    final isDeleted = json['is_deleted'];
    final deletedAtMsRaw = json['deleted_at_ms'];
    final dataRaw = json['data'];

    if (entityType is! String ||
        entityId is! String ||
        updatedAt is! String ||
        isDeleted is! bool) {
      throw const FormatException('SyncChangeRecordDto: invalid required fields');
    }

    return SyncChangeRecordDto(
      entityType: entityType,
      entityId: entityId,
      version: version,
      updatedAt: updatedAt,
      updatedAtMs: updatedAtMs,
      deletedAtMs: deletedAtMsRaw == null
          ? null
          : _requireInt(deletedAtMsRaw, 'deleted_at_ms'),
      isDeleted: isDeleted,
      data: dataRaw is Map<String, Object?> ? dataRaw : null,
    );
  }

  final String entityType;
  final String entityId;
  final int version;
  final String updatedAt;
  final int updatedAtMs;
  final int? deletedAtMs;
  final bool isDeleted;
  final Map<String, Object?>? data;
}

/// Pull response matching `#/components/schemas/SyncPullResponse`.
final class SyncPullResponseDto {
  const SyncPullResponseDto({
    required this.changes,
    required this.hasMore,
    required this.serverTimeMs,
    this.nextCursorTs,
    this.nextCursorId,
  });

  factory SyncPullResponseDto.fromJson(Map<String, Object?> json) {
    final changesRaw = json['changes'];
    final hasMore = json['has_more'];
    final serverTimeMs = _requireInt(json['server_time_ms'], 'server_time_ms');
    final nextCursorTs = json['next_cursor_ts'];
    final nextCursorId = json['next_cursor_id'];

    if (changesRaw is! List<Object?> || hasMore is! bool) {
      throw const FormatException('SyncPullResponseDto: invalid required fields');
    }

    final changes = <SyncChangeRecordDto>[];
    for (final raw in changesRaw) {
      if (raw is! Map<String, Object?>) {
        throw const FormatException('SyncPullResponseDto: malformed change item');
      }
      changes.add(SyncChangeRecordDto.fromJson(raw));
    }

    return SyncPullResponseDto(
      changes: changes,
      nextCursorTs: nextCursorTs is String ? nextCursorTs : null,
      nextCursorId: nextCursorId is String ? nextCursorId : null,
      hasMore: hasMore,
      serverTimeMs: serverTimeMs,
    );
  }

  final List<SyncChangeRecordDto> changes;
  final String? nextCursorTs;
  final String? nextCursorId;
  final bool hasMore;
  final int serverTimeMs;
}

/// Deterministic summary of a `SyncEngine` push/pull cycle.
final class SyncRunResult {
  const SyncRunResult({
    required this.skippedBusy,
    required this.skippedUnauthenticated,
    required this.skippedOffline,
    required this.pushedApplied,
    required this.pushedDuplicateIgnored,
    required this.pushedStaleConflicts,
    required this.pushedRejected,
    required this.pulledChanges,
    this.nextCursorTs,
    this.nextCursorId,
  });

  const SyncRunResult.skippedBusy()
      : this(
          skippedBusy: true,
          skippedUnauthenticated: false,
          skippedOffline: false,
          pushedApplied: 0,
          pushedDuplicateIgnored: 0,
          pushedStaleConflicts: 0,
          pushedRejected: 0,
          pulledChanges: 0,
        );

  const SyncRunResult.skippedUnauthenticated()
      : this(
          skippedBusy: false,
          skippedUnauthenticated: true,
          skippedOffline: false,
          pushedApplied: 0,
          pushedDuplicateIgnored: 0,
          pushedStaleConflicts: 0,
          pushedRejected: 0,
          pulledChanges: 0,
        );

  const SyncRunResult.skippedOffline()
      : this(
          skippedBusy: false,
          skippedUnauthenticated: false,
          skippedOffline: true,
          pushedApplied: 0,
          pushedDuplicateIgnored: 0,
          pushedStaleConflicts: 0,
          pushedRejected: 0,
          pulledChanges: 0,
        );

  final bool skippedBusy;
  final bool skippedUnauthenticated;
  final bool skippedOffline;
  final int pushedApplied;
  final int pushedDuplicateIgnored;
  final int pushedStaleConflicts;
  final int pushedRejected;
  final int pulledChanges;
  final String? nextCursorTs;
  final String? nextCursorId;
}

int _requireInt(Object? raw, String fieldName) {
  if (raw is int) {
    return raw;
  }
  if (raw is num) {
    return raw.toInt();
  }
  throw FormatException('Expected int for $fieldName, got ${raw.runtimeType}');
}
