import 'dart:math' as math;

import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';

/// Immutable macro distribution state guaranteeing `proteinPct + carbsPct + fatsPct == 100`.
final class MacroSplit {
  const MacroSplit({
    required this.proteinPct,
    required this.carbsPct,
    required this.fatsPct,
    required this.dietType,
    this.lockedMacro,
  });

  final int proteinPct;
  final int carbsPct;
  final int fatsPct;
  final DietType dietType;
  final MacroType? lockedMacro;

  int valueOf(MacroType macro) {
    return switch (macro) {
      MacroType.protein => proteinPct,
      MacroType.carbs => carbsPct,
      MacroType.fats => fatsPct,
    };
  }

  void validate() {
    if (proteinPct < 0 ||
        proteinPct > 100 ||
        carbsPct < 0 ||
        carbsPct > 100 ||
        fatsPct < 0 ||
        fatsPct > 100) {
      throw const DomainValidationFailure(
        field: 'macros',
        message: 'Macro percentages must be between 0 and 100.',
      );
    }
    if (proteinPct + carbsPct + fatsPct != 100) {
      throw const DomainValidationFailure(
        field: 'macros',
        message: 'protein_pct + carbs_pct + fats_pct must equal 100.',
      );
    }
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is MacroSplit &&
            other.proteinPct == proteinPct &&
            other.carbsPct == carbsPct &&
            other.fatsPct == fatsPct &&
            other.dietType == dietType &&
            other.lockedMacro == lockedMacro;
  }

  @override
  int get hashCode =>
      Object.hash(proteinPct, carbsPct, fatsPct, dietType, lockedMacro);
}

/// Pure engine maintaining the invariant `proteinPct + carbsPct + fatsPct == 100`
/// across diet presets, macro sliders, and single-macro lock constraints.
abstract final class MacroDistributionEngine {
  static const Map<DietType, (int, int, int)> _presets =
      <DietType, (int, int, int)>{
    DietType.balanced: (30, 40, 30),
    DietType.highProtein: (35, 40, 25),
    DietType.lowCarb: (35, 20, 45),
    DietType.ketogenic: (25, 5, 70),
  };

  /// Returns the preset [MacroSplit] for [dietType] (defaults to balanced for `custom`).
  static MacroSplit presetFor(DietType dietType) {
    final tuple = _presets[dietType] ?? _presets[DietType.balanced]!;
    return MacroSplit(
      proteinPct: tuple.$1,
      carbsPct: tuple.$2,
      fatsPct: tuple.$3,
      dietType: dietType == DietType.custom ? DietType.balanced : dietType,
      lockedMacro: null,
    );
  }

  /// Detects which [DietType] matches the given percentages, or [DietType.custom].
  static DietType detectDietType({
    required int proteinPct,
    required int carbsPct,
    required int fatsPct,
  }) {
    for (final entry in _presets.entries) {
      final (p, c, f) = entry.value;
      if (p == proteinPct && c == carbsPct && f == fatsPct) {
        return entry.key;
      }
    }
    return DietType.custom;
  }

  /// Toggles lock on [macro]: locking an already-locked macro unlocks it;
  /// locking another macro transfers the single lock to [macro].
  static MacroSplit toggleLock({
    required MacroSplit current,
    required MacroType macro,
  }) {
    final nextLock = current.lockedMacro == macro ? null : macro;
    return MacroSplit(
      proteinPct: current.proteinPct,
      carbsPct: current.carbsPct,
      fatsPct: current.fatsPct,
      dietType: current.dietType,
      lockedMacro: nextLock,
    );
  }

  /// Adjusts [changed] to [desiredPct] while preserving `sum == 100` and
  /// respecting [current.lockedMacro].
  static MacroSplit adjustMacro({
    required MacroSplit current,
    required MacroType changed,
    required int desiredPct,
  }) {
    current.validate();

    if (current.lockedMacro == changed) {
      return current;
    }

    final others = MacroType.values
        .where((MacroType m) => m != changed)
        .toList(growable: false);
    final lockedOther = current.lockedMacro != null &&
            others.contains(current.lockedMacro)
        ? current.lockedMacro
        : null;

    final lockedVal = lockedOther != null ? current.valueOf(lockedOther) : 0;
    final maxAllowed = 100 - lockedVal;
    final clampedVal = math.max(0, math.min(maxAllowed, desiredPct));

    final updated = <MacroType, int>{
      MacroType.protein: current.proteinPct,
      MacroType.carbs: current.carbsPct,
      MacroType.fats: current.fatsPct,
    };

    if (lockedOther != null) {
      final freeOther = others.firstWhere((MacroType m) => m != lockedOther);
      updated[changed] = clampedVal;
      updated[freeOther] = 100 - lockedVal - clampedVal;
    } else {
      final k1 = others[0];
      final k2 = others[1];
      final remaining = 100 - clampedVal;
      final sumOthers = current.valueOf(k1) + current.valueOf(k2);

      final int v1;
      final int v2;
      if (sumOthers == 0) {
        v1 = remaining ~/ 2;
        v2 = remaining - v1;
      } else {
        final rawV1 = ((current.valueOf(k1) / sumOthers) * remaining).round();
        v1 = math.max(0, math.min(remaining, rawV1));
        v2 = remaining - v1;
      }
      updated[changed] = clampedVal;
      updated[k1] = v1;
      updated[k2] = v2;
    }

    final nextP = updated[MacroType.protein]!;
    final nextC = updated[MacroType.carbs]!;
    final nextF = updated[MacroType.fats]!;

    return MacroSplit(
      proteinPct: nextP,
      carbsPct: nextC,
      fatsPct: nextF,
      dietType: detectDietType(
        proteinPct: nextP,
        carbsPct: nextC,
        fatsPct: nextF,
      ),
      lockedMacro: current.lockedMacro,
    );
  }
}
