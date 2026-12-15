import 'package:flutter/material.dart';

/// Semantic theme tokens extracted directly from `astromett_design_system.md`
/// and Stitch HTML exports, with a cohesive corresponding Dark Mode palette.
@immutable
class AstromettColors extends ThemeExtension<AstromettColors> {
  const AstromettColors({
    required this.scaffoldBg,
    required this.surface,
    required this.card,
    required this.cardElevated,
    required this.brandPrimary,
    required this.brandSecondary,
    required this.brandAccent,
    required this.brandAccentSoft,
    required this.roseAccent,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.borderSubtle,
    required this.borderHighlight,
    required this.cardShadow,
    required this.bubbleMe,
    required this.bubbleMeText,
    required this.bubblePeer,
    required this.bubblePeerText,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.skeletonBase,
    required this.skeletonHighlight,
    required this.warmSurface,
    required this.warmBorder,
    required this.warmText,
    required this.backdropWarm,
    required this.backdropLavender,
  });

  final Color scaffoldBg;
  final Color surface;
  final Color card;
  final Color cardElevated;
  final Color brandPrimary;
  final Color brandSecondary;
  final Color brandAccent;
  final Color brandAccentSoft;
  final Color roseAccent;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color borderSubtle;
  final Color borderHighlight;
  final Color cardShadow;
  final Color bubbleMe;
  final Color bubbleMeText;
  final Color bubblePeer;
  final Color bubblePeerText;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  final Color skeletonBase;
  final Color skeletonHighlight;
  final Color warmSurface;
  final Color warmBorder;
  final Color warmText;
  final Color backdropWarm;
  final Color backdropLavender;

  static const AstromettColors light = AstromettColors(
    scaffoldBg: Color(0xFFFAF9F6),
    surface: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    cardElevated: Color(0xFFF5F1FC),
    brandPrimary: Color(0xFF6D4CC3),
    brandSecondary: Color(0xFF4B328C),
    brandAccent: Color(0xFFB99A62),
    brandAccentSoft: Color(0xFF6D4CC3),
    roseAccent: Color(0xFFC75294),
    textPrimary: Color(0xFF292722),
    textSecondary: Color(0xFF5C5750),
    textMuted: Color(0xFF5C5750),
    borderSubtle: Color(0xFFE9E4DC),
    borderHighlight: Color(0xFF6D4CC3),
    cardShadow: Color(0x146D4CC3),
    bubbleMe: Color(0xFF6D4CC3),
    bubbleMeText: Color(0xFFFFFFFF),
    bubblePeer: Color(0xFFFFFFFF),
    bubblePeerText: Color(0xFF292722),
    success: Color(0xFF1F6E4A),
    warning: Color(0xFFB99A62),
    error: Color(0xFFA8322B),
    info: Color(0xFF4B328C),
    skeletonBase: Color(0xFFF5F1FC),
    skeletonHighlight: Color(0xFFFAF9F6),
    warmSurface: Color(0xFFF2E7CF),
    warmBorder: Color(0xFFEAE2D6),
    warmText: Color(0xFF292722),
    backdropWarm: Color(0xFFFDF9F0),
    backdropLavender: Color(0xFFEEE8FA),
  );

  static const AstromettColors dark = AstromettColors(
    scaffoldBg: Color(0xFF14111D),
    surface: Color(0xFF1B1726),
    card: Color(0xFF211C2E),
    cardElevated: Color(0xFF2B243D),
    brandPrimary: Color(0xFF9D82F0),
    brandSecondary: Color(0xFFC3B0FA),
    brandAccent: Color(0xFFD8BC82),
    brandAccentSoft: Color(0xFFC3B0FA),
    roseAccent: Color(0xFFE383B6),
    textPrimary: Color(0xFFF4F1FA),
    textSecondary: Color(0xFFC5BFD4),
    textMuted: Color(0xFF9992AA),
    borderSubtle: Color(0xFF342D47),
    borderHighlight: Color(0xFF9D82F0),
    cardShadow: Color(0x00000000),
    bubbleMe: Color(0xFF6D4CC3),
    bubbleMeText: Color(0xFFFFFFFF),
    bubblePeer: Color(0xFF2B243D),
    bubblePeerText: Color(0xFFF4F1FA),
    success: Color(0xFF47C48E),
    warning: Color(0xFFD8BC82),
    error: Color(0xFFF0736B),
    info: Color(0xFF9D82F0),
    skeletonBase: Color(0xFF282238),
    skeletonHighlight: Color(0xFF342D47),
    warmSurface: Color(0xFF2E2618),
    warmBorder: Color(0xFF4A3D24),
    warmText: Color(0xFFF2E7CF),
    backdropWarm: Color(0xFF161221),
    backdropLavender: Color(0xFF241B3B),
  );

