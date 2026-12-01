import 'package:flutter/material.dart';

import 'package:iron_mobile/core/design_system/design_system.dart';

enum LegalTab {
  terms,
  privacy,
}

/// 2-tab Terms & Privacy bottom sheet matching `login_register.html` copy.
class LegalSheet extends StatefulWidget {
  const LegalSheet({
    required this.initialTab,
    required this.onAccept,
    super.key,
  });

  final LegalTab initialTab;
  final VoidCallback onAccept;

  @override
  State<LegalSheet> createState() => _LegalSheetState();
}

class _LegalSheetState extends State<LegalSheet> {
  late LegalTab _activeTab;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final isTerms = _activeTab == LegalTab.terms;
    final title =
        isTerms ? 'Términos y condiciones' : 'Política de privacidad';
    final paragraphs = isTerms
        ? const <String>[
            'IRON te ofrece herramientas de seguimiento nutricional, planificación de entrenamiento y control de progreso personal.',
            'La información registrada tiene fines informativos y de seguimiento deportivo; no sustituye el asesoramiento médico profesional.',
            'Puedes exportar o eliminar tu cuenta y todos tus registros en cualquier momento desde Configuración.',
          ]
        : const <String>[
            'Tus datos de nutrición, entrenamientos y peso corporal se almacenan cifrados y nunca se comparten ni venden a terceros.',
            'Las integraciones opcionales con Apple Salud o Health Connect requieren tu permiso explícito y pueden revocarse en un toque.',
            'Solo recopilamos los datos mínimos necesarios para sincronizar tu cuenta entre tus dispositivos.',
          ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        IronSheetHeader(
          title: title,
          subtitle: 'Resumen legal de IRON',
        ),
        IronSegmentedControl<LegalTab>(
          isFullWidth: true,
          selected: _activeTab,
          options: const <IronSegmentOption<LegalTab>>[
            IronSegmentOption<LegalTab>(
              value: LegalTab.terms,
              label: 'Términos',
            ),
            IronSegmentOption<LegalTab>(
              value: LegalTab.privacy,
              label: 'Privacidad',
            ),
          ],
          onChanged: (LegalTab next) => setState(() => _activeTab = next),
        ),
        const SizedBox(height: 14),
        IronSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (var i = 0; i < paragraphs.length; i++) ...<Widget>[
                Text(paragraphs[i], style: IronTypography.bodySecondary),
                if (i < paragraphs.length - 1) const SizedBox(height: 10),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        IronPrimaryCtaButton(
          label: 'Entendido y aceptar',
          onPressed: () {
            widget.onAccept();
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}
