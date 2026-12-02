import 'package:flutter/material.dart';

/// Canonical IRON color palette derived 1:1 from `/docs/DESIGN_TOKENS.md`.
abstract final class IronColors {
  // Surfaces & Backgrounds
  static const Color stageBackdrop = Color(0xFFEAECE7);
  static const Color canvas = Color(0xFFF6F7F4);
  static const Color card = Color(0xFFFFFFFF);
  static const Color cardHover = Color(0xFFFAFBF8);
  static const Color hero = Color(0xFF141B17);
  static const Color heroSub = Color(0xFF222B26);
  static const Color heroElevated = Color(0xFF2E3A33);
  static const Color trackDark = Color(0xFF323D37);
  static const Color brandBlack = Color(0xFF000000);

  // Brand Accents & Tints
  static const Color accentLime = Color(0xFFD2F85E);
  static const Color accentLimeHover = Color(0xFFC6EE4C);
  static const Color accentOlive = Color(0xFF5D7A28);
  static const Color accentMuscleSecondary = Color(0xFF6A8A30);
  static const Color tintOlive = Color(0xFFEFF2E6);
  static const Color tintOliveHover = Color(0xFFE3E8D6);
  static const Color tintLavender = Color(0xFFF2EFF9);
  static const Color accentLavenderDark = Color(0xFF5C469C);

  // Typography, Borders & Dividers
  static const Color textPrimary = Color(0xFF141B17);
  static const Color textSecondary = Color(0xFF737A75);
  static const Color textSubtle = Color(0xFF8E9590);
  static const Color textDarkMuted = Color(0xFF9CA49F);
  static const Color borderCard = Color(0xFFECEEE9);
  static const Color borderCardHover = Color(0xFFDCE1D6);
  static const Color borderInput = Color(0xFFE6E9E1);
  static const Color dividerSubtle = Color(0xFFF1F3EE);
  static const Color sheetHandle = Color(0xFFCFD5C9);

  // Domain: Macros & Energy Balance
  static const Color macroProteinBar = Color(0xFFC8EE5B);
  static const Color macroProteinDot = Color(0xFF8FB533);
  static const Color macroCarbs = Color(0xFFA78BFA);
  static const Color macroFats = Color(0xFFE5A067);
  static const Color burnBasal = Color(0xFF526058);

  // Domain: Hydration (Water)
  static const Color waterBg = Color(0xFFEAF1F7);
  static const Color waterIconBg = Color(0xFFDCE8F2);
  static const Color waterTrackEmpty = Color(0xFFCBDCE9);
  static const Color waterAccent = Color(0xFF4A82A3);
  static const Color waterAccentHover = Color(0xFF3F7392);
  static const Color waterDark = Color(0xFF2D5F7D);
  static const Color waterMuted = Color(0xFF5A7B91);

  // Semantic States, Social & Activity Heatmap
  static const Color danger = Color(0xFFC93B3B);
  static const Color formError = Color(0xFFD64545);
  static const Color dangerBg = Color(0xFFFDF1F1);
  static const Color warningWarm = Color(0xFFD98A2B);
  static const Color tintWarm = Color(0xFFFDF2E9);
  static const Color successGreen = Color(0xFF4F9A3C);
  static const Color likeCoral = Color(0xFFE04F5F);
  static const Color likeBg = Color(0xFFFDEEEF);

  static const List<Color> activityHeatmap = <Color>[
    Color(0xFF222B26), // --hm-0
    Color(0xFF3B5122), // --hm-1
    Color(0xFF678F2A), // --hm-2
    Color(0xFF9FD63E), // --hm-3
    Color(0xFFD2F85E), // --hm-4
  ];

  // Translucent RGBA overlays
  static const Color focusRingLime = Color.fromRGBO(210, 248, 94, 0.45);
  static const Color focusRingWater = Color.fromRGBO(74, 130, 163, 0.18);
  static const Color scrimModal = Color.fromRGBO(20, 27, 23, 0.48);
  static const Color heroBorderSubtle = Color.fromRGBO(255, 255, 255, 0.08);
  static const Color heroTrackTranslucent = Color.fromRGBO(255, 255, 255, 0.14);

