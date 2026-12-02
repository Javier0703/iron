import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/errors/error_message.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/features/nutrition/data/foods_repository.dart';
import 'package:iron_mobile/features/nutrition/data/nutrition_providers.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/energy_auto_calculator.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_display_formatter.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/user_preferences_defaults.dart';

/// Result returned by [QuickCreateFoodSheet]: either a newly saved [Food]
/// or a request to open the full `CreateEditFoodScreen`.
final class QuickCreateFoodResult {
  const QuickCreateFoodResult.created(this.food) : openFullForm = false;
  const QuickCreateFoodResult.openFullForm()
      : food = null,
        openFullForm = true;

  final Food? food;
  final bool openFullForm;
}

/// Bottom sheet matching `#sheet-add-food` in `configuracion.html` for rapid
/// custom food creation with live `4P + 4C + 9G` calorie preview.
class QuickCreateFoodSheet extends ConsumerStatefulWidget {
  const QuickCreateFoodSheet({super.key});

  @override
  ConsumerState<QuickCreateFoodSheet> createState() =>
      _QuickCreateFoodSheetState();
}

class _QuickCreateFoodSheetState extends ConsumerState<QuickCreateFoodSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _proteinController = TextEditingController();
  final TextEditingController _carbsController = TextEditingController();
  final TextEditingController _fatsController = TextEditingController();

  ServingLabel _servingLabel = ServingLabel.g;
  bool _hydrated = false;
  bool _submitting = false;
  String? _errorText;

  void _hydrateOnce(UserPreferencesEntity prefs) {
    if (_hydrated) {
      return;
    }
    _hydrated = true;
    final displayDefault = NutritionDisplayFormatter.toDisplayQuantity(
      100,
      _servingLabel,
      prefs,
    );
    _amountController.text = NutritionDisplayFormatter.formatDecimalCompact(
      displayDefault,
      prefs,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _amountController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatsController.dispose();
    super.dispose();
  }

  double _previewKcal() {
    final p =
        NutritionDisplayFormatter.parseFlexibleDouble(_proteinController.text) ??
        0;
    final c =
        NutritionDisplayFormatter.parseFlexibleDouble(_carbsController.text) ??
        0;
    final f =
        NutritionDisplayFormatter.parseFlexibleDouble(_fatsController.text) ??
        0;
    return EnergyAutoCalculator.calculateAutoKcal(
      proteinG: p,
      carbsG: c,
      fatsG: f,
    );
  }

  Future<void> _submit(String userId, UserPreferencesEntity prefs) async {
    final name = _nameController.text.trim();
    final pRaw = _proteinController.text.trim();
    final cRaw = _carbsController.text.trim();
    final fRaw = _fatsController.text.trim();

    if (name.isEmpty || pRaw.isEmpty || cRaw.isEmpty || fRaw.isEmpty) {
      setState(() {
        _errorText = 'Completa el nombre y los tres macros obligatorios.';
      });
      return;
    }

    final prote = NutritionDisplayFormatter.parseFlexibleDouble(pRaw);
    final carbs = NutritionDisplayFormatter.parseFlexibleDouble(cRaw);
    final fats = NutritionDisplayFormatter.parseFlexibleDouble(fRaw);
    final amountDisplay = NutritionDisplayFormatter.parseFlexibleDouble(
      _amountController.text,
    );

    if (prote == null ||
        carbs == null ||
        fats == null ||
        prote < 0 ||
        carbs < 0 ||
        fats < 0 ||
        amountDisplay == null ||
        amountDisplay <= 0) {
      setState(() {
        _errorText = 'Revisa que la cantidad (> 0) y los macros (>= 0) sean válidos.';
      });
      return;
    }

    final siAmount = NutritionDisplayFormatter.fromDisplayQuantity(
      amountDisplay,
      _servingLabel,
      prefs,
    );
    final brand = _brandController.text.trim();

    setState(() {
      _errorText = null;
      _submitting = true;
    });

    try {
      final created = await ref.read(foodsRepositoryProvider).createFood(
            userId,
            UpsertFoodInput(
              name: name,
              brand: brand.isEmpty ? null : brand,
              baseAmountG: siAmount,
              defaultServingG: siAmount,
              servingLabel: _servingLabel,
              proteinG: prote,
              carbsG: carbs,
              fatsG: fats,
            ),
          );
      if (mounted) {
        Navigator.of(context).pop(QuickCreateFoodResult.created(created));
      }
    } catch (err) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _errorText = describeUiError(err);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(primaryUserStreamProvider).valueOrNull;
    if (user == null) {
      return const SizedBox.shrink();
    }
    final prefs =
        ref.watch(userPreferencesStreamProvider(user.id)).valueOrNull ??
            defaultUserPreferences(user.id);
    _hydrateOnce(prefs);

    final previewKcal = _previewKcal();
    final previewEnergy = NutritionDisplayFormatter.formatEnergy(
      previewKcal,
      prefs,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const IronSheetHeader(
          title: 'Nuevo alimento',
          subtitle: 'Se guardará en Mis alimentos',
        ),
        IronTextField(
          key: const Key('nf_name_input'),
          label: 'Nombre *',
          controller: _nameController,
          placeholder: 'Ej. Claras de huevo líquidas',
        ),
        const SizedBox(height: 12),
        IronTextField(
          key: const Key('nf_brand_input'),
          label: 'Marca (opcional)',
          controller: _brandController,
          placeholder: 'Ej. Pascual, Hacendado...',
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: IronTextField(
                key: const Key('nf_amount_input'),
                label: 'Cantidad base *',
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                tabular: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Unidad',
                    style: IronTypography.labelCompact.copyWith(
                      color: IronColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<ServingLabel>(
                    key: const Key('nf_unit_dropdown'),
                    initialValue: _servingLabel,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: IronColors.card,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    items: const <ServingLabel>[
                      ServingLabel.g,
                      ServingLabel.ml,
                      ServingLabel.unit,
                    ].map((ServingLabel label) {
                      final unitShort =
                          NutritionDisplayFormatter.displayUnitForServing(
                        label,
                        prefs,
                      );
                      final desc = switch (label) {
                        ServingLabel.g => '$unitShort (masa)',
                        ServingLabel.ml => '$unitShort (líquidos)',
                        ServingLabel.unit => 'ud (unidad)',
                        _ => unitShort,
                      };
                      return DropdownMenuItem<ServingLabel>(
                        value: label,
                        child: Text(
                          desc,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IronTypography.bodyInput,
                        ),
                      );
                    }).toList(growable: false),
                    onChanged: (ServingLabel? next) {
                      if (next == null) {
                        return;
                      }
                      setState(() {
                        _servingLabel = next;
                        _amountController.text = next == ServingLabel.unit
                            ? '1'
                            : NutritionDisplayFormatter.formatDecimalCompact(
                                NutritionDisplayFormatter.toDisplayQuantity(
                                  100,
                                  next,
                                  prefs,
                                ),
                                prefs,
                              );
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: _SheetMacroField(
                key: const Key('nf_protein_input'),
                dotColor: IronColors.macroProteinDot,
                label: 'Proteínas (g) *',
                controller: _proteinController,
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SheetMacroField(
                key: const Key('nf_carbs_input'),
                dotColor: IronColors.macroCarbs,
                label: 'Carbos (g) *',
                controller: _carbsController,
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SheetMacroField(
                key: const Key('nf_fats_input'),
                dotColor: IronColors.macroFats,
                label: 'Grasas (g) *',
                controller: _fatsController,
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: const BoxDecoration(
            color: IronColors.hero,
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Energía calculada',
                      style: IronTypography.labelCompact.copyWith(
                        color: IronColors.textDarkMuted,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '4 kcal/g P y C · 9 kcal/g G',
                      style: IronTypography.tabBarLabel.copyWith(
                        color: IronColors.darkSubtleText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                previewEnergy,
                style: IronTypography.heroCardTitle.tabular.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: IronColors.accentLime,
                ),
              ),
            ],
          ),
        ),
        if (_errorText != null) ...<Widget>[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: const BoxDecoration(
              color: IronColors.dangerBg,
              borderRadius: BorderRadius.all(Radius.circular(11)),
            ),
            child: Text(
              _errorText!,
              style: IronTypography.labelCompact.copyWith(
                color: IronColors.danger,
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        IronPrimaryCtaButton(
          key: const Key('nf_save_btn'),
          label: 'Guardar alimento',
          isLoading: _submitting,
          onPressed:
              _submitting ? null : () => unawaited(_submit(user.id, prefs)),
        ),
        const SizedBox(height: 6),
        TextButton.icon(
          key: const Key('nf_open_full_form_btn'),
          onPressed: () => Navigator.of(context)
              .pop(const QuickCreateFoodResult.openFullForm()),
          icon: const Icon(
            Icons.qr_code_scanner_rounded,
            size: 16,
            color: IronColors.accentOlive,
          ),
          label: Text(
            'Formulario completo (código y micronutrientes)',
            style: IronTypography.labelCompact.copyWith(
              color: IronColors.accentOlive,
            ),
          ),
        ),
      ],
    );
  }
}

class _SheetMacroField extends StatelessWidget {
  const _SheetMacroField({
    required this.dotColor,
    required this.label,
    required this.controller,
    required this.onChanged,
    super.key,
  });

  final Color dotColor;
  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: IronTypography.labelCompact.copyWith(
                  fontSize: 11.5,
                  color: IronColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: onChanged,
          style: IronTypography.bodyInput.tabular,
          decoration: const InputDecoration(
            hintText: '0',
            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          ),
        ),
      ],
    );
  }
}
