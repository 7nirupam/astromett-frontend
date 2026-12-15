import 'package:flutter/material.dart';
import '../../core/theme/astromett_colors.dart';

/// User avatar with optional verified accent ring and privacy-aware online dot.
class CosmicAvatar extends StatelessWidget {
  const CosmicAvatar({
    super.key,
    required this.initials,
    this.radius = 24,
    this.seedColor = 0xFF5F259F,
    this.isVerified = false,
    this.showOnline = false,
  });

  final String initials;
  final double radius;
  final int seedColor;
  final bool isVerified;
  final bool showOnline;

  @override
  Widget build(BuildContext context) {
    final c = context.astroColors;
    final foregroundColor = seedColor == 0xFF5F259F || context.isDarkMode
        ? c.brandPrimary
        : Color(seedColor);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: radius * 2,
          height: radius * 2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: c.cardElevated,
            border: Border.all(
              color: isVerified ? c.brandPrimary : c.borderHighlight,
              width: isVerified ? 1.4 : 1.0,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            initials,
            style: TextStyle(
              fontSize: radius * 0.68,
              fontWeight: FontWeight.w600,
              color: foregroundColor,
            ),
          ),
        ),
        if (showOnline)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: radius * 0.52,
              height: radius * 0.52,
              decoration: BoxDecoration(
                color: c.success,
                shape: BoxShape.circle,
                border: Border.all(color: c.card, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}
