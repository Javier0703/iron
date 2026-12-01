import 'package:drift/drift.dart' show Value;

import 'package:iron_mobile/core/database/app_database.dart';

/// Server-computed subscription entitlements (`free` vs `vip`) matching `UserEntitlements`.
final class UserEntitlementsDto {
  const UserEntitlementsDto({
    required this.planTier,
    this.maxCustomExercises,
    this.maxCustomWorkouts,
    this.validUntilMs,
  });

  factory UserEntitlementsDto.fromJson(Map<String, Object?> json) {
    final planTier = json['plan_tier'];
    if (planTier is! String || planTier.isEmpty) {
      throw const FormatException('UserEntitlementsDto: missing plan_tier');
    }
    return UserEntitlementsDto(
      planTier: planTier,
      maxCustomExercises: _asNullableInt(json['max_custom_exercises']),
      maxCustomWorkouts: _asNullableInt(json['max_custom_workouts']),
      validUntilMs: _asNullableInt(json['valid_until_ms']),
    );
  }

  final String planTier;
  final int? maxCustomExercises;
  final int? maxCustomWorkouts;
  final int? validUntilMs;
}

/// Authenticated user profile DTO matching `#/components/schemas/UserProfile` in `openapi.yaml`.
final class UserProfileDto {
  const UserProfileDto({
    required this.id,
    required this.email,
    required this.displayName,
    required this.handle,
    required this.bio,
    required this.specialty,
    required this.entitlements,
    required this.version,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.avatarPreset,
    this.avatarUrl,
    this.birthDate,
    this.ageYears,
    this.biologicalSex,
    this.heightCm,
    this.startWeightKg,
    this.goalWeightKg,
    this.currentWeightKg,
    this.bmi,
  });

  factory UserProfileDto.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final email = json['email'];
    final displayName = json['display_name'];
    final handle = json['handle'];
    final entitlementsRaw = json['entitlements'];
    final version = _asNullableInt(json['version']);
    final createdAtMs = _asNullableInt(json['created_at_ms']);
    final updatedAtMs = _asNullableInt(json['updated_at_ms']);

    if (id is! String ||
        email is! String ||
        displayName is! String ||
        handle is! String ||
        entitlementsRaw is! Map<String, Object?> ||
        version == null ||
        createdAtMs == null ||
        updatedAtMs == null) {
      throw const FormatException('UserProfileDto: missing required fields');
    }

    return UserProfileDto(
      id: id,
      email: email,
      displayName: displayName,
      handle: handle,
      bio: _asNullableString(json['bio']) ?? '',
      specialty: _asNullableString(json['specialty']) ?? 'general',
      avatarPreset: _asNullableString(json['avatar_preset']),
      avatarUrl: _asNullableString(json['avatar_url']),
      birthDate: _asNullableString(json['birth_date']),
      ageYears: _asNullableInt(json['age_years']),
      biologicalSex: _asNullableString(json['biological_sex']),
      heightCm: _asNullableDouble(json['height_cm']),
      startWeightKg: _asNullableDouble(json['start_weight_kg']),
      goalWeightKg: _asNullableDouble(json['goal_weight_kg']),
      currentWeightKg: _asNullableDouble(json['current_weight_kg']),
      bmi: _asNullableDouble(json['bmi']),
      entitlements: UserEntitlementsDto.fromJson(entitlementsRaw),
      version: version,
      createdAtMs: createdAtMs,
      updatedAtMs: updatedAtMs,
    );
  }

  final String id;
  final String email;
  final String displayName;
  final String handle;
  final String bio;
  final String specialty;
  final String? avatarPreset;
  final String? avatarUrl;
  final String? birthDate;
  final int? ageYears;
  final String? biologicalSex;
  final double? heightCm;
  final double? startWeightKg;
  final double? goalWeightKg;
  final double? currentWeightKg;
  final double? bmi;
  final UserEntitlementsDto entitlements;
  final int version;
  final int createdAtMs;
  final int updatedAtMs;

  LocalUsersCompanion toLocalUserCompanion() {
    return LocalUsersCompanion(
      id: Value<String>(id),
      email: Value<String>(email),
      handle: Value<String>(handle),
      displayName: Value<String>(displayName),
      bio: Value<String>(bio),
      specialty: Value<String>(specialty),
      avatarPreset: Value<String?>(avatarPreset),
      avatarUrl: Value<String?>(avatarUrl),
      birthDateIso: Value<String?>(birthDate),
      biologicalSex: Value<String?>(biologicalSex),
      heightCm: Value<double?>(heightCm),
      startWeightKg: Value<double?>(startWeightKg),
      goalWeightKg: Value<double?>(goalWeightKg),
      planTier: Value<String>(entitlements.planTier),
      maxCustomExercises: Value<int?>(entitlements.maxCustomExercises),
      maxCustomWorkouts: Value<int?>(entitlements.maxCustomWorkouts),
      entitlementValidUntilMs: Value<int?>(entitlements.validUntilMs),
      version: Value<int>(version),
      createdAtMs: Value<int>(createdAtMs),
      updatedAtMs: Value<int>(updatedAtMs),
      deletedAtMs: const Value<int?>(null),
    );
  }
}

/// Auth session payload matching `#/components/schemas/AuthSessionResponse`.
final class AuthSessionDto {
  const AuthSessionDto({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAtMs,
    required this.user,
  });

  factory AuthSessionDto.fromJson(Map<String, Object?> json) {
    final accessToken = json['access_token'];
    final refreshToken = json['refresh_token'];
    final expiresAtMs = _asNullableInt(json['expires_at_ms']);
    final userRaw = json['user'];

    if (accessToken is! String ||
        accessToken.isEmpty ||
        refreshToken is! String ||
        refreshToken.isEmpty ||
        expiresAtMs == null ||
        userRaw is! Map<String, Object?>) {
      throw const FormatException('AuthSessionDto: missing required fields');
    }

    return AuthSessionDto(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAtMs: expiresAtMs,
      user: UserProfileDto.fromJson(userRaw),
    );
  }

  final String accessToken;
  final String refreshToken;
  final int expiresAtMs;
  final UserProfileDto user;
}

int? _asNullableInt(Object? raw) {
  if (raw == null) {
    return null;
  }
  if (raw is int) {
    return raw;
  }
  if (raw is num) {
    return raw.toInt();
  }
  throw FormatException('Expected int?, got ${raw.runtimeType}');
}

double? _asNullableDouble(Object? raw) {
  if (raw == null) {
    return null;
  }
  if (raw is num) {
    return raw.toDouble();
  }
  throw FormatException('Expected double?, got ${raw.runtimeType}');
}

String? _asNullableString(Object? raw) {
  if (raw == null) {
    return null;
  }
  if (raw is String) {
    return raw;
  }
  throw FormatException('Expected String?, got ${raw.runtimeType}');
}
