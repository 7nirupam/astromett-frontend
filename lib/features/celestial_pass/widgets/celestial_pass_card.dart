import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../providers/celestial_pass_provider.dart';
import 'celestial_pass_sheet.dart';

/// Promo card matching the Celestial Pass section in
/// `astromett_horoscope_celestial_pass.html` with honest backend-pending state.
class CelestialPassCard extends ConsumerWidget {
  const CelestialPassCard({super.key, required this.tokens});

  final EditorialTokens tokens;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pass = ref.watch(celestialPassProvider);
    final bgColor = tokens.isDark ? tokens.primaryContainer : tokens.primary;
    final fgColor = tokens.isDark ? tokens.onPrimaryContainer : tokens.onPrimary;
    final mutedFgColor = tokens.isDark
        ? tokens.onSurfaceVariant
        : tokens.primaryContainer;
    final pillBg = tokens.isDark ? tokens.softSurface : tokens.secondary;

    return EditorialSurfaceCard(
      tokens: tokens,
      radius: 24,
      backgroundColor: bgColor,
      borderColor: tokens.isDark ? tokens.outlineVariant : tokens.primary,
      hasShadow: !tokens.isDark,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: pillBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text('Celestial Pass', style: tokens.labelMd(fgColor)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    pass.isActive ? 'Active' : pass.priceDisplay,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.labelMd(mutedFgColor, true),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Deepen your cosmic insights', style: tokens.headlineMd(fgColor)),
          const SizedBox(height: 10),
          for (final benefit in pass.benefits)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 16,
                    color: mutedFgColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(benefit, style: tokens.bodySm(mutedFgColor)),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => showCelestialPassSheet(context),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
              backgroundColor: tokens.surface,
              foregroundColor: tokens.isDark ? tokens.onSurface : tokens.primary,
              elevation: 0,
              shape: const StadiumBorder(),
            ),
            child: const Text('Explore Celestial Pass'),
          ),
        ],
      ),
    );
  }
}
