import 'package:drift/drift.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/network/dio_client.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';

/// Shared validation patterns and Drift/API mappers for nutrition entities.
final RegExp foodBarcodePattern = RegExp(r'^[A-Za-z0-9._:-]{4,64}$');
final RegExp nutritionIsoDatePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Normalizes text for accent-insensitive offline search in Spanish/English.
String normalizeNutritionSearchText(String raw) {
  final lower = raw.trim().toLowerCase();
  if (lower.isEmpty) {
    return '';
  }
  const replacements = <String, String>{
    'á': 'a',
    'à': 'a',
    'ä': 'a',
    'â': 'a',
    'é': 'e',
    'è': 'e',
    'ë': 'e',
    'ê': 'e',
    'í': 'i',
    'ì': 'i',
    'ï': 'i',
    'î': 'i',
    'ó': 'o',
    'ò': 'o',
    'ö': 'o',
    'ô': 'o',
    'ú': 'u',
    'ù': 'u',
    'ü': 'u',
    'û': 'u',
    'ñ': 'n',
  };
  final buffer = StringBuffer();
  for (var i = 0; i < lower.length; i++) {
    final ch = lower[i];
    buffer.write(replacements[ch] ?? ch);
  }
  return buffer.toString();
}

/// Validates and normalizes an ISO-8601 calendar date string (`YYYY-MM-DD`).
String validateNutritionIsoDate(String raw, {String field = 'diary_date'}) {
  final trimmed = raw.trim();
  if (!nutritionIsoDatePattern.hasMatch(trimmed)) {
    throw DomainValidationFailure(
      field: field,
      message: '$field must match YYYY-MM-DD.',
    );
  }
  final parsed = DateTime.tryParse('${trimmed}T00:00:00Z');
  if (parsed == null) {
    throw DomainValidationFailure(
      field: field,
      message: '$field must be a valid calendar date.',
    );
  }
  final formatted = '${parsed.year.toString().padLeft(4, '0')}-'
      '${parsed.month.toString().padLeft(2, '0')}-'
      '${parsed.day.toString().padLeft(2, '0')}';
  if (formatted != trimmed) {
    throw DomainValidationFailure(
      field: field,
      message: '$field must be a valid calendar date.',
    );
  }
  return trimmed;
}

/// Maps a Drift [LocalFood] row into a pure immutable [Food] entity.
Food foodFromLocalRow(LocalFood row) {
  return Food(
    id: row.id,
    ownerUserId: row.ownerUserId,
    name: row.name,
    brand: row.brand,
    barcode: row.barcode,
    source: FoodSource.fromWire(row.source),
    baseAmountG: row.baseAmountG,
    defaultServingG: row.defaultServingG,
    servingLabel: ServingLabel.fromWire(row.servingLabel),
    kcal: row.kcal,
    proteinG: row.proteinG,
    carbsG: row.carbsG,
    fatsG: row.fatsG,
    micronutrients: Micronutrients(
      sugarsG: row.sugarsG,
      fiberG: row.fiberG,
      saturatedFatG: row.saturatedFatG,
      monounsaturatedFatG: row.monounsaturatedFatG,
      polyunsaturatedFatG: row.polyunsaturatedFatG,
      transFatG: row.transFatG,
      saltG: row.saltG,
      sodiumMg: row.sodiumMg,
      cholesterolMg: row.cholesterolMg,
    ),
    version: row.version,
    createdAtMs: row.createdAtMs,
    updatedAtMs: row.updatedAtMs,
    deletedAtMs: row.deletedAtMs,
  );
}

