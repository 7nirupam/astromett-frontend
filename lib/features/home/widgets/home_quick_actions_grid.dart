import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import 'home_tokens.dart';

/// Four-tile Quick Actions Grid (`Match`, `Astrologer`, `Horoscope`, `Shop`)
/// matching `astromett_home_dashboard.html`.
class HomeQuickActionsGrid extends StatelessWidget {
  const HomeQuickActionsGrid({
    super.key,
    required this.tokens,
    this.isMobile = true,
  });

  final HomeTokens tokens;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final actions = [
      (
        label: 'Match',
        icon: Icons.favorite_rounded,
        bg: tokens.romanticContainer,
        fg: tokens.onRomanticContainer,
        route: RoutePaths.discover,
      ),
      (
        label: 'Astrologer',
        icon: Icons.auto_awesome_outlined,
        bg: tokens.secondaryContainer,
        fg: tokens.onSecondaryContainer,
        route: RoutePaths.astrologers,
      ),
      (
        label: 'Horoscope',
        icon: Icons.brightness_4_outlined,
        bg: tokens.primaryContainer,
        fg: tokens.onPrimaryContainer,
        route: RoutePaths.dailyHoroscope,
      ),
      (
        label: 'Shop',
        icon: Icons.storefront_outlined,
        bg: tokens.softSurface,
        fg: tokens.primary,
        route: RoutePaths.shop,
      ),
    ];

    final gap = isMobile ? 8.0 : 12.0;

    return Row(
      children: [
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          Expanded(
            child: HomeSurfaceCard(
              tokens: tokens,
              radius: 20,
              hasShadow: false,
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 8 : 12,
                vertical: isMobile ? 12 : 14,
              ),
              onTap: () => context.go(actions[i].route),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: actions[i].bg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(actions[i].icon, size: 18, color: actions[i].fg),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    actions[i].label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: tokens.labelSm(tokens.onSurface),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
