import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import 'package:iron_mobile/core/auth/auth_models.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/network/dio_client.dart';
import 'package:iron_mobile/core/sync/outbox_manager.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:iron_mobile/core/time/iron_clock.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/nutrition_calculator.dart';

/// Input for updating user profile fields offline-first (never modifies entitlements).
final class UpdateUserProfileInput {
  const UpdateUserProfileInput({
    this.displayName,
    this.bio,
    this.specialty,
    this.avatarPreset,
    this.clearAvatarPreset = false,
    this.birthDateIso,
    this.clearBirthDate = false,
    this.biologicalSex,
    this.clearBiologicalSex = false,
    this.heightCm,
    this.clearHeightCm = false,
    this.startWeightKg,
    this.clearStartWeightKg = false,
    this.goalWeightKg,
    this.clearGoalWeightKg = false,
  });

  final String? displayName;
  final String? bio;
  final AthleteSpecialty? specialty;
  final String? avatarPreset;
  final bool clearAvatarPreset;
  final String? birthDateIso;
  final bool clearBirthDate;
  final BiologicalSex? biologicalSex;
  final bool clearBiologicalSex;
  final double? heightCm;
  final bool clearHeightCm;
  final double? startWeightKg;
  final bool clearStartWeightKg;
  final double? goalWeightKg;
  final bool clearGoalWeightKg;
}

/// Offline-first repository for `UserProfile`, read-only `UserEntitlements`,
/// and live `@handle` availability / updates.
final class UserProfileRepository {
  UserProfileRepository({
    required AppDatabase db,
    required OutboxManager outbox,
    required Dio dio,
    required IronClock clock,
  })  : _db = db,
        _outbox = outbox,
        _dio = dio,
        _clock = clock;

  static final RegExp _handleRx = RegExp(r'^[a-zA-Z0-9_]{3,24}$');
  static final RegExp _isoDateRx = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  final AppDatabase _db;
  final OutboxManager _outbox;
  final Dio _dio;
  final IronClock _clock;

  /// Reactive Drift stream combining [LocalUsers] with latest [LocalWeightEntries].
  Stream<UserProfileEntity?> watchProfile(String userId) {
    final userStream = (_db.select(_db.localUsers)
          ..where(
            ($LocalUsersTable t) =>
                t.id.equals(userId) & t.deletedAtMs.isNull(),
          )
          ..limit(1))
        .watchSingleOrNull();

    final latestWeightStream = (_db.select(_db.localWeightEntries)
          ..where(
            ($LocalWeightEntriesTable t) =>
                t.userId.equals(userId) & t.deletedAtMs.isNull(),
          )
          ..orderBy(<OrderingTerm Function($LocalWeightEntriesTable)>[
            ($LocalWeightEntriesTable t) => OrderingTerm.desc(t.recordedAtMs),
            ($LocalWeightEntriesTable t) => OrderingTerm.desc(t.id),
          ])
          ..limit(1))
        .watchSingleOrNull();

    return _combineLatest2<LocalUser?, LocalWeightEntry?, UserProfileEntity?>(
      userStream,
      latestWeightStream,
      (LocalUser? user, LocalWeightEntry? latestWeight) {
        if (user == null) {
          return null;
        }
        return _mapUserToEntity(user, latestWeight?.weightKg);
      },
    );
  }

