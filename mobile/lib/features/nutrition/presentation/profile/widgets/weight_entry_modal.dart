import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/errors/error_message.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/features/users/data/weight_entries_repository.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/unit_converter.dart';

/// Centered modal for editing or soft-deleting a historical weight entry.
class WeightEntryModal extends ConsumerStatefulWidget {
  const WeightEntryModal({
    required this.userId,
    required this.entry,
    required this.preferences,
    super.key,
  });

  final String userId;
  final WeightEntryEntity entry;
  final UserPreferencesEntity preferences;

  @override
  ConsumerState<WeightEntryModal> createState() => _WeightEntryModalState();
}

class _WeightEntryModalState extends ConsumerState<WeightEntryModal> {
  late final TextEditingController _weightController;
  late final TextEditingController _noteController;
  late WeightContextTag _contextTag;
  late String _loggedDateIso;
  String? _errorText;
  bool _busy = false;

  bool get _isImperial => widget.preferences.weightUnit == WeightUnit.lb;

  @override
  void initState() {
    super.initState();
    final displayWeight = _isImperial
        ? UnitConverter.kgToLb(widget.entry.weightKg)
        : widget.entry.weightKg;
    _weightController = TextEditingController(
      text: displayWeight.toStringAsFixed(1),
    );
    _noteController = TextEditingController(text: widget.entry.note ?? '');
    _contextTag = widget.entry.contextTag;
    _loggedDateIso = widget.entry.loggedDateIso;
  }

  @override
  void dispose() {
    _weightController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final parsed = double.tryParse(
      _weightController.text.trim().replaceAll(',', '.'),
    );
    if (parsed == null) {
      setState(() => _errorText = 'Introduce un peso válido.');
      return;
    }

    final weightKg = _isImperial ? UnitConverter.lbToKg(parsed) : parsed;
    if (weightKg < 20 || weightKg > 400) {
      setState(
        () => _errorText = 'El peso debe estar entre 20 y 400 kg equivalentes.',
      );
      return;
    }

    setState(() {
      _busy = true;
      _errorText = null;
    });

    try {
      await ref.read(weightEntriesRepositoryProvider).updateWeight(
            widget.userId,
            widget.entry.id,
            UpsertWeightEntryInput(
              weightKg: weightKg,
              loggedDateIso: _loggedDateIso,
              recordedAtMs: widget.entry.recordedAtMs,
              contextTag: _contextTag,
              note: _noteController.text.trim(),
              externalSource: widget.entry.externalSource,
            ),
          );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
      showIronToast(context, 'Registro actualizado');
    } on Object catch (err) {
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
        _errorText = describeUiError(err);
      });
    }
  }

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _errorText = null;
    });
    try {
      await ref
          .read(weightEntriesRepositoryProvider)
          .deleteWeight(widget.userId, widget.entry.id);
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
      showIronToast(context, 'Registro eliminado');
    } on Object catch (err) {
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
        _errorText = describeUiError(err);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final unit = _isImperial ? 'lb' : 'kg';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        IronSheetHeader(
          title: 'Editar registro',
          subtitle: _loggedDateIso,
        ),
        IronTextField(
          label: 'Peso ($unit)',
          controller: _weightController,
          tabular: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 12),
        const Text('Momento del registro', style: IronTypography.labelCompact),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: WeightContextTag.values.map((WeightContextTag tag) {
            final active = tag == _contextTag;
            return ChoiceChip(
              label: Text(_labelForTag(tag)),
              selected: active,
              selectedColor: IronColors.hero,
              backgroundColor: IronColors.canvas,
              side: BorderSide(
                color: active ? IronColors.hero : IronColors.borderCard,
              ),
              labelStyle: IronTypography.labelCompact.copyWith(
                fontSize: 11.5,
                color: active ? IronColors.accentLime : IronColors.textPrimary,
              ),
              onSelected: (_) => setState(() => _contextTag = tag),
            );
          }).toList(growable: false),
        ),
        const SizedBox(height: 12),
        IronTextField(
          label: 'Nota opcional',
          controller: _noteController,
          placeholder: 'Ej. Día post-entreno intenso',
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
          isLoading: _busy,
          onPressed: _save,
        ),
        const SizedBox(height: 10),
        IronOutlineButton(
          label: 'Eliminar registro',
          leading: const Icon(
            Icons.delete_outline_rounded,
            size: 18,
            color: IronColors.danger,
          ),
          foregroundColor: IronColors.danger,
          backgroundColor: IronColors.dangerBg,
          borderColor: IronColors.dangerBorder,
          onPressed: _busy ? null : _delete,
        ),
      ],
    );
  }

  String _labelForTag(WeightContextTag tag) {
    return switch (tag) {
      WeightContextTag.fasted => 'En ayunas',
      WeightContextTag.postWorkout => 'Post-entreno',
      WeightContextTag.morning => 'Mañana',
      WeightContextTag.evening => 'Noche',
      WeightContextTag.other => 'Otro',
    };
  }
}
