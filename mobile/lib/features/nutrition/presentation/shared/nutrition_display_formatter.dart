import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/unit_converter.dart';

/// Stateless formatting & SI <-> display unit conversion helpers for Nutrition UI.
/// Persistence and domain calculations remain strictly SI (`g`, `mg`, `ml`, `kcal`).
abstract final class NutritionDisplayFormatter {
  static const List<String> _monthsShort = <String>[
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ];

  static const List<String> _weekdaysShort = <String>[
    'Lun',
    'Mar',
    'Mié',
    'Jue',
    'Vie',
    'Sáb',
    'Dom',
  ];

  static const List<String> _weekdaysUpper = <String>[
    'DEL LUNES',
    'DEL MARTES',
    'DEL MIÉRCOLES',
    'DEL JUEVES',
    'DEL VIERNES',
    'DEL SÁBADO',
    'DEL DOMINGO',
  ];

  static const List<String> _weekdaysLower = <String>[
    'del lunes',
    'del martes',
    'del miércoles',
    'del jueves',
    'del viernes',
    'del sábado',
    'del domingo',
  ];

  static String formatEnergy(double kcal, UserPreferencesEntity prefs) {
    return UnitConverter.formatEnergy(kcal, prefs);
  }

  static String formatEnergyNumber(double kcal, UserPreferencesEntity prefs) {
    final val = toDisplayEnergy(kcal, prefs).roundToDouble();
    return UnitConverter.formatNumber(
      val,
      decimals: 0,
      separator: prefs.decimalSeparator,
    );
  }

  static String energyUnitLabel(UserPreferencesEntity prefs) {
    return prefs.energyUnit == EnergyUnit.kj ? 'kJ' : 'kcal';
  }

  static double toDisplayEnergy(double kcal, UserPreferencesEntity prefs) {
    return prefs.energyUnit == EnergyUnit.kj
        ? UnitConverter.kcalToKj(kcal)
        : kcal;
  }

  static double fromDisplayEnergy(
    double displayVal,
    UserPreferencesEntity prefs,
  ) {
    return prefs.energyUnit == EnergyUnit.kj
        ? UnitConverter.kjToKcal(displayVal)
        : displayVal;
  }

  static String servingLabelShort(ServingLabel label) {
    return switch (label) {
      ServingLabel.g => 'g',
      ServingLabel.ml => 'ml',
      ServingLabel.unit => 'ud',
      ServingLabel.serving => 'ración',
      ServingLabel.tbsp => 'cda',
      ServingLabel.tsp => 'cdta',
    };
  }

  static String displayUnitForServing(
    ServingLabel label,
    UserPreferencesEntity prefs,
  ) {
    if (label == ServingLabel.g && prefs.foodUnit == FoodUnit.oz) {
      return 'oz';
    }
    if (label == ServingLabel.ml && prefs.waterUnit == WaterUnit.flOz) {
      return 'fl oz';
    }
    return servingLabelShort(label);
  }

  static double toDisplayQuantity(
    double siAmount,
    ServingLabel label,
    UserPreferencesEntity prefs,
  ) {
    if (label == ServingLabel.g && prefs.foodUnit == FoodUnit.oz) {
      return UnitConverter.gramsToOz(siAmount);
    }
    if (label == ServingLabel.ml && prefs.waterUnit == WaterUnit.flOz) {
      return UnitConverter.mlToFlOz(siAmount);
    }
    return siAmount;
  }

  static double fromDisplayQuantity(
    double displayAmount,
    ServingLabel label,
    UserPreferencesEntity prefs,
  ) {
    if (label == ServingLabel.g && prefs.foodUnit == FoodUnit.oz) {
      return UnitConverter.ozToGrams(displayAmount);
    }
    if (label == ServingLabel.ml && prefs.waterUnit == WaterUnit.flOz) {
      return UnitConverter.flOzToMl(displayAmount);
    }
    return displayAmount;
  }

  static String formatDecimalCompact(
    double value,
    UserPreferencesEntity prefs, {
    int maxDecimals = 1,
  }) {
    final rounded = UnitConverter.roundTo(value, maxDecimals);
    final isWhole = (rounded - rounded.roundToDouble()).abs() < 0.001;
    var decimals = isWhole ? 0 : maxDecimals;
    if (decimals == 2) {
      final oneDec = UnitConverter.roundTo(value, 1);
      if ((rounded - oneDec).abs() < 0.001) {
        decimals = 1;
      }
    }
    return UnitConverter.formatNumber(
      rounded,
      decimals: decimals,
      separator: prefs.decimalSeparator,
    );
  }

  static String formatFoodQuantity(
    double siAmount,
    ServingLabel label,
    UserPreferencesEntity prefs,
  ) {
    if (label == ServingLabel.g) {
      return UnitConverter.formatFoodGrams(siAmount, prefs);
    }
    if (label == ServingLabel.ml && prefs.waterUnit == WaterUnit.flOz) {
      final flOz = UnitConverter.mlToFlOz(siAmount);
      return '${formatDecimalCompact(flOz, prefs)} fl oz';
    }
    final shortUnit = servingLabelShort(label);
    return '${formatDecimalCompact(siAmount, prefs)} $shortUnit';
  }

