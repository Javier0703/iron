import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/features/nutrition/presentation/settings/settings_screen.dart';

import '../../../support/test_fakes.dart';

Future<AppDatabase> _seedUserDb(FakeIronClock clock) async {
  final db = AppDatabase(NativeDatabase.memory());
  final nowMs = clock.nowUtcMs();
  const userId = '01937e50-0000-7000-8000-000000000001';

  await db.into(db.localUsers).insert(
        LocalUsersCompanion.insert(
          id: userId,
          email: 'carlos@iron.app',
          handle: 'carlos_fit',
          displayName: 'Carlos Vega',
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  return db;
}

Future<void> _scrollAndTap(
  WidgetTester tester,
  Finder target, {
  double delta = 250,
}) async {
  await tester.scrollUntilVisible(
    target,
    delta,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'SettingsScreen toggles Metric/Imperial live preview, Sprint 2 library entries, reminders, and all 5 support/legal sheets',
    (WidgetTester tester) async {
      final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 12, 0, 0));
      final db = await _seedUserDb(clock);
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            appDatabaseProvider.overrideWithValue(db),
            ironClockProvider.overrideWithValue(clock),
          ],
          child: MaterialApp(
            theme: IronTheme.light,
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Metric live preview initially
      expect(find.text('Configuración'), findsOneWidget);
      expect(find.text('78,4 kg'), findsOneWidget);
      expect(find.text('179 cm'), findsOneWidget);
      expect(find.text('2.200 kcal'), findsOneWidget);
      expect(find.text('1.500 ml'), findsOneWidget);

      // Switch to Imperial -> Hero live preview updates & Drift saves
      await tester.tap(find.text('Imperial'));
      await tester.pumpAndSettle();
      expect(find.text('172.8 lb'), findsOneWidget);
      expect(find.text("5' 10\""), findsOneWidget);
      expect(find.text('50.7 fl oz'), findsOneWidget);

      final savedPrefs = await db.select(db.localUserPreferences).getSingle();
      expect(savedPrefs.weightUnit, 'lb');
      expect(savedPrefs.heightUnit, 'ft_in');
      expect(savedPrefs.waterUnit, 'fl_oz');

      // Switch energy to kJ
      await _scrollAndTap(tester, find.text('kJ'));
      await tester.scrollUntilVisible(
        find.text('9,205 kJ'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('9,205 kJ'));
      expect(find.text('9,205 kJ'), findsOneWidget);

      // Sprint 2 library entries (Mis alimentos / Mis recetas)
      await _scrollAndTap(tester, find.text('Mis alimentos'));
      expect(find.text('Módulo Sprint 2'), findsOneWidget);
      await tester.tap(find.text('Entendido'));
      await tester.pumpAndSettle();

      // Toggle meal reminder switch
      await tester.scrollUntilVisible(
        find.text('Recordatorio de comidas'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byType(IronSwitch).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(IronSwitch).first);
      await tester.pumpAndSettle();
      expect(find.text('Desactivado'), findsOneWidget);

      // 1. Contact Support sheet
      await _scrollAndTap(tester, find.text('Contactar con soporte'));
      expect(find.text('soporte@ironapp.fit'), findsOneWidget);
      await tester.tap(find.byTooltip('Cerrar'));
      await tester.pumpAndSettle();

      // 2. Bug Report sheet
      await _scrollAndTap(tester, find.text('Informar de un problema'));
      expect(find.text('Categoría del problema'), findsOneWidget);
      await tester.tap(find.byTooltip('Cerrar'));
      await tester.pumpAndSettle();

      // 3. Suggest Improvement sheet
      await _scrollAndTap(tester, find.text('Sugerir una mejora'));
      expect(find.text('Tu idea en una frase *'), findsOneWidget);
      await tester.tap(find.byTooltip('Cerrar'));
      await tester.pumpAndSettle();

      // 4. FAQ Accordion sheet
      await _scrollAndTap(tester, find.text('Preguntas frecuentes'));
      await tester.tap(
        find.text('¿Si cambio de kg a lb pierdo mis registros?'),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Nunca. IRON guarda internamente'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Cerrar'));
      await tester.pumpAndSettle();

      // 5. Privacy & Terms sheet
      await _scrollAndTap(tester, find.text('Privacidad y términos'));
      expect(find.text('Política de privacidad'), findsOneWidget);
      await tester.ensureVisible(find.text('Entendido'));
      await tester.tap(find.text('Entendido'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    },
  );
}
