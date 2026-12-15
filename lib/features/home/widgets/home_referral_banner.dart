import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../rewards/providers/rewards_provider.dart';
import 'home_tokens.dart';

/// Referral & Reward Reminder Banner matching `astromett_home_dashboard.html`
/// using the warm gold Reward Token surface (`#FEF3C7` / `#825500` in Light).
class HomeReferralBanner extends StatelessWidget {
  const HomeReferralBanner({
    super.key,
    required this.tokens,
    required this.rewards,
  });

  final HomeTokens tokens;
  final RewardsState rewards;

  @override
  Widget build(BuildContext context) {
    final activeCampaign = rewards.campaigns.isNotEmpty
        ? rewards.campaigns.first
        : null;
    final title = activeCampaign?.title ?? 'Invite friends, earn reward tokens';
    final subtitle =
        activeCampaign?.subtitle ??
        'Redeemable as discounts on eligible orders & sessions.';

    return HomeSurfaceCard(
      tokens: tokens,
      radius: 24,
      padding: const EdgeInsets.all(16),
      hasShadow: false,
      backgroundColor: tokens.rewardTokenContainer,
      onTap: () => context.go(RoutePaths.rewards),
      child: Row(
        children: [
          Icon(
            Icons.card_giftcard_outlined,
            size: 24,
            color: tokens.onRewardTokenContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: tokens.titleMd(tokens.onRewardTokenContainer)),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: tokens.bodySm(tokens.onRewardTokenContainer),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: tokens.onRewardTokenContainer,
          ),
        ],
      ),
    );
  }
}