/// Strictly parses an OpenAPI `FoodItem` JSON object into a Drift [LocalFoodsCompanion].
/// Throws [ApiFailure(code: 'INVALID_RESPONSE')] on missing required fields or invalid types.
LocalFoodsCompanion foodCompanionFromApiJson(
  Map<String, Object?> json, {
  required int fallbackNowMs,
  bool forcePublicOwner = false,
}) {
  final id = requireJsonString(json['id'], 'id');
  final name = requireJsonString(json['name'], 'name');
  final ownerUserId =
      forcePublicOwner ? null : optionalJsonString(json['owner_user_id'], 'owner_user_id');
  final brand = optionalJsonString(json['brand'], 'brand');
  final barcode = optionalJsonString(json['barcode'], 'barcode');
  final sourceRaw = optionalJsonString(json['source'], 'source') ?? 'system';
  final baseAmountG = optionalJsonDouble(json['base_amount_g'], 'base_amount_g') ?? 100.0;
  final defaultServingG =
      optionalJsonDouble(json['default_serving_g'], 'default_serving_g') ??
          baseAmountG;
  final servingLabelRaw =
      optionalJsonString(json['serving_label'], 'serving_label') ?? 'g';
  final kcal = requireJsonDouble(json['kcal'], 'kcal');
  final proteinG = requireJsonDouble(json['protein_g'], 'protein_g');
  final carbsG = requireJsonDouble(json['carbs_g'], 'carbs_g');
  final fatsG = requireJsonDouble(json['fats_g'], 'fats_g');

  final microRaw = json['micronutrients'];
  Map<String, Object?>? microMap;
  if (microRaw != null) {
    if (microRaw is! Map<String, Object?>) {
      throw const ApiFailure(
        code: 'INVALID_RESPONSE',
        message: 'Malformed micronutrients object in food payload.',
      );
    }
    microMap = microRaw;
  }

  final version = optionalJsonInt(json['version'], 'version') ?? 1;
  final createdAtMs =
      optionalJsonInt(json['created_at_ms'], 'created_at_ms') ?? fallbackNowMs;
  final updatedAtMs =
      optionalJsonInt(json['updated_at_ms'], 'updated_at_ms') ?? createdAtMs;
  final deletedAtMs = optionalJsonInt(json['deleted_at_ms'], 'deleted_at_ms');

  return LocalFoodsCompanion(
    id: Value<String>(id),
    ownerUserId: Value<String?>(ownerUserId),
    name: Value<String>(name),
    brand: Value<String?>(brand),
    barcode: Value<String?>(barcode),
    source: Value<String>(FoodSource.fromWire(sourceRaw).wireValue),
    baseAmountG: Value<double>(baseAmountG > 0 ? baseAmountG : 100.0),
    defaultServingG:
        Value<double>(defaultServingG > 0 ? defaultServingG : 100.0),
    servingLabel: Value<String>(ServingLabel.fromWire(servingLabelRaw).wireValue),
    kcal: Value<double>(kcal),
    proteinG: Value<double>(proteinG),
    carbsG: Value<double>(carbsG),
    fatsG: Value<double>(fatsG),
    sugarsG: Value<double?>(
      optionalJsonDouble(microMap?['sugars_g'], 'micronutrients.sugars_g'),
    ),
    fiberG: Value<double?>(
      optionalJsonDouble(microMap?['fiber_g'], 'micronutrients.fiber_g'),
    ),
    saturatedFatG: Value<double?>(
      optionalJsonDouble(
        microMap?['saturated_fat_g'],
        'micronutrients.saturated_fat_g',
      ),
    ),
    monounsaturatedFatG: Value<double?>(
      optionalJsonDouble(
        microMap?['monounsaturated_fat_g'],
        'micronutrients.monounsaturated_fat_g',
      ),
    ),
    polyunsaturatedFatG: Value<double?>(
      optionalJsonDouble(
        microMap?['polyunsaturated_fat_g'],
        'micronutrients.polyunsaturated_fat_g',
      ),
    ),
    transFatG: Value<double?>(
      optionalJsonDouble(
        microMap?['trans_fat_g'],
        'micronutrients.trans_fat_g',
      ),
    ),
    saltG: Value<double?>(
      optionalJsonDouble(microMap?['salt_g'], 'micronutrients.salt_g'),
    ),
    sodiumMg: Value<double?>(
      optionalJsonDouble(microMap?['sodium_mg'], 'micronutrients.sodium_mg'),
    ),
    cholesterolMg: Value<double?>(
      optionalJsonDouble(
        microMap?['cholesterol_mg'],
        'micronutrients.cholesterol_mg',
      ),
    ),
    version: Value<int>(version),
    createdAtMs: Value<int>(createdAtMs),
    updatedAtMs: Value<int>(updatedAtMs),
    deletedAtMs: Value<int?>(deletedAtMs),
  );
}

String requireJsonString(Object? raw, String field) {
  if (raw is String && raw.isNotEmpty) {
    return raw;
  }
  throw ApiFailure(
    code: 'INVALID_RESPONSE',
    message: 'Malformed $field in food payload.',
  );
}

String? optionalJsonString(Object? raw, String field) {
  if (raw == null) {
    return null;
  }
  if (raw is String) {
    return raw;
  }
  throw ApiFailure(
    code: 'INVALID_RESPONSE',
    message: 'Malformed string field $field in food payload.',
  );
}

double requireJsonDouble(Object? raw, String field) {
  if (raw is num) {
    final v = raw.toDouble();
    if (!v.isNaN && !v.isInfinite) {
      return v;
    }
  }
  throw ApiFailure(
    code: 'INVALID_RESPONSE',
    message: 'Malformed numeric field $field in food payload.',
  );
}

double? optionalJsonDouble(Object? raw, String field) {
  if (raw == null) {
    return null;
  }
  if (raw is num) {
    final v = raw.toDouble();
    if (!v.isNaN && !v.isInfinite) {
      return v;
    }
  }
  throw ApiFailure(
    code: 'INVALID_RESPONSE',
    message: 'Malformed numeric field $field in food payload.',
  );
}

int? optionalJsonInt(Object? raw, String field) {
  if (raw == null) {
    return null;
  }
  if (raw is int) {
    return raw;
  }
  if (raw is num) {
    return raw.toInt();
  }
  throw ApiFailure(
    code: 'INVALID_RESPONSE',
    message: 'Malformed integer field $field in food payload.',
  );
}

double roundNutrition2(double v) => (v * 100.0).round() / 100.0;
double roundNutrition3(double v) => (v * 1000.0).round() / 1000.0;
