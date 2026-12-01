import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';

/// Imperial feet + inches value object derived from SI `cm`.
final class FeetInches {
  const FeetInches({
    required this.feet,
    required this.inches,
  });

  final int feet;
  final int inches;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is FeetInches && other.feet == feet && other.inches == inches;
  }

  @override
  int get hashCode => Object.hash(feet, inches);
}

/// Pure SI <-> Imperial presentation conversion and formatting utilities.
/// Database persistence and API transport always remain 100% SI (`kg`, `cm`, `g`, `kcal`, `ml`).
abstract final class UnitConverter {
  static const double kgPerLb = 0.45359237;
  static const double lbPerKg = 1.0 / kgPerLb;
  static const double cmPerInch = 2.54;
  static const double gramsPerOz = 28.349523125;
  static const double kjPerKcal = 4.184;
  static const double mlPerFlOz = 29.5735295625;

  static double kgToLb(double kg) => kg * lbPerKg;

  static double lbToKg(double lb) => lb * kgPerLb;

  static FeetInches cmToFeetInches(double cm) {
    final totalInches = (cm / cmPerInch).round();
    final safeTotal = totalInches < 0 ? 0 : totalInches;
    return FeetInches(feet: safeTotal ~/ 12, inches: safeTotal % 12);
  }

  static double feetInchesToCm({required int feet, required int inches}) {
    final totalInches = (feet * 12) + inches;
    return totalInches * cmPerInch;
  }

  static double gramsToOz(double grams) => grams / gramsPerOz;

  static double ozToGrams(double oz) => oz * gramsPerOz;

  static double kcalToKj(double kcal) => kcal * kjPerKcal;

  static double kjToKcal(double kj) => kj / kjPerKcal;

  static double mlToFlOz(double ml) => ml / mlPerFlOz;

  static double flOzToMl(double flOz) => flOz * mlPerFlOz;

  /// Rounds a numeric value to [decimals] places without floating drift accumulation.
  static double roundTo(double value, int decimals) {
    var factor = 1.0;
    for (var i = 0; i < decimals; i++) {
      factor *= 10.0;
    }
    return (value * factor).roundToDouble() / factor;
  }

  /// Formats [value] using the user's [DecimalSeparator] preference (`comma` or `dot`).
  static String formatNumber(
    double value, {
    int decimals = 0,
    DecimalSeparator separator = DecimalSeparator.comma,
  }) {
    final decChar = separator == DecimalSeparator.comma ? ',' : '.';
    final thouChar = separator == DecimalSeparator.comma ? '.' : ',';
    final fixed = value.toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final isNeg = intPart.startsWith('-');
    final digits = isNeg ? intPart.substring(1) : intPart;

    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final revIdx = digits.length - i;
      if (i > 0 && revIdx % 3 == 0) {
        buf.write(thouChar);
      }
      buf.write(digits[i]);
    }
    final formattedInt = isNeg ? '-${buf.toString()}' : buf.toString();
    if (decimals <= 0 || parts.length < 2) {
      return formattedInt;
    }
    return '$formattedInt$decChar${parts[1]}';
  }

  static String formatWeight(double kg, UserPreferencesEntity prefs) {
    final sep = prefs.decimalSeparator;
    if (prefs.weightUnit == WeightUnit.lb) {
      return '${formatNumber(kgToLb(kg), decimals: 1, separator: sep)} lb';
    }
    return '${formatNumber(kg, decimals: 1, separator: sep)} kg';
  }

  static String formatHeight(double cm, UserPreferencesEntity prefs) {
    if (prefs.heightUnit == HeightUnit.ftIn) {
      final fi = cmToFeetInches(cm);
      return "${fi.feet}' ${fi.inches}\"";
    }
    return '${formatNumber(cm, decimals: 0, separator: prefs.decimalSeparator)} cm';
  }

  static String formatEnergy(double kcal, UserPreferencesEntity prefs) {
    final sep = prefs.decimalSeparator;
    if (prefs.energyUnit == EnergyUnit.kj) {
      return '${formatNumber(kcalToKj(kcal).roundToDouble(), decimals: 0, separator: sep)} kJ';
    }
    return '${formatNumber(kcal.roundToDouble(), decimals: 0, separator: sep)} kcal';
  }

  static String formatFoodGrams(double grams, UserPreferencesEntity prefs) {
    final sep = prefs.decimalSeparator;
    if (prefs.foodUnit == FoodUnit.oz) {
      return '${formatNumber(gramsToOz(grams), decimals: 1, separator: sep)} oz';
    }
    final decimals = grams % 1 == 0 ? 0 : 1;
    return '${formatNumber(grams, decimals: decimals, separator: sep)} g';
  }

  static String formatWaterMl(int ml, UserPreferencesEntity prefs) {
    final sep = prefs.decimalSeparator;
    if (prefs.waterUnit == WaterUnit.flOz) {
      return '${formatNumber(mlToFlOz(ml.toDouble()), decimals: 1, separator: sep)} fl oz';
    }
    return '${formatNumber(ml.toDouble(), decimals: 0, separator: sep)} ml';
  }
}
