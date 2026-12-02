/// Result of resolving energy (`kcal`) from macros or an explicit manual override.
final class EnergyCalculationResult {
  const EnergyCalculationResult({
    required this.kcal,
    required this.autoKcal,
    required this.isManualOverride,
  });

  final double kcal;
  final double autoKcal;
  final bool isManualOverride;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is EnergyCalculationResult &&
            other.kcal == kcal &&
            other.autoKcal == autoKcal &&
            other.isManualOverride == isManualOverride;
  }

  @override
  int get hashCode => Object.hash(kcal, autoKcal, isManualOverride);
}

/// Pure Atwater energy calculator (`4*P + 4*C + 9*G`) with manual override support.
final class EnergyAutoCalculator {
  const EnergyAutoCalculator._();

  static const double kcalPerGramProtein = 4.0;
  static const double kcalPerGramCarbs = 4.0;
  static const double kcalPerGramFats = 9.0;

  /// Computes `4*P + 4*C + 9*G` rounded to 2 decimals, clamping invalid/negative inputs to `0`.
  static double calculateAutoKcal({
    required double proteinG,
    required double carbsG,
    required double fatsG,
  }) {
    final p = _sanitizeNonNegative(proteinG);
    final c = _sanitizeNonNegative(carbsG);
    final f = _sanitizeNonNegative(fatsG);
    return _round2(
      p * kcalPerGramProtein + c * kcalPerGramCarbs + f * kcalPerGramFats,
    );
  }

  /// Resolves energy using [manualKcalOverride] when finite, falling back to [calculateAutoKcal].
  static EnergyCalculationResult resolve({
    required double proteinG,
    required double carbsG,
    required double fatsG,
    double? manualKcalOverride,
  }) {
    final auto = calculateAutoKcal(
      proteinG: proteinG,
      carbsG: carbsG,
      fatsG: fatsG,
    );
    if (manualKcalOverride != null &&
        !manualKcalOverride.isNaN &&
        !manualKcalOverride.isInfinite) {
      final safeManual = _round2(_sanitizeNonNegative(manualKcalOverride));
      return EnergyCalculationResult(
        kcal: safeManual,
        autoKcal: auto,
        isManualOverride: true,
      );
    }
    return EnergyCalculationResult(
      kcal: auto,
      autoKcal: auto,
      isManualOverride: false,
    );
  }

  /// Returns `true` if [kcal] diverges from the macro formula beyond [tolerance].
  static bool hasManualDivergence({
    required double kcal,
    required double proteinG,
    required double carbsG,
    required double fatsG,
    double tolerance = 0.5,
  }) {
    final auto = calculateAutoKcal(
      proteinG: proteinG,
      carbsG: carbsG,
      fatsG: fatsG,
    );
    return (_sanitizeNonNegative(kcal) - auto).abs() > tolerance;
  }

  static double _sanitizeNonNegative(double v) {
    if (v.isNaN || v.isInfinite || v < 0) {
      return 0.0;
    }
    return v;
  }

  static double _round2(double v) => (v * 100.0).round() / 100.0;
}
