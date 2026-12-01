import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/errors/error_message.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/features/users/data/user_meal_slots_repository.dart';
import 'package:iron_mobile/features/users/data/user_profile_repository.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/unit_converter.dart';

enum ProfileEditKind {
  age,
  biologicalSex,
  height,
  mealSlotName,
}

/// Centered modal for editing a personal profile field (`age`, `sex`, `height`)
/// or renaming a daily meal slot.
class ProfileFieldModal extends ConsumerStatefulWidget {
  const ProfileFieldModal({
    required this.kind,
    required this.profile,
    required this.preferences,
    this.mealSlots = const <UserMealSlotEntity>[],
    this.mealSlotIndex,
    super.key,
  });

  final ProfileEditKind kind;
  final UserProfileEntity profile;
  final UserPreferencesEntity preferences;
  final List<UserMealSlotEntity> mealSlots;
  final int? mealSlotIndex;

  @override
  ConsumerState<ProfileFieldModal> createState() => _ProfileFieldModalState();
}

class _ProfileFieldModalState extends ConsumerState<ProfileFieldModal> {
  late final TextEditingController _primaryController;
  late final TextEditingController _secondaryController;
  late BiologicalSex _selectedSex;
  String? _errorText;
  bool _saving = false;

  bool get _isImperialHeight =>
      widget.preferences.heightUnit == HeightUnit.ftIn;

  @override
  void initState() {
    super.initState();
    _selectedSex = widget.profile.biologicalSex ?? BiologicalSex.male;
    var primaryInit = '';
    var secondaryInit = '';

    switch (widget.kind) {
      case ProfileEditKind.age:
        primaryInit = (widget.profile.ageYears ?? 28).toString();
      case ProfileEditKind.biologicalSex:
        primaryInit = _selectedSex.wireValue;
      case ProfileEditKind.height:
        final cm = widget.profile.heightCm ?? 172.0;
        if (_isImperialHeight) {
          final fi = UnitConverter.cmToFeetInches(cm);
          primaryInit = fi.feet.toString();
          secondaryInit = fi.inches.toString();
        } else {
          primaryInit = cm.round().toString();
        }
      case ProfileEditKind.mealSlotName:
        final idx = widget.mealSlotIndex ?? 0;
        if (idx >= 0 && idx < widget.mealSlots.length) {
          primaryInit = widget.mealSlots[idx].name;
        }
    }

    _primaryController = TextEditingController(text: primaryInit);
    _secondaryController = TextEditingController(text: secondaryInit);
  }

  @override
  void dispose() {
    _primaryController.dispose();
    _secondaryController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _errorText = null);

