import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/astromett_colors.dart';

class ZodiacChip extends StatelessWidget {
  const ZodiacChip({
    super.key,
    required this.sign,
    this.nakshatra,
    this.compact = false,
  });

  final String sign;
  final String? nakshatra;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.astroColors;
    final symbol = AppConstants.zodiacSymbols[sign] ?? '✦';
    final text = nakshatra != null && !compact
        ? '$symbol $sign · $nakshatra'
        : '$symbol $sign';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: c.cardElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: c.borderHighlight),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: compact ? 11 : 12,
          fontWeight: FontWeight.w600,
          color: c.brandPrimary,
        ),
      ),
    );
  }
}
