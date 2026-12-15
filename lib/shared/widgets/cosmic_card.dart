import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/astromett_colors.dart';

/// Frosted translucent workspace card (`rgba(255,255,255,0.86)` with subtle blur
/// and 1px `#E9E4DC` border) matching `astromett_design_system.md`.
class CosmicCard extends StatelessWidget {
  const CosmicCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
    this.highlightGold = false,
    this.glass = true,
    this.warm = false,
    this.selected = false,
    this.lavender = false,
    this.elevated = false,
    this.radius = AppSpacing.radiusMd,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool highlightGold;
  final bool glass;
  final bool warm;
  final bool selected;
  final bool lavender;
  final bool elevated;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = context.astroColors;
    final isDark = context.isDarkMode;
    final borderRadius = BorderRadius.circular(radius);

    final isHighlighted = highlightGold || selected;
    final fillColor = warm
        ? c.warmSurface
        : lavender
        ? c.cardElevated
        : glass
        ? c.card.withValues(alpha: isDark ? 0.90 : 0.86)
        : c.card;

    final borderColor = warm
        ? c.warmBorder
        : isHighlighted
        ? c.borderHighlight
        : c.borderSubtle;

    final inner = Material(
      color: fillColor,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: BorderSide(color: borderColor, width: isHighlighted ? 1.5 : 1.0),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(
              onTap: onTap,
              borderRadius: borderRadius,
              child: Padding(padding: padding, child: child),
            ),
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: elevated && !isDark
            ? [
                BoxShadow(
                  color: c.brandPrimary.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: glass && !warm && !lavender
          ? ClipRRect(
              borderRadius: borderRadius,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: inner,
              ),
            )
          : inner,
    );
  }
}
