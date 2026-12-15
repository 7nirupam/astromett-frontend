import 'package:flutter/material.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/editorial_tokens.dart';

/// Divided Account Shortcuts card faithfully matching
/// `astromett_profile_settings.html`: Wallet & Transactions, Refer & Earn Tokens,
/// and Order History & Tracking driven strictly by live provider values.
class ProfileShortcutsCard extends StatelessWidget {
  const ProfileShortcutsCard({
    super.key,
    required this.tokens,
    required this.cashBalance,
    required this.rewardPoints,
    required this.ordersCount,
    required this.onWalletTap,
    required this.onRewardsTap,
    required this.onOrdersTap,
  });

  final EditorialTokens tokens;
  final double cashBalance;
  final int rewardPoints;
  final int ordersCount;
  final VoidCallback onWalletTap;
  final VoidCallback onRewardsTap;
  final VoidCallback onOrdersTap;

  @override
  Widget build(BuildContext context) {
    return EditorialSurfaceCard(
      tokens: tokens,
      radius: 24,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _ShortcutRow(
            tokens: tokens,
            icon: Icons.account_balance_wallet_outlined,
            iconColor: tokens.primary,
            title: 'Wallet & Transactions',
            trailing: Text(
              Formatters.currencyInr(cashBalance),
              style: tokens.labelMd(tokens.primary, true),
            ),
            onTap: onWalletTap,
          ),
          Divider(height: 1, thickness: 1, color: tokens.outlineVariant),
          _ShortcutRow(
            tokens: tokens,
            icon: Icons.stars_rounded,
            iconColor: tokens.onRewardTokenContainer,
            title: 'Refer & Earn Tokens',
            trailing: Text(
              '$rewardPoints Tokens',
              style: tokens.labelMd(tokens.onRewardTokenContainer, true),
            ),
            onTap: onRewardsTap,
          ),
          Divider(height: 1, thickness: 1, color: tokens.outlineVariant),
          _ShortcutRow(
            tokens: tokens,
            icon: Icons.inventory_2_outlined,
            iconColor: tokens.primary,
            title: 'Order History & Tracking',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (ordersCount > 0)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Text(
                      '$ordersCount orders',
                      style: tokens.bodySm(tokens.onSurfaceVariant),
                    ),
                  ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: tokens.onSurfaceVariant,
                ),
              ],
            ),
            onTap: onOrdersTap,
          ),
        ],
      ),
    );
  }
}

class _ShortcutRow extends StatelessWidget {
  const _ShortcutRow({
    required this.tokens,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.trailing,
    required this.onTap,
  });

  final EditorialTokens tokens;
  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      hoverColor: tokens.softSurface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tokens.titleMd(),
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
      ),
    );
  }
}