  // Additional UI tokens for B2 screens (100% faithful to /design/ prototypes)
  static const Color transparent = Color(0x00000000);
  static const Color dangerHover = Color(0xFFFADEDE);
  static const Color dangerBorder = Color(0xFFF5D0D0);
  static const Color borderChipOlive = Color(0xFFDCE3CE);
  static const Color trackLightEmpty = Color(0xFFE8ECE2);
  static const Color switchTrackOff = Color(0xFFDDE1D8);
  static const Color bodyChipText = Color(0xFF4A514C);
  static const Color darkFieldBg = Color(0xFF1A221E);
  static const Color darkFieldBorder = Color(0xFF34413A);
  static const Color darkBorderMuted = Color(0xFF36433C);
  static const Color darkSubtleText = Color(0xFF7F8883);
  static const Color chartGridLine = Color(0xFFEDF0E9);
  static const Color chartGoalLine = Color(0xFF9EA89D);
  static const Color chartTooltipLine = Color(0xFFC8D1C2);
  static const Color bmiUnderweight = Color(0xFF60A5FA);
  static const Color bmiOverweight = Color(0xFFE5A067);
  static const Color bmiObese = Color(0xFFF87171);
  static const Color googleBlue = Color(0xFF4285F4);
  static const Color googleGreen = Color(0xFF34A853);
  static const Color googleYellow = Color(0xFFFBBC05);
  static const Color googleRed = Color(0xFFEA4335);
  static const Color warningBgLight = Color(0xFFFFF8EC);
  static const Color warningBorderLight = Color(0xFFF3DEC0);
  static const Color heroLimeGlow = Color.fromRGBO(210, 248, 94, 0.14);
  static const Color heroLimeTintBg = Color.fromRGBO(210, 248, 94, 0.12);
  static const Color heroLimeTintBorder = Color.fromRGBO(210, 248, 94, 0.30);
  static const Color heroWhiteTint = Color.fromRGBO(255, 255, 255, 0.08);
  static const Color heroWhiteTintStrong = Color.fromRGBO(255, 255, 255, 0.12);
  static const Color heroWhiteBorder = Color.fromRGBO(255, 255, 255, 0.14);
  static const Color heroWhiteSubtle = Color.fromRGBO(255, 255, 255, 0.55);
  static const Color tabBarBg = Color.fromRGBO(255, 255, 255, 0.95);
  static const Color tabBarBorder = Color.fromRGBO(236, 238, 233, 0.90);
  static const Color accentLavender = Color(0xFF6B4FC4);
  static const Color borderCardExpanded = Color(0xFFD4DACB);
  static const Color heroOverGoalBg = Color.fromRGBO(229, 160, 103, 0.14);
  static const Color waterButtonSubBg = Color.fromRGBO(255, 255, 255, 0.56);
  static const Color waterButtonSubBorder = Color.fromRGBO(74, 130, 163, 0.28);
  static const Color waterChipBg = Color.fromRGBO(255, 255, 255, 0.65);
  static const Color waterChipBorder = Color.fromRGBO(74, 130, 163, 0.16);
  static const Color waterDivider = Color.fromRGBO(74, 130, 163, 0.14);
  static const Color waterPlaceholder = Color(0xFF8CA5B6);
  static const Color scannerScrim = Color.fromRGBO(20, 27, 23, 0.72);
  static const Color scannerReticleGlow = Color.fromRGBO(210, 248, 94, 0.28);
}

/// Canonical IRON typography tokens using offline-bundled `Inter` and `tabular-nums`.
abstract final class IronTypography {
  static const String fontFamily = 'Inter';

  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static const TextStyle displayHeroMetric = TextStyle(
    fontFamily: fontFamily,
    fontSize: 40,
    fontWeight: FontWeight.w800,
    height: 1.02,
    letterSpacing: -1.1,
    color: IronColors.card,
    fontFeatures: tabularFigures,
  );

