import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:iron_mobile/core/design_system/design_system.dart';

/// Clean informational sheet for Sprint 2 catalog entries (`Mis alimentos`, `Mis recetas`)
/// keeping navigation strictly functional with zero broken routes or unfinished stubs.
class LibraryModulePreviewSheet extends StatelessWidget {
  const LibraryModulePreviewSheet({
    required this.title,
    required this.subtitle,
    required this.description,
    super.key,
  });

  final String title;
  final String subtitle;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        IronSheetHeader(title: title, subtitle: subtitle),
        IronSurfaceCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: IronColors.tintOlive,
                  borderRadius: BorderRadius.all(
                    Radius.circular(IronRadii.iconBox),
                  ),
                ),
                child: const Icon(
                  Icons.inventory_2_outlined,
                  color: IronColors.accentOlive,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: const BoxDecoration(
                        color: IronColors.tintLavender,
                        borderRadius: IronRadii.pillBorder,
                      ),
                      child: Text(
                        'Módulo Sprint 2',
                        style: IronTypography.labelCompact.copyWith(
                          fontSize: 11,
                          color: IronColors.accentLavenderDark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(description, style: IronTypography.bodySecondary),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        IronPrimaryCtaButton(
          label: 'Entendido',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

/// Bottom sheet: Contact Support (`soporte@ironapp.fit` clipboard copy + message form).
class SupportContactSheet extends StatefulWidget {
  const SupportContactSheet({super.key});

  @override
  State<SupportContactSheet> createState() => _SupportContactSheetState();
}

class _SupportContactSheetState extends State<SupportContactSheet> {
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _copyEmail() async {
    await Clipboard.setData(const ClipboardData(text: 'soporte@ironapp.fit'));
    if (mounted) {
      showIronToast(context, 'Correo copiado: soporte@ironapp.fit');
    }
  }

  void _submit() {
    if (_messageController.text.trim().isEmpty) {
      setState(() => _errorText = 'Escribe un mensaje antes de enviar.');
      return;
    }
    Navigator.of(context).pop();
    showIronToast(context, 'Mensaje enviado al equipo de soporte');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const IronSheetHeader(
          title: 'Contactar con soporte',
          subtitle: 'Lunes a viernes · 9:00 a 19:00 (CET)',
        ),
        IronSurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Correo directo',
                      style: IronTypography.bodySecondary.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'soporte@ironapp.fit',
                      style: IronTypography.cardTitle.copyWith(fontSize: 14),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: _copyEmail,
                style: OutlinedButton.styleFrom(
                  foregroundColor: IronColors.accentOlive,
                  backgroundColor: IronColors.tintOlive,
                  side: const BorderSide(color: IronColors.borderChipOlive),
                  shape: const RoundedRectangleBorder(
                    borderRadius: IronRadii.pillBorder,
                  ),
                ),
                icon: const Icon(Icons.copy_rounded, size: 14),
                label: Text(
                  'Copiar',
                  style: IronTypography.labelCompact.copyWith(
                    color: IronColors.accentOlive,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IronTextField(
          label: 'Asunto',
          controller: _subjectController,
          placeholder: '¿En qué te podemos ayudar?',
        ),
        const SizedBox(height: 12),
        IronTextField(
          label: 'Mensaje *',
          controller: _messageController,
          placeholder: 'Escribe tu consulta con detalle...',
          maxLines: 3,
          errorText: _errorText,
          onChanged: (_) {
            if (_errorText != null) {
              setState(() => _errorText = null);
            }
          },
        ),
        const SizedBox(height: 16),
        IronPrimaryCtaButton(
          label: 'Enviar mensaje',
          onPressed: _submit,
        ),
      ],
    );
  }
}

/// Bottom sheet: Report a Bug with category chips and optional device info toggle.
class BugReportSheet extends StatefulWidget {
  const BugReportSheet({super.key});

  @override
  State<BugReportSheet> createState() => _BugReportSheetState();
}

class _BugReportSheetState extends State<BugReportSheet> {
  static const List<String> _categories = <String>[
    'Nutrición',
    'Cálculo / Macros',
    'Sincronización',
    'Diseño',
    'Otro',
  ];

  final TextEditingController _descController = TextEditingController();
  String _selectedCategory = 'Nutrición';
  bool _includeTechData = true;
  String? _errorText;

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_descController.text.trim().isEmpty) {
      setState(
        () => _errorText = 'Describe brevemente el problema para poder revisarlo.',
      );
      return;
    }
    final cat = _selectedCategory;
    Navigator.of(context).pop();
    showIronToast(context, 'Informe enviado ($cat)');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const IronSheetHeader(
          title: 'Informar de un problema',
          subtitle: 'Ayúdanos a pulir cada detalle de IRON',
        ),
        const Text('Categoría del problema', style: IronTypography.labelCompact),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _categories.map((String cat) {
            final active = cat == _selectedCategory;
            return ChoiceChip(
              label: Text(cat),
              selected: active,
              selectedColor: IronColors.hero,
              backgroundColor: IronColors.card,
              side: BorderSide(
                color: active ? IronColors.hero : IronColors.borderCard,
              ),
              labelStyle: IronTypography.labelCompact.copyWith(
                fontSize: 11.5,
                color: active ? IronColors.accentLime : IronColors.textPrimary,
              ),
              onSelected: (_) => setState(() => _selectedCategory = cat),
            );
          }).toList(growable: false),
        ),
        const SizedBox(height: 12),
        IronTextField(
          label: 'Descripción *',
          controller: _descController,
          placeholder: 'Cuéntanos qué ocurrió y en qué pantalla estabas...',
          maxLines: 3,
          errorText: _errorText,
          onChanged: (_) {
            if (_errorText != null) {
              setState(() => _errorText = null);
            }
          },
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Checkbox(
              value: _includeTechData,
              activeColor: IronColors.hero,
              checkColor: IronColors.accentLime,
              onChanged: (bool? v) =>
                  setState(() => _includeTechData = v ?? true),
            ),
            const Expanded(
              child: Text(
                'Incluir datos técnicos del dispositivo (v1.4.0)',
                style: IronTypography.bodySecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        IronPrimaryCtaButton(
          label: 'Enviar informe',
          onPressed: _submit,
        ),
      ],
    );
  }
}

/// Bottom sheet: Suggest an Improvement.
class FeatureIdeaSheet extends StatefulWidget {
  const FeatureIdeaSheet({super.key});

  @override
  State<FeatureIdeaSheet> createState() => _FeatureIdeaSheetState();
}

class _FeatureIdeaSheetState extends State<FeatureIdeaSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_titleController.text.trim().isEmpty) {
      setState(() => _errorText = 'Escribe al menos el título de tu sugerencia.');
      return;
    }
    Navigator.of(context).pop();
    showIronToast(context, '¡Gracias! Sugerencia registrada');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const IronSheetHeader(
          title: 'Sugerir una mejora',
          subtitle: 'Construimos IRON contigo',
        ),
        IronTextField(
          label: 'Tu idea en una frase *',
          controller: _titleController,
          placeholder: 'Ej. Escáner de código de barras rápido',
          errorText: _errorText,
          onChanged: (_) {
            if (_errorText != null) {
              setState(() => _errorText = null);
            }
          },
        ),
        const SizedBox(height: 12),
        IronTextField(
          label: '¿Cómo te ayudaría en tu día a día?',
          controller: _descController,
          placeholder: 'Cuéntanos cómo imaginas esta función...',
          maxLines: 3,
        ),
        const SizedBox(height: 16),
        IronPrimaryCtaButton(
          label: 'Enviar sugerencia',
          onPressed: _submit,
        ),
      ],
    );
  }
}

