import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../astrology/models/astrology_models.dart';
import 'home_tokens.dart';

/// Daily Cosmic Energy preview card matching `astromett_home_dashboard.html`.
///
/// Displays live transit insights when `horoscope != null` and shows a calm,
/// factual empty-state message when the live ephemeris feed is not yet loaded.
class DailyCosmicEnergyCard extends StatelessWidget {
  const DailyCosmicEnergyCard({
    super.key,
    required this.tokens,
    this.horoscope,
  });

  final HomeTokens tokens;
  final DailyHoroscope? horoscope;

  @override
  Widget build(BuildContext context) {
    final badgeLabel = horoscope != null
        ? 'Lucky: ${horoscope!.luckyWindow ?? horoscope!.luckyColor}'
        : 'Live sync ready';
    final insightBody = horoscope != null
        ? horoscope!.loveInsight
        : 'Your daily transit guidance will appear once live ephemeris data syncs for your chart.';

    return HomeSurfaceCard(
      tokens: tokens,
      radius: 24,
      padding: const EdgeInsets.all(16),
      onTap: () => context.go(RoutePaths.dailyHoroscope),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.nights_stay_outlined,
                size: 20,
                color: tokens.secondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Daily Cosmic Energy',
                  style: tokens.headlineSm(tokens.onSurface),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: tokens.secondaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badgeLabel,
                  style: tokens.labelMd(tokens.secondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(insightBody, style: tokens.bodyMd(tokens.onSurfaceVariant)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: tokens.outlineVariant)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Read full transit insight',
                  style: tokens.labelMd(tokens.primary),
                ),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: tokens.primary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
