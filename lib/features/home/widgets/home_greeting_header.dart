import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../models/user_profile.dart';
import '../../../shared/widgets/editorial_top_utility_bar.dart';
import 'home_tokens.dart';

/// Hero greeting strip matching `astromett_home_dashboard.html`:
/// Time-of-day greeting + user's Rashi/sign + `"Your cosmic day"` display title
/// paired with the gold Reward Tokens pill (and Wallet/Cart/Avatar utilities on
/// tablet and desktop viewports).
class HomeGreetingHeader extends StatelessWidget {
  const HomeGreetingHeader({
    super.key,
    required this.tokens,
    required this.user,
    required this.isMobile,
    required this.rewardPoints,
    required this.cashBalance,
    required this.cartCount,
    required this.unreadNotifications,
    this.avatarBytes,
    this.greetingHour,
  });

  final HomeTokens tokens;
  final UserProfile user;
  final bool isMobile;
  final int rewardPoints;
  final double cashBalance;
  final int cartCount;
  final int unreadNotifications;
  final Uint8List? avatarBytes;
  final int? greetingHour;

  String _timeGreeting() {
    final hour = greetingHour ?? DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _rashiLabel() {
    final rashi = user.birthDetails.rashi?.trim();
    if (rashi != null && rashi.isNotEmpty) {
      return rashi.toLowerCase().contains('rashi') ? rashi : '$rashi Rashi';
    }
    return user.zodiacSign;
  }

  @override
  Widget build(BuildContext context) {
    final firstName = user.fullName.trim().split(RegExp(r'\s+')).first;
    final greetingText = '${_timeGreeting()}, $firstName · ${_rashiLabel()}';

    final tokenPill = Material(
      color: tokens.rewardTokenContainer,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(RoutePaths.rewards),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.stars_rounded,
                size: 16,
                color: tokens.onRewardTokenContainer,
              ),
              const SizedBox(width: 6),
              Text(
                '$rewardPoints Tokens',
                style: tokens.labelMd(tokens.onRewardTokenContainer, true),
              ),
            ],
          ),
        ),
      ),
    );

    final greetingTitleColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(greetingText, style: tokens.bodySm(tokens.onSurfaceVariant)),
        const SizedBox(height: 2),
        Text('Your cosmic day', style: tokens.headlineLg(tokens.onSurface)),
      ],
    );

    if (isMobile) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: greetingTitleColumn),
          const SizedBox(width: 12),
          tokenPill,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: greetingTitleColumn),
        const SizedBox(width: 16),
        EditorialTopUtilityStrip(
          tokens: tokens,
          rewardPointsOverride: rewardPoints,
          cashBalanceOverride: cashBalance,
          cartCountOverride: cartCount,
          unreadNotificationsOverride: unreadNotifications,
          userInitialsOverride: user.initials,
          avatarBytesOverride: avatarBytes,
          userNameOverride: user.fullName,
          userSignOverride: _rashiLabel(),
        ),
      ],
    );
  }
}
