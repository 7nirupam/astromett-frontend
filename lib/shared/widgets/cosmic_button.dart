import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/astromett_colors.dart';

enum CosmicButtonVariant { primary, gold, secondary, ghost, dangerOutline }

/// Stadium/pill action button matching Stitch light & dark component specs.
class CosmicButton extends StatelessWidget {
  const CosmicButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = CosmicButtonVariant.primary,
    this.isLoading = false,
    this.expand = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final CosmicButtonVariant variant;
  final bool isLoading;
  final bool expand;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.astroColors;
    final enabled = onPressed != null && !isLoading;

    final fgColor = switch (variant) {
      CosmicButtonVariant.primary => Colors.white,
      CosmicButtonVariant.gold =>
        context.isDarkMode ? const Color(0xFF1A1204) : Colors.white,
      CosmicButtonVariant.secondary => c.brandPrimary,
      CosmicButtonVariant.ghost => c.textSecondary,
      CosmicButtonVariant.dangerOutline => c.error,
    };

    final hPad = compact ? 14.0 : 18.0;
    final vPad = compact ? 9.0 : 12.0;

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox(
            width: 15,
            height: 15,
            child: CircularProgressIndicator(strokeWidth: 2, color: fgColor),
          )
        else if (icon != null)
          Icon(icon, size: compact ? 15 : 17, color: fgColor),
        if (isLoading || icon != null) const SizedBox(width: 7),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: compact ? 12.5 : 13.5,
              color: enabled ? fgColor : c.textMuted,
            ),
          ),
        ),
      ],
    );

    if (variant == CosmicButtonVariant.secondary ||
        variant == CosmicButtonVariant.dangerOutline) {
      final sideColor = variant == CosmicButtonVariant.dangerOutline
          ? c.error.withValues(alpha: 0.65)
          : c.borderSubtle;
      return SizedBox(
        width: expand ? double.infinity : null,
        child: OutlinedButton(
          onPressed: enabled ? onPressed : null,
          style: OutlinedButton.styleFrom(
            backgroundColor: c.surface,
            foregroundColor: fgColor,
            side: BorderSide(color: sideColor),
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
          ),
          child: content,
        ),
      );
    }

    if (variant == CosmicButtonVariant.ghost) {
      return SizedBox(
        width: expand ? double.infinity : null,
        child: TextButton(
          onPressed: enabled ? onPressed : null,
          style: TextButton.styleFrom(
            foregroundColor: c.textSecondary,
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: vPad),
          ),
          child: content,
        ),
      );
    }

    final bgColor = switch (variant) {
      CosmicButtonVariant.gold =>
        context.isDarkMode ? c.brandAccent : c.brandPrimary,
      _ => c.brandPrimary,
    };

    return SizedBox(
      width: expand ? double.infinity : null,
      child: FilledButton(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor: enabled ? bgColor : c.cardElevated,
          foregroundColor: fgColor,
          padding: EdgeInsets.symmetric(horizontal: hPad + 2, vertical: vPad),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          ),
        ),
        child: content,
      ),
    );
  }
}
