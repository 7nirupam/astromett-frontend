import 'package:flutter/material.dart';
import '../../core/theme/astromett_colors.dart';

/// Official Astromett workspace background rendering `pastel_zodiac_dreamscape.png`
/// in Light Mode (`#FDF9F0` base) and a deep cosmic counterpart in Dark Mode.
class CosmicBackground extends StatelessWidget {
  const CosmicBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.astroColors;
    final isDark = context.isDarkMode;

    return ColoredBox(
      color: isDark ? c.scaffoldBg : c.backdropWarm,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: IgnorePointer(
              child: isDark
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Opacity(
                          opacity: 0.14,
                          child: Image.asset(
                            'assets/images/pastel_zodiac_dreamscape.png',
                            fit: BoxFit.cover,
                            alignment: Alignment.center,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                c.backdropWarm.withValues(alpha: 0.90),
                                c.backdropLavender.withValues(alpha: 0.85),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : Image.asset(
                      'assets/images/pastel_zodiac_dreamscape.png',
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                      errorBuilder: (_, _, _) => DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [c.backdropWarm, c.backdropLavender],
                          ),
                        ),
                      ),
                    ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
