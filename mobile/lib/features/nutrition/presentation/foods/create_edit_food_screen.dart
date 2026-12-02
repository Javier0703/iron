import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/errors/error_message.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/core/router/iron_routes.dart';
import 'package:iron_mobile/features/nutrition/data/diary_repository.dart';
import 'package:iron_mobile/features/nutrition/data/food_json_mapper.dart';
import 'package:iron_mobile/features/nutrition/data/foods_repository.dart';
import 'package:iron_mobile/features/nutrition/data/nutrition_providers.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/energy_auto_calculator.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_display_formatter.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_route_args.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_subview_topbar.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/user_preferences_defaults.dart';

/// Full-screen Create / Edit Food view matching Vista 4 of `nutricion.html`:
/// base serving/units, barcode pre-fill, editable `4P + 4C + 9G` auto-calculator,
/// collapsible 9 micronutrients, and optional community catalog sharing.
class CreateEditFoodScreen extends ConsumerStatefulWidget {
  const CreateEditFoodScreen({
    required this.args,
    super.key,
  });

  final CreateEditFoodArgs args;

  @override
  ConsumerState<CreateEditFoodScreen> createState() =>
      _CreateEditFoodScreenState();
}

class _CreateEditFoodScreenState extends ConsumerState<CreateEditFoodScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _barcodeController = TextEditingController();
  final TextEditingController _baseAmountController = TextEditingController();
  final TextEditingController _proteinController = TextEditingController();
  final TextEditingController _carbsController = TextEditingController();
  final TextEditingController _fatsController = TextEditingController();
  final TextEditingController _energyController = TextEditingController();

  final TextEditingController _sugarsController = TextEditingController();
  final TextEditingController _fiberController = TextEditingController();
  final TextEditingController _satFatController = TextEditingController();
  final TextEditingController _monoFatController = TextEditingController();
  final TextEditingController _polyFatController = TextEditingController();
  final TextEditingController _transFatController = TextEditingController();
  final TextEditingController _saltController = TextEditingController();
  final TextEditingController _sodiumController = TextEditingController();
  final TextEditingController _cholesterolController = TextEditingController();

  ServingLabel _servingLabel = ServingLabel.g;
  bool _hydratedPrefs = false;
  bool _energyManuallyEdited = false;
  bool _optionalExpanded = false;
  bool _shareToCommunity = false;
  bool _submitting = false;
  String? _formError;

  bool get _isEdit => widget.args.existingFood != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.args.existingFood;
    if (existing != null) {
      _nameController.text = existing.name;
      _brandController.text = existing.brand ?? '';
      _barcodeController.text = existing.barcode ?? '';
      _servingLabel = existing.servingLabel;
      _optionalExpanded = existing.micronutrients.hasAny;
      _energyManuallyEdited = EnergyAutoCalculator.hasManualDivergence(
        kcal: existing.kcal,
        proteinG: existing.proteinG,
        carbsG: existing.carbsG,
        fatsG: existing.fatsG,
      );
    } else if (widget.args.initialBarcode != null) {
      _barcodeController.text = widget.args.initialBarcode!;
    }
  }

  void _hydrateUnitsOnce(UserPreferencesEntity prefs) {
    if (_hydratedPrefs) {
      return;
    }
    _hydratedPrefs = true;

    final existing = widget.args.existingFood;
    if (existing != null) {
      final displayBase = NutritionDisplayFormatter.toDisplayQuantity(
        existing.baseAmountG,
        existing.servingLabel,
        prefs,
      );
      _baseAmountController.text =
          NutritionDisplayFormatter.formatDecimalCompact(
        displayBase,
        prefs,
      );
      _proteinController.text = NutritionDisplayFormatter.formatDecimalCompact(
        existing.proteinG,
        prefs,
      );
      _carbsController.text = NutritionDisplayFormatter.formatDecimalCompact(
        existing.carbsG,
        prefs,
      );
      _fatsController.text = NutritionDisplayFormatter.formatDecimalCompact(
        existing.fatsG,
        prefs,
      );
      _energyController.text = NutritionDisplayFormatter.formatDecimalCompact(
        NutritionDisplayFormatter.toDisplayEnergy(existing.kcal, prefs),
        prefs,
        maxDecimals: 0,
      );

      final m = existing.micronutrients;
      void setOpt(TextEditingController c, double? v, {int dec = 1}) {
        if (v != null) {
          c.text = NutritionDisplayFormatter.formatDecimalCompact(
            v,
            prefs,
            maxDecimals: dec,
          );
        }
      }

      setOpt(_sugarsController, m.sugarsG);
      setOpt(_fiberController, m.fiberG);
      setOpt(_satFatController, m.saturatedFatG);
      setOpt(_monoFatController, m.monounsaturatedFatG);
      setOpt(_polyFatController, m.polyunsaturatedFatG);
      setOpt(_transFatController, m.transFatG);
      setOpt(_saltController, m.saltG, dec: 2);
      setOpt(_sodiumController, m.sodiumMg, dec: 0);
      setOpt(_cholesterolController, m.cholesterolMg, dec: 0);
    } else {
      final displayBase = NutritionDisplayFormatter.toDisplayQuantity(
        100,
        _servingLabel,
        prefs,
      );
      _baseAmountController.text =
          NutritionDisplayFormatter.formatDecimalCompact(
        displayBase,
        prefs,
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _barcodeController.dispose();
    _baseAmountController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatsController.dispose();
    _energyController.dispose();
    _sugarsController.dispose();
    _fiberController.dispose();
    _satFatController.dispose();
    _monoFatController.dispose();
    _polyFatController.dispose();
    _transFatController.dispose();
    _saltController.dispose();
    _sodiumController.dispose();
    _cholesterolController.dispose();
    super.dispose();
  }

  void _onServingLabelSelected(
    ServingLabel next,
    UserPreferencesEntity prefs,
  ) {
    setState(() {
      _servingLabel = next;
      if (!_isEdit) {
        final isDiscrete =
            next == ServingLabel.unit ||
            next == ServingLabel.serving ||
            next == ServingLabel.tbsp ||
            next == ServingLabel.tsp;
        if (isDiscrete) {
          _baseAmountController.text = '1';
        } else {
          final displayDefault = NutritionDisplayFormatter.toDisplayQuantity(
            100,
            next,
            prefs,
          );
          _baseAmountController.text =
              NutritionDisplayFormatter.formatDecimalCompact(
            displayDefault,
            prefs,
          );
        }
      }
    });
  }

  void _recalculateAutoEnergy(UserPreferencesEntity prefs) {
    if (_energyManuallyEdited) {
      return;
    }
    final p =
        NutritionDisplayFormatter.parseFlexibleDouble(_proteinController.text) ??
        0;
    final c =
        NutritionDisplayFormatter.parseFlexibleDouble(_carbsController.text) ??
        0;
    final f =
        NutritionDisplayFormatter.parseFlexibleDouble(_fatsController.text) ??
        0;
    final autoKcal = EnergyAutoCalculator.calculateAutoKcal(
      proteinG: p,
      carbsG: c,
      fatsG: f,
    );
    if (autoKcal <= 0 &&
        _proteinController.text.trim().isEmpty &&
        _carbsController.text.trim().isEmpty &&
        _fatsController.text.trim().isEmpty) {
      _energyController.clear();
      return;
    }
    final displayVal =
        NutritionDisplayFormatter.toDisplayEnergy(autoKcal, prefs).round();
    _energyController.text = displayVal.toString();
  }

  void _resetAutoEnergy(UserPreferencesEntity prefs) {
    setState(() {
      _energyManuallyEdited = false;
      _recalculateAutoEnergy(prefs);
    });
  }

  Future<void> _scanBarcodeIntoField() async {
    final outcome = await context.push<BarcodeScanOutcome>(
      IronRoutes.nutritionBarcodeScanner,
    );
    if (!mounted || outcome == null) {
      return;
    }
    if (outcome.manualBarcode != null) {
      setState(() => _barcodeController.text = outcome.manualBarcode!);
    } else if (outcome.foundFood?.barcode != null) {
      setState(() => _barcodeController.text = outcome.foundFood!.barcode!);
    }
  }

  Future<void> _submit(String userId, UserPreferencesEntity prefs) async {
    final name = _nameController.text.trim();
    final proteRaw = _proteinController.text.trim();
    final carbsRaw = _carbsController.text.trim();
    final fatsRaw = _fatsController.text.trim();

    if (name.isEmpty ||
        proteRaw.isEmpty ||
        carbsRaw.isEmpty ||
        fatsRaw.isEmpty) {
      setState(() {
        _formError =
            'Completa el nombre y los tres macros obligatorios (Proteínas, Carbos y Grasas).';
      });
      return;
    }

    final prote = NutritionDisplayFormatter.parseFlexibleDouble(proteRaw);
    final carbs = NutritionDisplayFormatter.parseFlexibleDouble(carbsRaw);
    final fats = NutritionDisplayFormatter.parseFlexibleDouble(fatsRaw);
    if (prote == null ||
        carbs == null ||
        fats == null ||
        prote < 0 ||
        carbs < 0 ||
        fats < 0) {
      setState(() {
        _formError = 'Los macronutrientes deben ser valores numéricos >= 0.';
      });
      return;
    }

    final displayBase =
        NutritionDisplayFormatter.parseFlexibleDouble(
          _baseAmountController.text,
        ) ??
        100;
    if (displayBase <= 0) {
      setState(() {
        _formError = 'La cantidad base debe ser mayor que 0.';
      });
      return;
    }
    final siBaseAmount = NutritionDisplayFormatter.fromDisplayQuantity(
      displayBase,
      _servingLabel,
      prefs,
    );

    final barcode = _barcodeController.text.trim();
    if (_shareToCommunity && barcode.isEmpty) {
      setState(() {
        _formError =
            'Para compartir en el catálogo comunitario debes incluir un código de barras.';
      });
      return;
    }
    if (barcode.isNotEmpty && !foodBarcodePattern.hasMatch(barcode)) {
      setState(() {
        _formError =
            'El código de barras debe tener entre 4 y 64 caracteres alfanuméricos.';
      });
      return;
    }

    double? manualKcal;
    final energyRaw = _energyController.text.trim();
    if (_energyManuallyEdited && energyRaw.isNotEmpty) {
      final parsedEnergy =
          NutritionDisplayFormatter.parseFlexibleDouble(energyRaw);
      if (parsedEnergy == null || parsedEnergy < 0) {
        setState(() => _formError = 'Introduce un valor calórico válido.');
        return;
      }
      manualKcal = NutritionDisplayFormatter.fromDisplayEnergy(
        parsedEnergy,
        prefs,
      );
    }

    double? optMicro(TextEditingController c, String label) {
      final raw = c.text.trim();
      if (raw.isEmpty) {
        return null;
      }
      final parsed = NutritionDisplayFormatter.parseFlexibleDouble(raw);
      if (parsed == null || parsed < 0) {
        throw DomainValidationFailure(
          field: label,
          message: '$label debe ser >= 0.',
        );
      }
      return parsed;
    }

    Micronutrients micros;
    try {
      micros = Micronutrients(
        sugarsG: optMicro(_sugarsController, 'Azúcares'),
        fiberG: optMicro(_fiberController, 'Fibra'),
        saturatedFatG: optMicro(_satFatController, 'Grasas saturadas'),
        monounsaturatedFatG:
            optMicro(_monoFatController, 'Grasas monoinsaturadas'),
        polyunsaturatedFatG:
            optMicro(_polyFatController, 'Grasas poliinsaturadas'),
        transFatG: optMicro(_transFatController, 'Grasas trans'),
        saltG: optMicro(_saltController, 'Sal'),
        sodiumMg: optMicro(_sodiumController, 'Sodio'),
        cholesterolMg: optMicro(_cholesterolController, 'Colesterol'),
      );
    } on DomainValidationFailure catch (err) {
      setState(() => _formError = err.message);
      return;
    }

    setState(() {
      _formError = null;
      _submitting = true;
    });

    try {
      final foodsRepo = ref.read(foodsRepositoryProvider);
      final brandText = _brandController.text.trim();
      final input = UpsertFoodInput(
        name: name,
        brand: brandText.isEmpty ? null : brandText,
        barcode: barcode.isEmpty ? null : barcode,
        baseAmountG: siBaseAmount,
        defaultServingG: siBaseAmount,
        servingLabel: _servingLabel,
        kcal: manualKcal,
        proteinG: prote,
        carbsG: carbs,
        fatsG: fats,
        micronutrients: micros,
        contributeToCommunity: !_isEdit && _shareToCommunity,
      );

      final savedFood = _isEdit
          ? await foodsRepo.updateFood(
              userId,
              widget.args.existingFood!.id,
              input,
            )
          : await foodsRepo.createFood(userId, input);

      final hasMealTarget = widget.args.mealSlotId != null &&
          widget.args.diaryDateIso != null;
      if (!_isEdit && hasMealTarget) {
        await ref.read(diaryRepositoryProvider).logFoodEntry(
              userId,
              LogDiaryFoodInput(
                diaryDateIso: widget.args.diaryDateIso!,
                mealSlotId: widget.args.mealSlotId!,
                foodId: savedFood.id,
                quantityG: savedFood.defaultServingG,
              ),
            );
      }

      if (!mounted) {
        return;
      }
      if (_isEdit) {
        showIronToast(context, '${savedFood.name} actualizado');
        context.pop(savedFood);
      } else if (hasMealTarget) {
        showIronToast(
          context,
          '${savedFood.name} guardado y añadido a ${widget.args.mealSlotName}',
        );
        context.pop(true);
      } else {
        showIronToast(context, 'Alimento guardado: ${savedFood.name}');
        context.pop(savedFood);
      }
    } catch (err) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _formError = describeUiError(err);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryUser = ref.watch(primaryUserStreamProvider).valueOrNull;
    if (primaryUser == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: IronColors.hero),
        ),
      );
    }

    final userId = primaryUser.id;
    final prefs =
        ref.watch(userPreferencesStreamProvider(userId)).valueOrNull ??
            defaultUserPreferences(userId);
    _hydrateUnitsOnce(prefs);

    final displayUnit = NutritionDisplayFormatter.displayUnitForServing(
      _servingLabel,
      prefs,
    );
    final energyUnitLabel = NutritionDisplayFormatter.energyUnitLabel(prefs);
    final hasMealTarget =
        !_isEdit &&
        widget.args.mealSlotId != null &&
        widget.args.diaryDateIso != null;

    final ctaLabel = _isEdit
        ? 'Guardar cambios'
        : hasMealTarget
            ? 'Guardar y añadir a ${widget.args.mealSlotName}'
            : 'Guardar alimento';

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            IronSpacing.screenHorizontal,
            10,
            IronSpacing.screenHorizontal,
            28,
          ),
          children: <Widget>[
            NutritionSubviewTopbar(
              title: _isEdit ? 'Editar alimento' : 'Nuevo alimento',
              subtitle: 'Se guardará en Mis Alimentos',
              onBack: () => context.pop(),
            ),
            const SizedBox(height: 14),
            IronSurfaceCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const _FormCardHeader(
                    title: 'Información básica',
                    badgeText: 'Datos base',
                    isRequired: true,
                  ),
                  const SizedBox(height: 13),
                  _CompactLabeledField(
                    fieldKey: const Key('cf_name_input'),
                    label: 'Nombre del alimento *',
                    controller: _nameController,
                    placeholder: 'Ej. Yogur natural proteico',
                  ),
                  const SizedBox(height: 12),
                  _CompactLabeledField(
                    fieldKey: const Key('cf_brand_input'),
                    label: 'Marca (opcional)',
                    controller: _brandController,
                    placeholder: 'Ej. Hacendado, MyProtein...',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: _CompactLabeledField(
                          fieldKey: const Key('cf_barcode_input'),
                          label: 'Código de barras (EAN/QR)',
                          controller: _barcodeController,
                          placeholder: 'Ej. 8410076472011',
                          tabular: true,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: IronColors.tintOlive,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(13),
                        ),
                        child: InkWell(
                          key: const Key('cf_scan_barcode_btn'),
                          borderRadius: const BorderRadius.all(
                            Radius.circular(13),
                          ),
                          onTap: () => unawaited(_scanBarcodeIntoField()),
                          child: const Tooltip(
                            message: 'Escanear código',
                            child: SizedBox(
                              width: 42,
                              height: 42,
                              child: Icon(
                                Icons.qr_code_scanner_rounded,
                                size: 19,
                                color: IronColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Valores nutricionales por',
                    style: IronTypography.labelCompact.copyWith(
                      color: IronColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _CompactInputBox(
                          fieldKey: const Key('cf_base_amount_input'),
                          controller: _baseAmountController,
                          placeholder: '100',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          tabular: true,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Unidad: $displayUnit',
                          style: IronTypography.bodySecondary.copyWith(
                            fontWeight: FontWeight.w600,
                            color: IronColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Unidad de medida',
                    style: IronTypography.labelCompact.copyWith(
                      color: IronColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: <Widget>[
                      for (final label in ServingLabel.values)
                        _UnitChip(
                          label: NutritionDisplayFormatter.displayUnitForServing(
                            label,
                            prefs,
                          ),
                          isActive: _servingLabel == label,
                          onTap: () => _onServingLabelSelected(label, prefs),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            IronSurfaceCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const _FormCardHeader(
                    title: 'Macronutrientes',
                    badgeText: 'Obligatorios *',
                    isRequired: true,
                  ),
                  const SizedBox(height: 13),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _MacroInputCol(
                          fieldKey: const Key('cf_protein_input'),
                          dotColor: IronColors.macroProteinDot,
                          label: 'Proteínas *',
                          controller: _proteinController,
                          onChanged: (_) => _recalculateAutoEnergy(prefs),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MacroInputCol(
                          fieldKey: const Key('cf_carbs_input'),
                          dotColor: IronColors.macroCarbs,
                          label: 'Carbos *',
                          controller: _carbsController,
                          onChanged: (_) => _recalculateAutoEnergy(prefs),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MacroInputCol(
                          fieldKey: const Key('cf_fats_input'),
                          dotColor: IronColors.macroFats,
                          label: 'Grasas *',
                          controller: _fatsController,
                          onChanged: (_) => _recalculateAutoEnergy(prefs),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: const BoxDecoration(
                      color: IronColors.hero,
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Energía total',
                                style: IronTypography.labelCompact.copyWith(
                                  color: IronColors.textDarkMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 6,
                                children: <Widget>[
                                  Text(
                                    _energyManuallyEdited
                                        ? 'Editado manualmente'
                                        : 'Calculada (4P+4C+9G)',
                                    style: IronTypography.tabBarLabel.copyWith(
                                      color: IronColors.darkSubtleText,
                                    ),
                                  ),
                                  if (_energyManuallyEdited)
                                    GestureDetector(
                                      key: const Key('cf_reset_auto_energy'),
                                      onTap: () => _resetAutoEnergy(prefs),
                                      child: Text(
                                        'Auto',
                                        style: IronTypography.tabBarLabel
                                            .copyWith(
                                          color: IronColors.accentLime,
                                          decoration: TextDecoration.underline,
                                          decorationColor:
                                              IronColors.accentLime,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: const BoxDecoration(
                            color: IronColors.heroSub,
                            borderRadius: BorderRadius.all(
                              Radius.circular(11),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              SizedBox(
                                width: 68,
                                child: TextField(
                                  key: const Key('cf_energy_input'),
                                  controller: _energyController,
                                  textAlign: TextAlign.right,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  onChanged: (String v) {
                                    setState(() {
                                      _energyManuallyEdited =
                                          v.trim().isNotEmpty;
                                      if (!_energyManuallyEdited) {
                                        _recalculateAutoEnergy(prefs);
                                      }
                                    });
                                  },
                                  style: IronTypography.cardTitle.tabular
                                      .copyWith(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: IronColors.accentLime,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: '0',
                                    hintStyle: IronTypography.cardTitle.tabular
                                        .copyWith(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: IronColors.darkSubtleText,
                                    ),
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    filled: false,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                energyUnitLabel,
                                style: IronTypography.labelCompact.copyWith(
                                  color: IronColors.textDarkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            IronSurfaceCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  GestureDetector(
                    key: const Key('cf_optional_toggle'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(
                      () => _optionalExpanded = !_optionalExpanded,
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Detalle nutricional',
                                style: IronTypography.cardTitle.copyWith(
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Fibra, azúcares, tipos de grasas, sal...',
                                style: IronTypography.bodySecondary.copyWith(
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: const BoxDecoration(
                            color: IronColors.canvas,
                            borderRadius: IronRadii.pillBorder,
                          ),
                          child: Text(
                            'Opcional',
                            style: IronTypography.labelCompact.copyWith(
                              fontSize: 10.5,
                              color: IronColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: IronColors.tintOlive,
                            borderRadius: BorderRadius.all(Radius.circular(9)),
                          ),
                          child: AnimatedRotation(
                            turns: _optionalExpanded ? 0.5 : 0.0,
                            duration: IronMotion.drawerExpand,
                            curve: IronMotion.masterCurve,
                            child: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: IronColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedSize(
                    duration: IronMotion.drawerExpand,
                    curve: IronMotion.masterCurve,
                    alignment: Alignment.topCenter,
                    child: _optionalExpanded
                        ? Container(
                            margin: const EdgeInsets.only(top: 12),
                            padding: const EdgeInsets.only(top: 12),
                            decoration: const BoxDecoration(
                              border: Border(
                                top: BorderSide(
                                  color: IronColors.dividerSubtle,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                const _MicroSubhead('Carbohidratos y fibra'),
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: _CompactLabeledField(
                                        fieldKey:
                                            const Key('cf_sugars_input'),
                                        label: 'Azúcares (g)',
                                        controller: _sugarsController,
                                        placeholder: '0',
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        tabular: true,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _CompactLabeledField(
                                        fieldKey: const Key('cf_fiber_input'),
                                        label: 'Fibra (g)',
                                        controller: _fiberController,
                                        placeholder: '0',
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        tabular: true,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                const _MicroSubhead('Desglose de grasas'),
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: _CompactLabeledField(
                                        fieldKey: const Key('cf_sat_input'),
                                        label: 'Saturadas (g)',
                                        controller: _satFatController,
                                        placeholder: '0',
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        tabular: true,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _CompactLabeledField(
                                        fieldKey: const Key('cf_mono_input'),
                                        label: 'Monoinsat. (g)',
                                        controller: _monoFatController,
                                        placeholder: '0',
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        tabular: true,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: _CompactLabeledField(
                                        fieldKey: const Key('cf_poly_input'),
                                        label: 'Poliinsat. (g)',
                                        controller: _polyFatController,
                                        placeholder: '0',
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        tabular: true,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _CompactLabeledField(
                                        fieldKey: const Key('cf_trans_input'),
                                        label: 'Grasas trans (g)',
                                        controller: _transFatController,
                                        placeholder: '0',
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        tabular: true,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                const _MicroSubhead('Minerales y otros'),
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: _CompactLabeledField(
                                        fieldKey: const Key('cf_salt_input'),
                                        label: 'Sal (g)',
                                        controller: _saltController,
                                        placeholder: '0',
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        tabular: true,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _CompactLabeledField(
                                        fieldKey:
                                            const Key('cf_sodium_input'),
                                        label: 'Sodio (mg)',
                                        controller: _sodiumController,
                                        placeholder: '0',
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        tabular: true,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _CompactLabeledField(
                                        fieldKey: const Key('cf_chol_input'),
                                        label: 'Colest. (mg)',
                                        controller: _cholesterolController,
                                        placeholder: '0',
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        tabular: true,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            if (!_isEdit) ...<Widget>[
              const SizedBox(height: 14),
              IronSurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Compartir en catálogo comunitario',
                            style: IronTypography.labelCompact.copyWith(
                              fontSize: 13.5,
                              color: IronColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Ayuda a otros usuarios cuando hay conexión (requiere código de barras).',
                            style: IronTypography.bodySecondary.copyWith(
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    IronSwitch(
                      key: const Key('cf_community_switch'),
                      semanticLabel: 'Compartir en catálogo comunitario',
                      value: _shareToCommunity,
                      onChanged: (bool v) =>
                          setState(() => _shareToCommunity = v),
                    ),
                  ],
                ),
              ),
            ],
            if (_formError != null) ...<Widget>[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: const BoxDecoration(
                  color: IronColors.dangerBg,
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                child: Text(
                  _formError!,
                  style: IronTypography.labelCompact.copyWith(
                    color: IronColors.danger,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            IronPrimaryCtaButton(
              key: const Key('cf_save_btn'),
              label: ctaLabel,
              leadingIcon: Icons.check_rounded,
              isLoading: _submitting,
              onPressed: _submitting ? null : () => unawaited(_submit(userId, prefs)),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormCardHeader extends StatelessWidget {
  const _FormCardHeader({
    required this.title,
    required this.badgeText,
    required this.isRequired,
  });

  final String title;
  final String badgeText;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: IronTypography.cardTitle.copyWith(fontSize: 15),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: isRequired ? IronColors.tintOlive : IronColors.canvas,
            borderRadius: IronRadii.pillBorder,
          ),
          child: Text(
            badgeText,
            style: IronTypography.labelCompact.copyWith(
              fontSize: 10.5,
              color:
                  isRequired ? IronColors.accentOlive : IronColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _CompactLabeledField extends StatelessWidget {
  const _CompactLabeledField({
    required this.label,
    required this.controller,
    this.placeholder,
    this.keyboardType,
    this.tabular = false,
    this.fieldKey,
  });

  final String label;
  final TextEditingController controller;
  final String? placeholder;
  final TextInputType? keyboardType;
  final bool tabular;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: IronTypography.labelCompact.copyWith(
            color: IronColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        _CompactInputBox(
          fieldKey: fieldKey,
          controller: controller,
          placeholder: placeholder,
          keyboardType: keyboardType,
          tabular: tabular,
        ),
      ],
    );
  }
}

class _CompactInputBox extends StatelessWidget {
  const _CompactInputBox({
    required this.controller,
    this.placeholder,
    this.keyboardType,
    this.tabular = false,
    this.onChanged,
    this.fieldKey,
  });

  final TextEditingController controller;
  final String? placeholder;
  final TextInputType? keyboardType;
  final bool tabular;
  final ValueChanged<String>? onChanged;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: TextField(
        key: fieldKey,
        controller: controller,
        keyboardType: keyboardType,
        onChanged: onChanged,
        style: tabular
            ? IronTypography.bodyInput.tabular
            : IronTypography.bodyInput,
        decoration: InputDecoration(
          hintText: placeholder,
          filled: true,
          fillColor: IronColors.canvas,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          enabledBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(13)),
            borderSide: BorderSide(color: IronColors.borderCard),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(13)),
            borderSide: BorderSide(color: IronColors.hero, width: 1.4),
          ),
        ),
      ),
    );
  }
}

class _UnitChip extends StatelessWidget {
  const _UnitChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? IronColors.hero : IronColors.canvas,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        side: BorderSide(
          color: isActive ? IronColors.hero : IronColors.borderCard,
        ),
      ),
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Text(
            label,
            style: IronTypography.labelCompact.copyWith(
              fontSize: 12.5,
              color: isActive ? IronColors.accentLime : IronColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _MacroInputCol extends StatelessWidget {
  const _MacroInputCol({
    required this.dotColor,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.fieldKey,
  });

  final Color dotColor;
  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final Key? fieldKey;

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
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: IronTypography.labelCompact.copyWith(
                  color: IronColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        _CompactInputBox(
          fieldKey: fieldKey,
          controller: controller,
          placeholder: 'g',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          tabular: true,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _MicroSubhead extends StatelessWidget {
  const _MicroSubhead(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: IronTypography.kickerUppercase.copyWith(
          color: IronColors.textSecondary,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
