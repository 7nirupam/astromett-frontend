import 'package:flutter/material.dart';
import 'astromett_colors.dart';

/// Typography scale extracted directly from `astromett_design_system.md`:
/// - Playfair Display for editorial display / H1 / H2 / detail headings
/// - Raleway for body, labels, navigation, and actions
/// - Red Hat Mono with tabular-nums for scores, currency amounts, and IDs
class AppTypography {
  AppTypography._();

  static const String _displayFont = 'Playfair Display';
  static const List<String> _displayFallback = [
    'Georgia',
    'Noto Serif',
    'serif',
  ];

  static const String _bodyFont = 'Raleway';
  static const List<String> _bodyFallback = ['Inter', 'Segoe UI', 'sans-serif'];

  static const String _monoFont = 'Red Hat Mono';
  static const List<String> _monoFallback = ['Consolas', 'monospace'];

  static TextTheme textThemeFor(AstromettColors c) => TextTheme(
    displaySmall: TextStyle(
      fontFamily: _displayFont,
      fontFamilyFallback: _displayFallback,
      fontSize: 32,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.25,
      height: 1.25,
      color: c.textPrimary,
    ),
    headlineMedium: TextStyle(
      fontFamily: _displayFont,
      fontFamilyFallback: _displayFallback,
      fontSize: 28,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      height: 1.25,
      color: c.textPrimary,
    ),
    headlineSmall: TextStyle(
      fontFamily: _displayFont,
      fontFamilyFallback: _displayFallback,
      fontSize: 24,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.33,
      color: c.textPrimary,
    ),
    titleLarge: TextStyle(
      fontFamily: _bodyFont,
      fontFamilyFallback: _bodyFallback,
      fontSize: 20,
      fontWeight: FontWeight.w600,
      height: 1.4,
      color: c.textPrimary,
    ),
    titleMedium: TextStyle(
      fontFamily: _bodyFont,
      fontFamilyFallback: _bodyFallback,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.4,
      color: c.textPrimary,
    ),
    titleSmall: TextStyle(
      fontFamily: _bodyFont,
      fontFamilyFallback: _bodyFallback,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.42,
      color: c.textPrimary,
    ),
    bodyLarge: TextStyle(
      fontFamily: _bodyFont,
      fontFamilyFallback: _bodyFallback,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.5,
      color: c.textPrimary,
    ),
    bodyMedium: TextStyle(
      fontFamily: _bodyFont,
      fontFamilyFallback: _bodyFallback,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.43,
      color: c.textSecondary,
    ),
    bodySmall: TextStyle(
      fontFamily: _bodyFont,
      fontFamilyFallback: _bodyFallback,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.35,
      color: c.textMuted,
    ),
    labelLarge: TextStyle(
      fontFamily: _bodyFont,
      fontFamilyFallback: _bodyFallback,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      color: c.textPrimary,
    ),
    labelMedium: TextStyle(
      fontFamily: _bodyFont,
      fontFamilyFallback: _bodyFallback,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
      color: c.textSecondary,
    ),
    labelSmall: TextStyle(
      fontFamily: _bodyFont,
      fontFamilyFallback: _bodyFallback,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
      color: c.textMuted,
    ),
  );

  /// Playfair Display editorial quote style.
  static TextStyle editorialQuote(AstromettColors c, {double fontSize = 22}) {
    return TextStyle(
      fontFamily: _displayFont,
      fontFamilyFallback: _displayFallback,
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      height: 1.32,
      color: c.textPrimary,
    );
  }

  /// Red Hat Mono tabular style for percentages, Guna scores, currency, and IDs.
  static TextStyle mono(
    AstromettColors c, {
    double fontSize = 14,
    Color? color,
    FontWeight fontWeight = FontWeight.w500,
  }) {
    return TextStyle(
      fontFamily: _monoFont,
      fontFamilyFallback: _monoFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: 1.35,
      fontFeatures: const [FontFeature.tabularFigures()],
      color: color ?? c.textPrimary,
    );
  }

  /// 12px/16px Red Hat Mono helper matching Stitch `mono-sm`.
  static TextStyle monoSm(
    AstromettColors c, {
    Color? color,
    FontWeight fontWeight = FontWeight.w500,
  }) => mono(c, fontSize: 12, color: color, fontWeight: fontWeight);
}