  /// Updates editable profile fields atomically in Drift and `sync_outbox`.
  /// Entitlements (`planTier`, `maxCustomExercises`, `maxCustomWorkouts`) are strictly read-only.
  Future<UserProfileEntity> updateProfile(
    String userId,
    UpdateUserProfileInput input,
  ) async {
    final nowMs = _clock.nowUtcMs();
    final nowUtc = _clock.nowUtc();

    return _db.transaction(() async {
      final existing = await (_db.select(_db.localUsers)
            ..where(
              ($LocalUsersTable t) =>
                  t.id.equals(userId) & t.deletedAtMs.isNull(),
            ))
          .getSingleOrNull();
      if (existing == null) {
        throw const DomainValidationFailure(
          field: 'user_id',
          message: 'Active user profile not found in local database.',
        );
      }

      var displayName = existing.displayName;
      if (input.displayName != null) {
        final trimmed = input.displayName!.trim();
        if (trimmed.length < 2 || trimmed.length > 60) {
          throw const DomainValidationFailure(
            field: 'display_name',
            message: 'display_name must be between 2 and 60 characters.',
          );
        }
        displayName = trimmed;
      }

      var bio = existing.bio;
      if (input.bio != null) {
        final trimmed = input.bio!.trim();
        if (trimmed.length > 180) {
          throw const DomainValidationFailure(
            field: 'bio',
            message: 'bio must be at most 180 characters.',
          );
        }
        bio = trimmed;
      }

      final specialty = input.specialty?.wireValue ?? existing.specialty;

      final avatarPreset = input.clearAvatarPreset
          ? null
          : (input.avatarPreset != null
              ? (input.avatarPreset!.trim().isEmpty
                  ? null
                  : input.avatarPreset!.trim())
              : existing.avatarPreset);

      String? birthDateIso = existing.birthDateIso;
      if (input.clearBirthDate) {
        birthDateIso = null;
      } else if (input.birthDateIso != null) {
        final trimmed = input.birthDateIso!.trim();
        if (!_isoDateRx.hasMatch(trimmed)) {
          throw const DomainValidationFailure(
            field: 'birth_date',
            message: 'birth_date must match YYYY-MM-DD.',
          );
        }
        final parsed = DateTime.tryParse('${trimmed}T00:00:00Z');
        if (parsed == null) {
          throw const DomainValidationFailure(
            field: 'birth_date',
            message: 'birth_date is not a valid calendar date.',
          );
        }
        final age = NutritionCalculator.calculateAgeYears(parsed, nowUtc);
        if (age < 13 || age > 120) {
          throw const DomainValidationFailure(
            field: 'birth_date',
            message: 'age must be between 13 and 120 years.',
          );
        }
        birthDateIso = trimmed;
      }

      final biologicalSex = input.clearBiologicalSex
          ? null
          : (input.biologicalSex?.wireValue ?? existing.biologicalSex);

      final heightCm = _validateOptionalRange(
        value: input.heightCm,
        clear: input.clearHeightCm,
        fallback: existing.heightCm,
        min: 80,
        max: 260,
        field: 'height_cm',
      );
      final startWeightKg = _validateOptionalRange(
        value: input.startWeightKg,
        clear: input.clearStartWeightKg,
        fallback: existing.startWeightKg,
        min: 20,
        max: 400,
        field: 'start_weight_kg',
      );
      final goalWeightKg = _validateOptionalRange(
        value: input.goalWeightKg,
        clear: input.clearGoalWeightKg,
        fallback: existing.goalWeightKg,
        min: 20,
        max: 400,
        field: 'goal_weight_kg',
      );

      final nextVersion = existing.version + 1;

      await (_db.update(_db.localUsers)
            ..where(($LocalUsersTable t) => t.id.equals(userId)))
          .write(
        LocalUsersCompanion(
          displayName: Value<String>(displayName),
          bio: Value<String>(bio),
          specialty: Value<String>(specialty),
          avatarPreset: Value<String?>(avatarPreset),
          birthDateIso: Value<String?>(birthDateIso),
          biologicalSex: Value<String?>(biologicalSex),
          heightCm: Value<double?>(heightCm),
          startWeightKg: Value<double?>(startWeightKg),
          goalWeightKg: Value<double?>(goalWeightKg),
          version: Value<int>(nextVersion),
          updatedAtMs: Value<int>(nowMs),
        ),
      );

      final syncPayload = <String, Object?>{
        'display_name': displayName,
        'bio': bio,
        'specialty': specialty,
        'avatar_preset': avatarPreset,
        'birth_date': birthDateIso,
        'biological_sex': biologicalSex,
        'height_cm': heightCm,
        'start_weight_kg': startWeightKg,
        'goal_weight_kg': goalWeightKg,
      };

      await _outbox.enqueueUpsert(
        entityType: SyncEntityTypes.userProfile,
        entityId: userId,
        payload: syncPayload,
        baseVersion: existing.version,
        clientUpdatedAtMs: nowMs,
      );

      final updatedRow = await (_db.select(_db.localUsers)
            ..where(($LocalUsersTable t) => t.id.equals(userId)))
          .getSingle();
      final latestWt = await (_db.select(_db.localWeightEntries)
            ..where(
              ($LocalWeightEntriesTable t) =>
                  t.userId.equals(userId) & t.deletedAtMs.isNull(),
            )
            ..orderBy(<OrderingTerm Function($LocalWeightEntriesTable)>[
              ($LocalWeightEntriesTable t) => OrderingTerm.desc(t.recordedAtMs),
              ($LocalWeightEntriesTable t) => OrderingTerm.desc(t.id),
            ])
            ..limit(1))
          .getSingleOrNull();

      return _mapUserToEntity(updatedRow, latestWt?.weightKg);
    });
  }