    try {
      setState(() => _saving = true);
      final profileRepo = ref.read(userProfileRepositoryProvider);
      switch (widget.kind) {
        case ProfileEditKind.age:
          final age = int.tryParse(_primaryController.text.trim());
          if (age == null || age < 13 || age > 120) {
            setState(() {
              _saving = false;
              _errorText = 'La edad debe estar entre 13 y 120 años.';
            });
            return;
          }
          final nowUtc = ref.read(ironClockProvider).nowUtc();
          final birthYear = nowUtc.year - age;
          final birthMonth = nowUtc.month.toString().padLeft(2, '0');
          final maxDay = DateTime.utc(birthYear, nowUtc.month + 1, 0).day;
          final safeDay =
              (nowUtc.day > maxDay ? maxDay : nowUtc.day).toString().padLeft(2, '0');
          final birthIso = '$birthYear-$birthMonth-$safeDay';
          await profileRepo.updateProfile(
            widget.profile.id,
            UpdateUserProfileInput(birthDateIso: birthIso),
          );
        case ProfileEditKind.biologicalSex:
          await profileRepo.updateProfile(
            widget.profile.id,
            UpdateUserProfileInput(biologicalSex: _selectedSex),
          );
        case ProfileEditKind.height:
          final double heightCm;
          if (_isImperialHeight) {
            final ft = int.tryParse(_primaryController.text.trim());
            final inc = int.tryParse(_secondaryController.text.trim());
            if (ft == null ||
                inc == null ||
                ft < 2 ||
                ft > 8 ||
                inc < 0 ||
                inc > 11) {
              setState(() {
                _saving = false;
                _errorText = 'Introduce pies (2..8) y pulgadas (0..11).';
              });
              return;
            }
            heightCm = UnitConverter.feetInchesToCm(feet: ft, inches: inc);
            if (heightCm < 80 || heightCm > 260) {
              setState(() {
                _saving = false;
                _errorText =
                    'La altura equivale a fuera del rango permitido (80–260 cm).';
              });
              return;
            }
          } else {
            final cm = double.tryParse(
              _primaryController.text.trim().replaceAll(',', '.'),
            );
            if (cm == null || cm < 80 || cm > 260) {
              setState(() {
                _saving = false;
                _errorText = 'La altura debe estar entre 80 y 260 cm.';
              });
              return;
            }
            heightCm = cm;
          }
          await profileRepo.updateProfile(
            widget.profile.id,
            UpdateUserProfileInput(heightCm: heightCm),
          );
        case ProfileEditKind.mealSlotName:
          final name = _primaryController.text.trim();
          if (name.isEmpty || name.length > 40) {
            setState(() {
              _saving = false;
              _errorText = 'El nombre debe tener entre 1 y 40 caracteres.';
            });
            return;
          }
          final targetIdx = widget.mealSlotIndex ?? 0;
          final drafts = List<MealSlotDraft>.generate(
            widget.mealSlots.length,
            (int i) => MealSlotDraft(
              id: widget.mealSlots[i].id,
              slotIndex: i,
              name: i == targetIdx ? name : widget.mealSlots[i].name,
            ),
          );
          await ref
              .read(userMealSlotsRepositoryProvider)
              .replaceMealSlots(widget.profile.id, drafts);
      }

      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
      showIronToast(context, 'Dato actualizado');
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
    final title = switch (widget.kind) {
      ProfileEditKind.age => 'Editar edad',
      ProfileEditKind.biologicalSex => 'Editar sexo biológico',
      ProfileEditKind.height => 'Editar altura',
      ProfileEditKind.mealSlotName => 'Nombre de comida',
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        IronSheetHeader(
          title: title,
          subtitle: 'Se guardará automáticamente en local y sincronización',
        ),
        if (widget.kind == ProfileEditKind.age)
          IronTextField(
            label: 'Edad (años)',
            controller: _primaryController,
            tabular: true,
            keyboardType: TextInputType.number,
          )
        else if (widget.kind == ProfileEditKind.biologicalSex)
          IronSegmentedControl<BiologicalSex>(
            isFullWidth: true,
            selected: _selectedSex,
            options: const <IronSegmentOption<BiologicalSex>>[
              IronSegmentOption<BiologicalSex>(
                value: BiologicalSex.male,
                label: 'Hombre',
              ),
              IronSegmentOption<BiologicalSex>(
                value: BiologicalSex.female,
                label: 'Mujer',
              ),
            ],
            onChanged: (BiologicalSex next) =>
                setState(() => _selectedSex = next),
          )
        else if (widget.kind == ProfileEditKind.height)
          _isImperialHeight
              ? Row(
                  children: <Widget>[
                    Expanded(
                      child: IronTextField(
                        label: 'Pies (ft)',
                        controller: _primaryController,
                        tabular: true,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: IronTextField(
                        label: 'Pulgadas (in)',
                        controller: _secondaryController,
                        tabular: true,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                )
              : IronTextField(
                  label: 'Altura (cm)',
                  controller: _primaryController,
                  tabular: true,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                )
        else
          IronTextField(
            label: 'Nombre de la comida',
            controller: _primaryController,
            placeholder: 'Ej. Pre-entreno',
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
          label: 'Guardar',
          isLoading: _saving,
          onPressed: _save,
        ),
      ],
    );
  }
}
