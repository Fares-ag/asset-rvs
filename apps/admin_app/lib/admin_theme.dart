import 'package:flutter/material.dart';

/// Admin app theme: neutral dark shell + light content surfaces.
/// Use spacing/padding constants for consistency.
class AdminTheme {
  AdminTheme._();

  // ─── Shell: neutral dark (slate) ─────────────────────────────────────────
  static const Color background = Color(0xFF1A1D23);
  static const Color card = Color(0xFF252830);
  static const Color cardElevated = Color(0xFF2E323C);
  static const Color sidebar = Color(0xFF1E2128);

  static const Color textPrimary = Color(0xFFF0F1F3);
  static const Color textSecondary = Color(0xFFA8ACB4);
  static const Color textMuted = Color(0xFF6B7280);

  // ─── Accents (harmonious palette: blue primary, teal/slate secondary) ───
  static const Color accent = Color(0xFF2563EB);           // primary blue
  static const Color accentLight = Color(0xFF3B82F6);    // hover/light
  static const Color operationalGreen = Color(0xFF059669); // success, tagged
  static const Color maintenanceAmber = Color(0xFFD97706); // warning, written-off action
  static const Color liveRed = Color(0xFFDC2626);        // danger, delete
  static const Color liveIndicatorGreen = Color(0xFF059669);
  static const Color chartTeal = Color(0xFF0D9488);
  static const Color chartPurple = Color(0xFF7C3AED);
  static const Color chartBlue = Color(0xFF2563EB);
  static const Color chartAmber = Color(0xFFD97706);

  // ─── Light content surfaces ─────────────────────────────────────────────
  static const Color surfaceLight = Color(0xFFF1F5F9);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color textOnLight = Color(0xFF0F172A);
  static const Color textOnLightSecondary = Color(0xFF64748B);

  // ─── Spacing & layout ───────────────────────────────────────────────────
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 16;
  static const double spaceLg = 24;
  static const double spaceXl = 32;
  static const double pagePaddingH = 28;
  static const double pagePaddingV = 24;
  static const double topBarPaddingV = 20;
  static const double topBarPaddingH = 28;
  static const double cardPadding = 20;
  static const double sectionGap = 24;

  // ─── Radii ──────────────────────────────────────────────────────────────
  static const double radiusLg = 16;
  static const double radiusMd = 12;
  static const double radiusSm = 8;

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.06),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];
}
