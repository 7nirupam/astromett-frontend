import 'package:flutter/material.dart';
import '../../core/theme/astromett_colors.dart';

/// Unified Astromett Editorial design tokens derived strictly from
/// `astromett_design_system.md` and the Google Stitch Unified Superapp exports,
/// paired with a cohesive Dark Mode counterpart.
@immutable
class EditorialTokens {
  const EditorialTokens({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.softSurface,
    required this.surfaceContainer,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.romanticAccent,
    required this.romanticContainer,
    required this.onRomanticContainer,
    required this.rewardTokenContainer,
    required this.onRewardTokenContainer,
    required this.error,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outlineVariant,
    required this.ambientShadow,
    required this.logoCircleBg,
  });

  final bool isDark;
  final Color background;
  final Color surface;
  final Color softSurface;
  final Color surfaceContainer;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color romanticAccent;
  final Color romanticContainer;
  final Color onRomanticContainer;
  final Color rewardTokenContainer;
  final Color onRewardTokenContainer;
  final Color error;
  final Color errorContainer;
  final Color onErrorContainer;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outlineVariant;
  final Color ambientShadow;
  final Color logoCircleBg;

  static const String displayFont = 'Playfair Display';
  static const List<String> displayFallback = ['Georgia', 'Noto Serif', 'serif'];

  static const String uiFont = 'Alata';
  static const List<String> uiFallback = ['Raleway', 'Inter', 'sans-serif'];

  static const String monoFont = 'Red Hat Mono';
  static const List<String> monoFallback = ['Consolas', 'monospace'];

