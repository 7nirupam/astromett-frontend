import 'package:flutter/material.dart';
import '../../core/theme/astromett_colors.dart';

/// Centralized official Astromett brand mark selector.
///
/// Uses the exact supplied official logo assets without altering artwork:
/// - Light surfaces receive the white-background asset (`#FDFDFD`), avoiding
///   a harsh black square on white navigation bars.
/// - Dark surfaces receive the black-background asset (`#000000`), avoiding
///   an unwanted white rectangle on dark navigation surfaces.
class AstromettLogo extends StatelessWidget {
  const AstromettLogo({super.key, this.size = 36});

  static const String lightAssetPath = 'assets/images/astromett_logo_light.jpg';
  static const String darkAssetPath = 'assets/images/astromett_logo_dark.jpg';

  final double size;

  /// Resolves the appropriate official asset path for the active theme.
  static String assetForBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? darkAssetPath : lightAssetPath;

  @override
  Widget build(BuildContext context) {
    final brightness = context.isDarkMode
        ? Brightness.dark
        : Brightness.light;
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        assetForBrightness(brightness),
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        semanticLabel: 'Astromett logo',
      ),
    );
  }
}

/// Alias preserved for any external callers referencing the previous name.
typedef AstromettLogoMark = AstromettLogo;
