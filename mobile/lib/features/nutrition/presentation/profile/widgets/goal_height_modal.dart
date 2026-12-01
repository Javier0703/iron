import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/errors/error_message.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/features/users/data/user_profile_repository.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/unit_converter.dart';

/// Centered modal for editing goal weight, start weight, and height in user's preferred units,
/// persisting strictly SI (`kg`, `cm`) into Drift via [UserProfileRepository].
class GoalHeightModal extends ConsumerStatefulWidget {
  const GoalHeightModal({
    required this.profile,
    required this.preferences,
    super.key,
  });

  final UserProfileEntity profile;
  final UserPreferencesEntity preferences;

  @override
  ConsumerState<GoalHeightModal> createState() => _GoalHeightModalState();
}

class _GoalHeightModalState extends ConsumerState<GoalHeightModal> {
  late final TextEditingController _goalController;
  late final TextEditingController _startController;
  late final TextEditingController _cmController;
  late final TextEditingController _feetController;
  late final TextEditingController _inchesController;

  String? _errorText;
  bool _saving = false;

  bool get _isImperialWeight => widget.preferences.weightUnit == WeightUnit.lb;
  bool get _isImperialHeight =>
      widget.preferences.heightUnit == HeightUnit.ftIn;

  @override
  void initState() {
    super.initState();
    final goalKg = widget.profile.goalWeightKg ??
        widget.profile.currentWeightKg ??
        70.0;
    final startKg = widget.profile.startWeightKg ??
        widget.profile.currentWeightKg ??
        goalKg;
    final heightCm = widget.profile.heightCm ?? 172.0;

    _goalController = TextEditingController(
      text: (_isImperialWeight ? UnitConverter.kgToLb(goalKg) : goalKg)
          .toStringAsFixed(1),
    );
    _startController = TextEditingController(
      text: (_isImperialWeight ? UnitConverter.kgToLb(startKg) : startKg)
          .toStringAsFixed(1),
    );
    _cmController = TextEditingController(text: heightCm.round().toString());
    final fi = UnitConverter.cmToFeetInches(heightCm);
    _feetController = TextEditingController(text: fi.feet.toString());
    _inchesController = TextEditingController(text: fi.inches.toString());
  }

  @override
  void dispose() {
    _goalController.dispose();
    _startController.dispose();
    _cmController.dispose();
    _feetController.dispose();
    _inchesController.dispose();
    super.dispose();
  }

  double? _parseNumber(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    return double.tryParse(normalized);
  }

  Future<void> _save() async {
    final rawGoal = _parseNumber(_goalController.text);
    final rawStart = _parseNumber(_startController.text);

    if (rawGoal == null || rawStart == null) {
      setState(() => _errorText = 'Introduce pesos numéricos válidos.');
      return;
    }

    final goalKg = _isImperialWeight ? UnitConverter.lbToKg(rawGoal) : rawGoal;
    final startKg =
        _isImperialWeight ? UnitConverter.lbToKg(rawStart) : rawStart;

    if (goalKg < 20 || goalKg > 400 || startKg < 20 || startKg > 400) {
      setState(
        () => _errorText = 'El peso debe estar entre 20 y 400 kg equivalentes.',
      );
      return;
    }

    final double heightCm;
    if (_isImperialHeight) {
      final ft = int.tryParse(_feetController.text.trim());
      final inc = int.tryParse(_inchesController.text.trim());
      if (ft == null || inc == null || ft < 2 || ft > 8 || inc < 0 || inc > 11) {
        setState(
          () => _errorText = 'Introduce una altura válida en pies y pulgadas.',
        );
        return;
      }
      heightCm = UnitConverter.feetInchesToCm(feet: ft, inches: inc);
      if (heightCm < 80 || heightCm > 260) {
        setState(
          () => _errorText =
              'La altura equivale a fuera del rango permitido (80–260 cm).',
        );
        return;
      }
    } else {
      final parsedCm = _parseNumber(_cmController.text);
      if (parsedCm == null || parsedCm < 80 || parsedCm > 260) {
        setState(() => _errorText = 'La altura debe estar entre 80 y 260 cm.');
        return;
      }
      heightCm = parsedCm;
    }

    setState(() {
      _saving = true;
      _errorText = null;
    });

    try {
      await ref.read(userProfileRepositoryProvider).updateProfile(
            widget.profile.id,
            UpdateUserProfileInput(
              goalWeightKg: goalKg,
              startWeightKg: startKg,
              heightCm: heightCm,
            ),
          );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
      showIronToast(context, 'Objetivo y altura actualizados');
    } on Object catch (err) {
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
        _errorText = describeUiError(err);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final weightUnit = _isImperialWeight ? 'lb' : 'kg';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        IronSheetHeader(
          title: 'Objetivo y altura',
          subtitle: 'Referencia para tu evolución e IMC',
          onClose: () => Navigator.of(context).pop(false),
        ),
        IronTextField(
          label: 'Peso objetivo ($weightUnit)',
          controller: _goalController,
          tabular: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 12),
        IronTextField(
          label: 'Peso inicial ($weightUnit)',
          controller: _startController,
          tabular: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 12),
        if (_isImperialHeight)
          Row(
            children: <Widget>[
              Expanded(
                child: IronTextField(
                  label: 'Altura (ft)',
                  controller: _feetController,
                  tabular: true,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: IronTextField(
                  label: 'Pulgadas (in)',
                  controller: _inchesController,
                  tabular: true,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          )
        else
          IronTextField(
            label: 'Altura (cm)',
            controller: _cmController,
            tabular: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        if (_errorText != null) ...<Widget>[
          const SizedBox(height: 10),
          Text(
            _errorText!,
            style: IronTypography.labelCompact.copyWith(
              color: IronColors.formError,
            ),
          ),
        ],
        const SizedBox(height: 16),
        IronPrimaryCtaButton(
          label: 'Guardar cambios',
          isLoading: _saving,
          onPressed: _save,
        ),
      ],
    );
  }
}