  static const EditorialTokens light = EditorialTokens(
    isDark: false,
    background: Color(0xFFFAF8FD),
    surface: Color(0xFFFFFFFF),
    softSurface: Color(0xFFF5F3F8),
    surfaceContainer: Color(0xFFEDE8F5),
    primary: Color(0xFF33095D),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFEFE7F8),
    onPrimaryContainer: Color(0xFF33095D),
    secondary: Color(0xFF724AA4),
    secondaryContainer: Color(0xFFF1E8FA),
    onSecondaryContainer: Color(0xFF421773),
    romanticAccent: Color(0xFFF4A5AE),
    romanticContainer: Color(0xFFFFF0F2),
    onRomanticContainer: Color(0xFF6F353D),
    rewardTokenContainer: Color(0xFFFEF3C7),
    onRewardTokenContainer: Color(0xFF825500),
    error: Color(0xFFBA1A1A),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    onSurface: Color(0xFF1D1A20),
    onSurfaceVariant: Color(0xFF5C5463),
    outlineVariant: Color(0xFFE2DAE9),
    ambientShadow: Color(0x0D33095D),
    logoCircleBg: Color(0xFF1D1A20),
  );

  static const EditorialTokens dark = EditorialTokens(
    isDark: true,
    background: Color(0xFF14111D),
    surface: Color(0xFF211C2E),
    softSurface: Color(0xFF2B243D),
    surfaceContainer: Color(0xFF2B243D),
    primary: Color(0xFFC3B0FA),
    onPrimary: Color(0xFF190A33),
    primaryContainer: Color(0xFF2E234A),
    onPrimaryContainer: Color(0xFFEAE1FF),
    secondary: Color(0xFFB59CF7),
    secondaryContainer: Color(0xFF2B243D),
    onSecondaryContainer: Color(0xFFE5DCF9),
    romanticAccent: Color(0xFFF4A5AE),
    romanticContainer: Color(0xFF3A2029),
    onRomanticContainer: Color(0xFFF4A5AE),
    rewardTokenContainer: Color(0xFF2E2618),
    onRewardTokenContainer: Color(0xFFF2E7CF),
    error: Color(0xFFFFB4AB),
    errorContainer: Color(0xFF4E1B20),
    onErrorContainer: Color(0xFFFFDAD6),
    onSurface: Color(0xFFF4F1FA),
    onSurfaceVariant: Color(0xFFC5BFD4),
    outlineVariant: Color(0xFF342D47),
    ambientShadow: Colors.transparent,
    logoCircleBg: Color(0xFF000000),
  );

  static EditorialTokens of(BuildContext context) =>
      context.isDarkMode ? dark : light;

  TextStyle headlineLg([Color? color]) => TextStyle(
    fontFamily: displayFont,
    fontFamilyFallback: displayFallback,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 34 / 28,
    letterSpacing: -0.25,
    color: color ?? onSurface,
  );

  TextStyle headlineMd([Color? color]) => TextStyle(
    fontFamily: displayFont,
    fontFamilyFallback: displayFallback,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 28 / 22,
    letterSpacing: 0,
    color: color ?? onSurface,
  );

  TextStyle headlineSm([Color? color]) => TextStyle(
    fontFamily: displayFont,
    fontFamilyFallback: displayFallback,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 24 / 18,
    letterSpacing: 0,
    color: color ?? onSurface,
  );

  TextStyle titleMd([Color? color]) => TextStyle(
    fontFamily: uiFont,
    fontFamilyFallback: uiFallback,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 22 / 16,
    color: color ?? onSurface,
  );

  TextStyle bodyLg([Color? color]) => TextStyle(
    fontFamily: uiFont,
    fontFamilyFallback: uiFallback,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 22 / 15,
    color: color ?? onSurface,
  );

  TextStyle bodyMd([Color? color]) => TextStyle(
    fontFamily: uiFont,
    fontFamilyFallback: uiFallback,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
    color: color ?? onSurfaceVariant,
  );

  TextStyle bodySm([Color? color]) => TextStyle(
    fontFamily: uiFont,
    fontFamilyFallback: uiFallback,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
    letterSpacing: 0.1,
    color: color ?? onSurfaceVariant,
  );

  TextStyle labelLg([Color? color, bool tabular = false]) => TextStyle(
    fontFamily: uiFont,
    fontFamilyFallback: uiFallback,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 18 / 14,
    letterSpacing: 0.1,
    fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    color: color ?? onSurface,
  );

  TextStyle labelMd([Color? color, bool tabular = false]) => TextStyle(
    fontFamily: uiFont,
    fontFamilyFallback: uiFallback,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
    letterSpacing: 0.2,
    fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    color: color ?? onSurface,
  );

  TextStyle labelSm([Color? color, bool tabular = false]) => TextStyle(
    fontFamily: uiFont,
    fontFamilyFallback: uiFallback,
    fontSize: 11,
    fontWeight: FontWeight.w400,
    height: 14 / 11,
    letterSpacing: 0.2,
    fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    color: color ?? onSurface,
  );

  TextStyle monoMd([Color? color]) => TextStyle(
    fontFamily: monoFont,
    fontFamilyFallback: monoFallback,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 18 / 13,
    letterSpacing: 0.3,
    fontFeatures: const [FontFeature.tabularFigures()],
    color: color ?? onSurface,
  );
}

/// Editorial surface container matching Stitch `rounded-xl` cards with hairline
/// `#E2DAE9` borders, subtle ambient shadow, and calm 120ms hover transitions.
class EditorialSurfaceCard extends StatelessWidget {
  const EditorialSurfaceCard({
    super.key,
    required this.tokens,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
    this.backgroundColor,
    this.borderColor,
    this.hasShadow = true,
  });

  final EditorialTokens tokens;
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? backgroundColor;
  final Color? borderColor;
  final bool hasShadow;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: hasShadow && !tokens.isDark
            ? [
                BoxShadow(
                  color: tokens.ambientShadow,
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Material(
        color: backgroundColor ?? tokens.surface,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(color: borderColor ?? tokens.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : InkWell(
                onTap: onTap,
                hoverColor: tokens.softSurface,
                highlightColor: tokens.softSurface,
                borderRadius: borderRadius,
                child: Padding(padding: padding, child: child),
              ),
      ),
    );
  }
}

typedef HomeTokens = EditorialTokens;
typedef HomeSurfaceCard = EditorialSurfaceCard;
