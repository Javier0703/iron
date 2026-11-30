import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:iron_mobile/core/theme/iron_tokens.dart';

export 'package:iron_mobile/core/theme/iron_tokens.dart';

/// Production `ThemeData` translating `/docs/DESIGN_TOKENS.md` into Flutter Material 3.
abstract final class IronTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: IronColors.hero,
      onPrimary: IronColors.accentLime,
      primaryContainer: IronColors.tintOlive,
      onPrimaryContainer: IronColors.textPrimary,
      secondary: IronColors.accentOlive,
      onSecondary: IronColors.card,
      secondaryContainer: IronColors.tintLavender,
      onSecondaryContainer: IronColors.textPrimary,
      error: IronColors.danger,
      onError: IronColors.card,
      errorContainer: IronColors.dangerBg,
      onErrorContainer: IronColors.danger,
      surface: IronColors.card,
      onSurface: IronColors.textPrimary,
      onSurfaceVariant: IronColors.textSecondary,
      outline: IronColors.borderCard,
      outlineVariant: IronColors.dividerSubtle,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: IronTypography.fontFamily,
      scaffoldBackgroundColor: IronColors.canvas,
      colorScheme: colorScheme,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      dividerColor: IronColors.dividerSubtle,
      appBarTheme: const AppBarTheme(
        backgroundColor: IronColors.canvas,
        foregroundColor: IronColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: IronTypography.sectionTitle,
      ),
      textTheme: const TextTheme(
        displayLarge: IronTypography.displayHeroMetric,
        headlineLarge: IronTypography.screenTitle,
        headlineMedium: IronTypography.authTitle,
        headlineSmall: IronTypography.heroCardTitle,
        titleLarge: IronTypography.sectionTitle,
        titleMedium: IronTypography.cardTitle,
        bodyLarge: IronTypography.bodyInput,
        bodyMedium: IronTypography.bodySecondary,
        labelLarge: IronTypography.buttonPrimary,
        labelMedium: IronTypography.labelCompact,
        labelSmall: IronTypography.kickerUppercase,
      ),
      cardTheme: const CardThemeData(
        color: IronColors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: IronRadii.cardBorder,
          side: BorderSide(color: IronColors.borderCard),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: IronColors.card,
        hintStyle: TextStyle(
          fontFamily: IronTypography.fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: IronColors.textSubtle,
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: IronRadii.inputBorder,
          borderSide: BorderSide(color: IronColors.borderInput),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: IronRadii.inputBorder,
          borderSide: BorderSide(color: IronColors.hero, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: IronRadii.inputBorder,
          borderSide: BorderSide(color: IronColors.formError),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: IronRadii.inputBorder,
          borderSide: BorderSide(color: IronColors.formError, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: IronColors.accentLime,
          foregroundColor: IronColors.hero,
          elevation: 0,
          minimumSize: const Size.fromHeight(IronSpacing.ctaHeight),
          shape: const RoundedRectangleBorder(borderRadius: IronRadii.ctaBorder),
          textStyle: IronTypography.buttonPrimary,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: IronColors.canvas,
        modalBarrierColor: IronColors.scrimModal,
        shape: RoundedRectangleBorder(borderRadius: IronRadii.sheetTopBorder),
        elevation: 0,
      ),
    );
  }
}