  /// Checks live case-insensitive availability of [rawHandle] via `GET /users/handles/availability`.
  Future<HandleAvailabilityEntity> checkHandleAvailability(
    String rawHandle,
  ) async {
    final cleaned = _normalizeHandleInput(rawHandle);
    try {
      final response = await _dio.get<Map<String, Object?>>(
        '/users/handles/availability',
        queryParameters: <String, Object?>{'handle': cleaned},
      );
      final data = response.data;
      if (data == null) {
        throw const ApiFailure(
          code: 'INVALID_RESPONSE',
          message: 'Empty handle availability response.',
        );
      }
      final handle = data['handle'];
      final normalized = data['normalized_handle'];
      final available = data['available'];
      final reason = data['reason'];
      if (handle is! String || normalized is! String || available is! bool) {
        throw const ApiFailure(
          code: 'INVALID_RESPONSE',
          message: 'Malformed HandleAvailabilityResponse.',
        );
      }
      return HandleAvailabilityEntity(
        handle: handle,
        normalizedHandle: normalized,
        available: available,
        reason: reason is String ? reason : null,
      );
    } on DioException catch (err) {
      throw ApiFailure.fromDioException(err);
    }
  }

  /// Updates the user's unique case-insensitive `@handle` via `PATCH /users/me/handle`
  /// and caches the updated profile atomically in Drift.
  Future<UserProfileEntity> updateHandle(String rawHandle) async {
    final cleaned = _normalizeHandleInput(rawHandle);
    try {
      final response = await _dio.patch<Map<String, Object?>>(
        '/users/me/handle',
        data: <String, Object?>{'handle': cleaned},
      );
      final data = response.data;
      if (data == null) {
        throw const ApiFailure(
          code: 'INVALID_RESPONSE',
          message: 'Empty update handle response.',
        );
      }
      final dto = UserProfileDto.fromJson(data);
      await _upsertServerProfileSafely(dto);
      final row = await (_db.select(_db.localUsers)
            ..where(($LocalUsersTable t) => t.id.equals(dto.id)))
          .getSingle();
      return _mapUserToEntity(row, dto.currentWeightKg);
    } on DioException catch (err) {
      throw ApiFailure.fromDioException(err);
    } on FormatException catch (err) {
      throw ApiFailure(code: 'INVALID_RESPONSE', message: err.message);
    }
  }

  /// Fetches authoritative `GET /users/me` (including server entitlements) into Drift.
  Future<UserProfileEntity> refreshFromServer() async {
    try {
      final response = await _dio.get<Map<String, Object?>>('/users/me');
      final data = response.data;
      if (data == null) {
        throw const ApiFailure(
          code: 'INVALID_RESPONSE',
          message: 'Empty /users/me response.',
        );
      }
      final dto = UserProfileDto.fromJson(data);
      await _upsertServerProfileSafely(dto);
      final row = await (_db.select(_db.localUsers)
            ..where(($LocalUsersTable t) => t.id.equals(dto.id)))
          .getSingle();
      return _mapUserToEntity(row, dto.currentWeightKg);
    } on DioException catch (err) {
      throw ApiFailure.fromDioException(err);
    } on FormatException catch (err) {
      throw ApiFailure(code: 'INVALID_RESPONSE', message: err.message);
    }
  }

  Future<void> _upsertServerProfileSafely(UserProfileDto dto) async {
    await _db.transaction(() async {
      final hasPendingEdit = await _outbox.hasNewerLocalMutation(
        entityType: SyncEntityTypes.userProfile,
        entityId: dto.id,
        updatedAtMs: 0,
      );
      if (!hasPendingEdit) {
        await _db
            .into(_db.localUsers)
            .insertOnConflictUpdate(dto.toLocalUserCompanion());
        return;
      }

      // Preserve uncommitted local profile fields while still updating server-owned
      // handle, email, avatar URL, and entitlements.
      await (_db.update(_db.localUsers)
            ..where(($LocalUsersTable t) => t.id.equals(dto.id)))
          .write(
        LocalUsersCompanion(
          email: Value<String>(dto.email),
          handle: Value<String>(dto.handle),
          avatarUrl: Value<String?>(dto.avatarUrl),
          planTier: Value<String>(dto.entitlements.planTier),
          maxCustomExercises: Value<int?>(dto.entitlements.maxCustomExercises),
          maxCustomWorkouts: Value<int?>(dto.entitlements.maxCustomWorkouts),
          entitlementValidUntilMs: Value<int?>(dto.entitlements.validUntilMs),
          version: Value<int>(dto.version),
        ),
      );
    });
  }

