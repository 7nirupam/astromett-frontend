import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../models/wallet_models.dart';

/// Separate Wallet Money (INR) & Reward Tokens summary panels matching
/// `astromett_wallet_transactions.html` while keeping cash and rewards strictly distinct.
class WalletBalanceCards extends StatelessWidget {
  const WalletBalanceCards({
    super.key,
    required this.tokens,
    required this.wallet,
    required this.rewardTokens,
    required this.isWide,
    required this.onAddMoney,
  });

  final EditorialTokens tokens;
  final WalletState wallet;
  final int rewardTokens;
  final bool isWide;
  final VoidCallback onAddMoney;

  @override
  Widget build(BuildContext context) {
    final t = tokens;

    final cashCard = EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: t.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 18,
                  color: t.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Wallet Money (INR)', style: t.labelLg()),
              ),
              Text('Usable everywhere', style: t.labelSm(t.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Formatters.currencyInr(
                        wallet.cashBalance,
                        includeDecimals: true,
                      ),
                      style: t.headlineLg(t.primary),
                    ),
                    if (wallet.pendingBalance > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${Formatters.currencyInr(wallet.pendingBalance, includeDecimals: true)} pending settlement',
                        style: t.bodySm(t.secondary),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: onAddMoney,
                style: ElevatedButton.styleFrom(
                  backgroundColor: t.primary,
                  foregroundColor: t.onPrimary,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                child: const Text('Add Money'),
              ),
            ],
          ),
        ],
      ),
    );

    final promoLabel = wallet.promotionalBalance > 0
        ? ' · Promo credit: ${Formatters.currencyInr(wallet.promotionalBalance, includeDecimals: true)}'
        : '';

    final rewardsCard = EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      hasShadow: false,
      backgroundColor: t.rewardTokenContainer,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.stars_outlined,
                size: 20,
                color: t.onRewardTokenContainer,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Reward Tokens',
                  style: t.labelLg(t.onRewardTokenContainer),
                ),
              ),
              InkWell(
                onTap: () => context.push(RoutePaths.referAndEarn),
                child: Text(
                  'View Ledger',
                  style: t
                      .labelMd(t.onRewardTokenContainer)
                      .copyWith(decoration: TextDecoration.underline),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '$rewardTokens Tokens$promoLabel',
            style: t.headlineLg(t.onRewardTokenContainer),
          ),
          const SizedBox(height: 6),
          Text(
            'Non-withdrawable and cannot be transferred to a bank account. Apply as discounts on eligible Astromett orders & consultations.',
            style: t.bodySm(t.onRewardTokenContainer),
          ),
        ],
      ),
    );

    if (isWide) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: cashCard),
            const SizedBox(width: 16),
            Expanded(child: rewardsCard),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        cashCard,
        const SizedBox(height: 12),
        rewardsCard,
      ],
    );
  }
}