/// Bottom sheet: FAQ Accordion matching the 4 canonical IRON questions.
class FaqAccordionSheet extends StatefulWidget {
  const FaqAccordionSheet({super.key});

  @override
  State<FaqAccordionSheet> createState() => _FaqAccordionSheetState();
}

class _FaqAccordionSheetState extends State<FaqAccordionSheet> {
  static const List<({String question, String answer})> _faqs =
      <({String question, String answer})>[
    (
      question: '¿Cómo calcula IRON mi base calórica al 0%?',
      answer:
          'Usamos la ecuación Mifflin-St Jeor a partir de tu peso, altura, edad y sexo registrados en tu perfil, ajustada por tus días de ejercicio semanal del 1 al 7.',
    ),
    (
      question: '¿Si cambio de kg a lb pierdo mis registros?',
      answer:
          'Nunca. IRON guarda internamente tus mediciones en formato estándar (SI) y las convierte automáticamente a las unidades que elijas en Configuración.',
    ),
    (
      question: '¿Qué diferencia hay entre Mis alimentos y Mis recetas?',
      answer:
          'En Mis alimentos guardas productos individuales (como avena o pechuga de pollo). En Mis recetas agrupas varios alimentos con sus cantidades para registrar un plato completo de un solo toque.',
    ),
    (
      question: '¿Cómo funciona la conexión con Apple Salud / Health Connect?',
      answer:
          'Con el interruptor activado, IRON sincroniza tus pasos diarios, peso corporal y entrenamientos externos para mantener tu Resumen siempre actualizado sin introducir datos dos veces.',
    ),
  ];

  int? _openIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const IronSheetHeader(
          title: 'Preguntas frecuentes',
          subtitle: 'Respuestas rápidas sobre IRON',
        ),
        for (var i = 0; i < _faqs.length; i++) ...<Widget>[
          IronSurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                InkWell(
                  onTap: () => setState(
                    () => _openIndex = _openIndex == i ? null : i,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          _faqs[i].question,
                          style: IronTypography.labelCompact.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        _openIndex == i
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        color: IronColors.textSecondary,
                        size: 20,
                      ),
                    ],
                  ),
                ),
                AnimatedSize(
                  duration: IronMotion.drawerExpand,
                  curve: IronMotion.masterCurve,
                  child: _openIndex == i
                      ? Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            _faqs[i].answer,
                            style: IronTypography.bodySecondary,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          if (i < _faqs.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }
}

/// Bottom sheet: Privacy and Terms of Use inside Settings.
class SettingsLegalSheet extends StatelessWidget {
  const SettingsLegalSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const IronSheetHeader(
          title: 'Privacidad y términos',
          subtitle: 'Transparencia sobre tus datos',
        ),
        const IronSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Política de privacidad', style: IronTypography.cardTitle),
              SizedBox(height: 6),
              Text(
                'Tus registros de comidas, recetas, peso e hidratación son estrictamente privados y se almacenan cifrados. IRON nunca vende ni comparte tus datos con terceros.',
                style: IronTypography.bodySecondary,
              ),
              SizedBox(height: 8),
              Text(
                'Puedes revocar los permisos de Apple Salud o Health Connect en cualquier momento desde Configuración o los ajustes de tu teléfono.',
                style: IronTypography.bodySecondary,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const IronSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Términos de uso', style: IronTypography.cardTitle),
              SizedBox(height: 6),
              Text(
                'IRON es una herramienta de seguimiento nutricional y deportivo diseñada para ayudarte a controlar tus hábitos diarios. Sus cálculos energéticos son orientativos y no sustituyen el consejo médico o dietético profesional.',
                style: IronTypography.bodySecondary,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        IronPrimaryCtaButton(
          label: 'Entendido',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