  UserProfileEntity _mapUserToEntity(
    LocalUser row,
    double? latestLoggedWeightKg,
  ) {
    final currentWeightKg = latestLoggedWeightKg ?? row.startWeightKg;
    int? ageYears;
    if (row.birthDateIso != null) {
      final birth = DateTime.tryParse('${row.birthDateIso}T00:00:00Z');
      if (birth != null) {
        ageYears =
            NutritionCalculator.calculateAgeYears(birth, _clock.nowUtc());
      }
    }
    double? bmi;
    if (currentWeightKg != null && row.heightCm != null) {
      bmi = NutritionCalculator.calculateBmi(
        weightKg: currentWeightKg,
        heightCm: row.heightCm!,
      );
    }

    return UserProfileEntity(
      id: row.id,
      email: row.email,
      displayName: row.displayName,
      handle: row.handle,
      bio: row.bio,
      specialty: AthleteSpecialty.fromWire(row.specialty),
      avatarPreset: row.avatarPreset,
      avatarUrl: row.avatarUrl,
      birthDateIso: row.birthDateIso,
      ageYears: ageYears,
      biologicalSex: BiologicalSex.tryFromWire(row.biologicalSex),
      heightCm: row.heightCm,
      startWeightKg: row.startWeightKg,
      goalWeightKg: row.goalWeightKg,
      currentWeightKg: currentWeightKg,
      bmi: bmi,
      entitlements: UserEntitlementsEntity(
        planTier: PlanTier.fromWire(row.planTier),
        maxCustomExercises: row.maxCustomExercises,
        maxCustomWorkouts: row.maxCustomWorkouts,
        validUntilMs: row.entitlementValidUntilMs,
      ),
      version: row.version,
      createdAtMs: row.createdAtMs,
      updatedAtMs: row.updatedAtMs,
    );
  }

  String _normalizeHandleInput(String raw) {
    var trimmed = raw.trim();
    if (trimmed.startsWith('@')) {
      trimmed = trimmed.substring(1);
    }
    if (!_handleRx.hasMatch(trimmed)) {
      throw const DomainValidationFailure(
        field: 'handle',
        message: 'Handle must match ^[a-zA-Z0-9_]{3,24}\$.',
      );
    }
    return trimmed;
  }

  double? _validateOptionalRange({
    required double? value,
    required bool clear,
    required double? fallback,
    required double min,
    required double max,
    required String field,
  }) {
    if (clear) {
      return null;
    }
    if (value == null) {
      return fallback;
    }
    if (value.isNaN || value.isInfinite || value < min || value > max) {
      throw DomainValidationFailure(
        field: field,
        message: '$field must be between $min and $max.',
      );
    }
    return (value * 100.0).round() / 100.0;
  }
}

Stream<R> _combineLatest2<A, B, R>(
  Stream<A> streamA,
  Stream<B> streamB,
  R Function(A a, B b) combiner,
) {
  late StreamController<R> controller;
  StreamSubscription<A>? subA;
  StreamSubscription<B>? subB;
  A? latestA;
  B? latestB;
  var hasA = false;
  var hasB = false;
  var doneCount = 0;

  void emitIfReady() {
    if (hasA && hasB && !controller.isClosed) {
      controller.add(combiner(latestA as A, latestB as B));
    }
  }

  void handleUpstreamDone() {
    doneCount++;
    if (doneCount >= 2 && !controller.isClosed) {
      unawaited(controller.close());
    }
  }

  controller = StreamController<R>.broadcast(
    onListen: () {
      doneCount = 0;
      subA = streamA.listen(
        (A a) {
          latestA = a;
          hasA = true;
          emitIfReady();
        },
        onError: controller.addError,
        onDone: handleUpstreamDone,
      );
      subB = streamB.listen(
        (B b) {
          latestB = b;
          hasB = true;
          emitIfReady();
        },
        onError: controller.addError,
        onDone: handleUpstreamDone,
      );
    },
    onCancel: () {
      if (subA != null) {
        unawaited(subA!.cancel());
        subA = null;
      }
      if (subB != null) {
        unawaited(subB!.cancel());
        subB = null;
      }
      hasA = false;
      hasB = false;
      latestA = null;
      latestB = null;
    },
  );

  return controller.stream;
}