  static String formatDiaryEntryQuantity(
    DiaryEntry entry,
    ServingLabel? foodLabel,
    UserPreferencesEntity prefs,
  ) {
    if (entry.isRecipeEntry && entry.servingsCount != null) {
      final count = entry.servingsCount!;
      final formatted = formatDecimalCompact(count, prefs);
      final noun = (count - 1.0).abs() < 0.001 ? 'ración' : 'raciones';
      return '$formatted $noun';
    }
    return formatFoodQuantity(
      entry.quantityG,
      foodLabel ?? ServingLabel.g,
      prefs,
    );
  }

  static String formatMacroGrams(
    double grams,
    UserPreferencesEntity prefs, {
    int maxDecimals = 0,
  }) {
    if (maxDecimals <= 0) {
      return '${UnitConverter.formatNumber(grams.roundToDouble(), decimals: 0, separator: prefs.decimalSeparator)} g';
    }
    return '${formatDecimalCompact(grams, prefs, maxDecimals: maxDecimals)} g';
  }

  static String formatWaterMl(int ml, UserPreferencesEntity prefs) {
    return UnitConverter.formatWaterMl(ml, prefs);
  }

  static String formatWaterNumber(int ml, UserPreferencesEntity prefs) {
    if (prefs.waterUnit == WaterUnit.flOz) {
      return UnitConverter.formatNumber(
        UnitConverter.mlToFlOz(ml.toDouble()),
        decimals: 1,
        separator: prefs.decimalSeparator,
      );
    }
    return UnitConverter.formatNumber(
      ml.toDouble(),
      decimals: 0,
      separator: prefs.decimalSeparator,
    );
  }

  static String waterUnitLabel(UserPreferencesEntity prefs) {
    return prefs.waterUnit == WaterUnit.flOz ? 'fl oz' : 'ml';
  }

  static double toDisplayWater(int ml, UserPreferencesEntity prefs) {
    return prefs.waterUnit == WaterUnit.flOz
        ? UnitConverter.mlToFlOz(ml.toDouble())
        : ml.toDouble();
  }

  static int fromDisplayWater(
    double displayVal,
    UserPreferencesEntity prefs,
  ) {
    final ml = prefs.waterUnit == WaterUnit.flOz
        ? UnitConverter.flOzToMl(displayVal)
        : displayVal;
    return ml.round();
  }

  static String toIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime dateOnlyUtc(DateTime date) {
    return DateTime.utc(date.year, date.month, date.day);
  }

  static DateTime? parseIsoDate(String iso) {
    final parts = iso.split('-');
    if (parts.length != 3) {
      return null;
    }
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) {
      return null;
    }
    return DateTime.utc(y, m, d);
  }

  static String formatDiaryDateLabel(DateTime selected, DateTime today) {
    final selDay = dateOnlyUtc(selected);
    final todayDay = dateOnlyUtc(today);
    final diff = selDay.difference(todayDay).inDays;
    final dayNum = selDay.day;
    final monthStr = _monthsShort[selDay.month - 1];

    if (diff == 0) {
      return 'Hoy, $dayNum $monthStr';
    }
    if (diff == -1) {
      return 'Ayer, $dayNum $monthStr';
    }
    if (diff == 1) {
      return 'Mañana, $dayNum $monthStr';
    }
    final weekday = _weekdaysShort[selDay.weekday - 1];
    return '$weekday, $dayNum $monthStr';
  }

  static String heroKickerForDate(DateTime selected, DateTime today) {
    final selDay = dateOnlyUtc(selected);
    final todayDay = dateOnlyUtc(today);
    final diff = selDay.difference(todayDay).inDays;

    if (diff == 0) {
      return 'CALORÍAS DE HOY';
    }
    if (diff == -1) {
      return 'CALORÍAS DE AYER';
    }
    if (diff == 1) {
      return 'CALORÍAS DE MAÑANA';
    }
    return 'CALORÍAS ${_weekdaysUpper[selDay.weekday - 1]}';
  }

  static String diarySubtitleForDate(DateTime selected, DateTime today) {
    final selDay = dateOnlyUtc(selected);
    final todayDay = dateOnlyUtc(today);
    final diff = selDay.difference(todayDay).inDays;

    if (diff == 0) {
      return 'Diario de hoy';
    }
    if (diff == -1) {
      return 'Diario de ayer';
    }
    if (diff == 1) {
      return 'Diario de mañana';
    }
    return 'Diario ${_weekdaysLower[selDay.weekday - 1]}';
  }

  static double? parseFlexibleDouble(String raw) {
    final cleaned = raw.trim().replaceAll(' ', '').replaceAll(',', '.');
    if (cleaned.isEmpty) {
      return null;
    }
    return double.tryParse(cleaned);
  }
}