  static const TextStyle screenTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.15,
    letterSpacing: -0.84,
    color: IronColors.textPrimary,
  );

  static const TextStyle authTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w800,
    height: 1.15,
    letterSpacing: -0.6,
    color: IronColors.textPrimary,
  );

  static const TextStyle heroCardTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.44,
    color: IronColors.card,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.36,
    color: IronColors.textPrimary,
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.22,
    letterSpacing: -0.24,
    color: IronColors.textPrimary,
  );

  static const TextStyle buttonPrimary = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.0,
    letterSpacing: -0.15,
    color: IronColors.hero,
  );

  static const TextStyle bodyInput = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: IronColors.textPrimary,
  );

  static const TextStyle bodySecondary = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.42,
    letterSpacing: -0.13,
    color: IronColors.textSecondary,
  );

  static const TextStyle labelCompact = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: IronColors.textPrimary,
    fontFeatures: tabularFigures,
  );

  static const TextStyle kickerUppercase = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 1.1,
    letterSpacing: 0.99,
    color: IronColors.textDarkMuted,
  );

  static const TextStyle tabBarLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10.5,
    fontWeight: FontWeight.w600,
    height: 1.1,
    color: IronColors.textSecondary,
  );
}

extension IronTabularTextStyle on TextStyle {
  /// Guarantees fixed-width tabular numerals (`font-variant-numeric: tabular-nums`).
  TextStyle get tabular => copyWith(fontFeatures: IronTypography.tabularFigures);
}

/// Canonical IRON border radii from `/docs/DESIGN_TOKENS.md`.
abstract final class IronRadii {
  static const double sheetTop = 30;
  static const double modal = 26;
  static const double hero = 24;
  static const double water = 22;
  static const double card = 20;
  static const double cardSmall = 18;
  static const double cta = 15;
  static const double input = 14;
  static const double subCard = 14;
  static const double iconBox = 12;
  static const double iconBoxSmall = 10;
  static const double checkbox = 5;
  static const double pill = 999;

  static const BorderRadius heroBorder = BorderRadius.all(Radius.circular(hero));
  static const BorderRadius cardBorder = BorderRadius.all(Radius.circular(card));
  static const BorderRadius inputBorder = BorderRadius.all(Radius.circular(input));
  static const BorderRadius ctaBorder = BorderRadius.all(Radius.circular(cta));
  static const BorderRadius pillBorder = BorderRadius.all(Radius.circular(pill));
  static const BorderRadius sheetTopBorder = BorderRadius.vertical(
    top: Radius.circular(sheetTop),
  );
}

/// Canonical IRON spacing & touch dimensions.
abstract final class IronSpacing {
  static const double xxs = 4;
  static const double xs = 6;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double screenHorizontal = 20;
  static const double heroPadding = 20;
  static const double cardPadding = 18;
  static const double sectionGap = 24;

  static const double ctaHeight = 50;
  static const double secondaryButtonHeight = 46;
  static const double inputHeight = 46;
  static const double brandPillHeight = 40;
}

/// Canonical IRON elevation shadows.
abstract final class IronShadows {
  static const List<BoxShadow> cardSubtle = <BoxShadow>[
    BoxShadow(
      color: Color.fromRGBO(20, 27, 23, 0.03),
      offset: Offset(0, 2),
      blurRadius: 10,
    ),
  ];

  static const List<BoxShadow> cardHover = <BoxShadow>[
    BoxShadow(
      color: Color.fromRGBO(20, 27, 23, 0.12),
      offset: Offset(0, 10),
      blurRadius: 24,
      spreadRadius: -10,
    ),
  ];

  static const List<BoxShadow> toastFloating = <BoxShadow>[
    BoxShadow(
      color: Color.fromRGBO(20, 27, 23, 0.28),
      offset: Offset(0, 12),
      blurRadius: 30,
    ),
  ];

  static const List<BoxShadow> centerModal = <BoxShadow>[
    BoxShadow(
      color: Color.fromRGBO(20, 27, 23, 0.30),
      offset: Offset(0, 22),
      blurRadius: 48,
    ),
  ];
}

/// Canonical IRON animation curves and durations.
abstract final class IronMotion {
  /// Signature IRON curve `cubic-bezier(0.22, 1, 0.36, 1)`.
  static const Cubic masterCurve = Cubic(0.22, 1.0, 0.36, 1.0);

  static const Duration tap = Duration(milliseconds: 140);
  static const Duration controlTransition = Duration(milliseconds: 180);
  static const Duration drawerExpand = Duration(milliseconds: 260);
  static const Duration sheetTransition = Duration(milliseconds: 280);
  static const Duration ringFill = Duration(milliseconds: 450);
  static const Duration toastAutoDismiss = Duration(milliseconds: 2400);
}
