import 'dart:convert';

import 'package:flutter/foundation.dart' show listEquals;

import 'package:iron_mobile/core/database/app_database.dart';

/// Pure immutable domain representation of an exercise (public `wger` or custom `user`).
final class ExerciseEntity {
  const ExerciseEntity({
    required this.id,
    required this.name,
    required this.category,
    required this.source,
    required this.equipment,
    required this.primaryMuscle,
    required this.secondaryMuscles,
    required this.frontAnatomyZones,
    required this.backAnatomyZones,
    required this.trackingType,
    required this.visualRefs,
    required this.version,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.ownerUserId,
    this.wgerId,
    this.nameEs,
    this.nameEn,
    this.notes,
    this.cachedImagePath,
    this.deletedAtMs,
  });

  factory ExerciseEntity.fromLocalRow(LocalExercise row) {
    return ExerciseEntity(
      id: row.id,
      ownerUserId: row.ownerUserId,
      wgerId: row.wgerId,
      name: row.name,
      nameEs: row.nameEs,
      nameEn: row.nameEn,
      category: row.category,
      source: row.source,
      equipment: row.equipment,
      primaryMuscle: row.primaryMuscle,
      secondaryMuscles: _decodeJsonList(row.secondaryMusclesJson),
      frontAnatomyZones: _decodeJsonList(row.frontAnatomyZonesJson),
      backAnatomyZones: _decodeJsonList(row.backAnatomyZonesJson),
      trackingType: row.trackingType,
      notes: row.notes,
      cachedImagePath: row.cachedImagePath,
      visualRefs: _decodeJsonList(row.visualRefs),
      version: row.version,
      createdAtMs: row.createdAtMs,
      updatedAtMs: row.updatedAtMs,
      deletedAtMs: row.deletedAtMs,
    );
  }

  final String id;
  final String? ownerUserId;
  final int? wgerId;
  final String name;
  final String? nameEs;
  final String? nameEn;
  final String category;
  final String source;
  final String equipment;
  final String primaryMuscle;
  final List<String> secondaryMuscles;
  final List<String> frontAnatomyZones;
  final List<String> backAnatomyZones;
  final String trackingType;
  final String? notes;
  final String? cachedImagePath;
  final List<String> visualRefs;
  final int version;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;

  bool get isPublicCatalog => ownerUserId == null;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ExerciseEntity &&
            other.id == id &&
            other.ownerUserId == ownerUserId &&
            other.wgerId == wgerId &&
            other.name == name &&
            other.nameEs == nameEs &&
            other.nameEn == nameEn &&
            other.category == category &&
            other.source == source &&
            other.equipment == equipment &&
            other.primaryMuscle == primaryMuscle &&
            listEquals(other.secondaryMuscles, secondaryMuscles) &&
            listEquals(other.frontAnatomyZones, frontAnatomyZones) &&
            listEquals(other.backAnatomyZones, backAnatomyZones) &&
            other.trackingType == trackingType &&
            other.notes == notes &&
            other.cachedImagePath == cachedImagePath &&
            listEquals(other.visualRefs, visualRefs) &&
            other.version == version &&
            other.createdAtMs == createdAtMs &&
            other.updatedAtMs == updatedAtMs &&
            other.deletedAtMs == deletedAtMs;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        id,
        ownerUserId,
        wgerId,
        name,
        nameEs,
        nameEn,
        category,
        source,
        equipment,
        primaryMuscle,
        Object.hashAll(secondaryMuscles),
        Object.hashAll(frontAnatomyZones),
        Object.hashAll(backAnatomyZones),
        trackingType,
        notes,
        cachedImagePath,
        Object.hashAll(visualRefs),
        version,
        createdAtMs,
        updatedAtMs,
        deletedAtMs,
      ]);
}

List<String> _decodeJsonList(String raw) {
  if (raw.isEmpty) {
    return const <String>[];
  }
  final decoded = jsonDecode(raw);
  if (decoded is! List<Object?>) {
    return const <String>[];
  }
  return decoded.whereType<String>().toList(growable: false);
}