  @override
  AstromettColors copyWith({
    Color? scaffoldBg,
    Color? surface,
    Color? card,
    Color? cardElevated,
    Color? brandPrimary,
    Color? brandSecondary,
    Color? brandAccent,
    Color? brandAccentSoft,
    Color? roseAccent,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? borderSubtle,
    Color? borderHighlight,
    Color? cardShadow,
    Color? bubbleMe,
    Color? bubbleMeText,
    Color? bubblePeer,
    Color? bubblePeerText,
    Color? success,
    Color? warning,
    Color? error,
    Color? info,
    Color? skeletonBase,
    Color? skeletonHighlight,
    Color? warmSurface,
    Color? warmBorder,
    Color? warmText,
    Color? backdropWarm,
    Color? backdropLavender,
  }) {
    return AstromettColors(
      scaffoldBg: scaffoldBg ?? this.scaffoldBg,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      cardElevated: cardElevated ?? this.cardElevated,
      brandPrimary: brandPrimary ?? this.brandPrimary,
      brandSecondary: brandSecondary ?? this.brandSecondary,
      brandAccent: brandAccent ?? this.brandAccent,
      brandAccentSoft: brandAccentSoft ?? this.brandAccentSoft,
      roseAccent: roseAccent ?? this.roseAccent,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderHighlight: borderHighlight ?? this.borderHighlight,
      cardShadow: cardShadow ?? this.cardShadow,
      bubbleMe: bubbleMe ?? this.bubbleMe,
      bubbleMeText: bubbleMeText ?? this.bubbleMeText,
      bubblePeer: bubblePeer ?? this.bubblePeer,
      bubblePeerText: bubblePeerText ?? this.bubblePeerText,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      info: info ?? this.info,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
      warmSurface: warmSurface ?? this.warmSurface,
      warmBorder: warmBorder ?? this.warmBorder,
      warmText: warmText ?? this.warmText,
      backdropWarm: backdropWarm ?? this.backdropWarm,
      backdropLavender: backdropLavender ?? this.backdropLavender,
    );
  }

  @override
  AstromettColors lerp(ThemeExtension<AstromettColors>? other, double t) {
    if (other is! AstromettColors) return this;
    return AstromettColors(
      scaffoldBg: Color.lerp(scaffoldBg, other.scaffoldBg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardElevated: Color.lerp(cardElevated, other.cardElevated, t)!,
      brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t)!,
      brandSecondary: Color.lerp(brandSecondary, other.brandSecondary, t)!,
      brandAccent: Color.lerp(brandAccent, other.brandAccent, t)!,
      brandAccentSoft: Color.lerp(brandAccentSoft, other.brandAccentSoft, t)!,
      roseAccent: Color.lerp(roseAccent, other.roseAccent, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderHighlight: Color.lerp(borderHighlight, other.borderHighlight, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      bubbleMe: Color.lerp(bubbleMe, other.bubbleMe, t)!,
      bubbleMeText: Color.lerp(bubbleMeText, other.bubbleMeText, t)!,
      bubblePeer: Color.lerp(bubblePeer, other.bubblePeer, t)!,
      bubblePeerText: Color.lerp(bubblePeerText, other.bubblePeerText, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      info: Color.lerp(info, other.info, t)!,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
      skeletonHighlight: Color.lerp(
        skeletonHighlight,
        other.skeletonHighlight,
        t,
      )!,
      warmSurface: Color.lerp(warmSurface, other.warmSurface, t)!,
      warmBorder: Color.lerp(warmBorder, other.warmBorder, t)!,
      warmText: Color.lerp(warmText, other.warmText, t)!,
      backdropWarm: Color.lerp(backdropWarm, other.backdropWarm, t)!,
      backdropLavender: Color.lerp(
        backdropLavender,
        other.backdropLavender,
        t,
      )!,
    );
  }
}

extension AstromettThemeContext on BuildContext {
  AstromettColors get astroColors =>
      Theme.of(this).extension<AstromettColors>() ?? AstromettColors.light;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
