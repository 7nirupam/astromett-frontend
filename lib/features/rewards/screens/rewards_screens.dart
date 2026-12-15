import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/theme/astromett_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/widgets/editorial_header.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../providers/rewards_provider.dart';
import '../widgets/reward_token_hero_card.dart';

enum _LedgerFilter {
  all('All'),
  earned('Earned'),
  redeemed('Redeemed'),
  pending('Pending');

  const _LedgerFilter(this.label);
  final String label;
}

class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = EditorialTokens.of(context);
    final rewards = ref.watch(rewardsProvider);
    final isMobile = Responsive.isMobile(context);
    final isDesktop = Responsive.isDesktop(context);

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          if (isMobile)
            EditorialContextualHeader(
              tokens: t,
              backTooltip: 'Back',
              onBack: () => context.canPop()
                  ? context.pop()
                  : context.go(RoutePaths.home),
              title: 'Rewards and Referrals',
              trailing: TextButton(
                onPressed: () => context.push(RoutePaths.referAndEarn),
                child: const Text('Refer'),
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 16 : 24,
                isMobile ? 20 : 24,
                isMobile ? 16 : 24,
                32,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isDesktop ? 1080 : 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!isMobile) ...[
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Rewards and Referrals',
                                    style: t.headlineLg(),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Earn Reward Tokens and apply them as discounts on orders & consultations.',
                                    style: t.bodySm(),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () =>
                                  context.push(RoutePaths.redeemRewards),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: t.primary,
                                foregroundColor: t.onPrimary,
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                              ),
                              child: const Text('Redeem Rewards'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],
                      // Reward Tokens Summary Card
                      EditorialSurfaceCard(
                        tokens: t,
                        radius: 24,
                        hasShadow: false,
                        backgroundColor: t.rewardTokenContainer,
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Reward Token Balance',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: t.labelLg(t.onRewardTokenContainer),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${rewards.points} Tokens',
                                  style: t.headlineLg(t.onRewardTokenContainer),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Non-withdrawable Reward Tokens are tracked separately from your INR Wallet cash balance.',
                              style: t.bodySm(t.onRewardTokenContainer),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              children: [
                                ElevatedButton(
                                  onPressed: () =>
                                      context.push(RoutePaths.referAndEarn),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: t.primary,
                                    foregroundColor: t.onPrimary,
                                    shape: const StadiumBorder(),
                                  ),
                                  child: const Text('Refer & Earn'),
                                ),
                                OutlinedButton(
                                  onPressed: () =>
                                      context.push(RoutePaths.redeemRewards),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: t.surface,
                                    foregroundColor: t.primary,
                                    side: BorderSide(color: t.outlineVariant),
                                    shape: const StadiumBorder(),
                                  ),
                                  child: const Text('Redeem Offers'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text('Ways to earn', style: t.headlineSm()),
                      const SizedBox(height: 10),
                      if (rewards.campaigns.isEmpty)
                        EditorialSurfaceCard(
                          tokens: t,
                          radius: 20,
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Active reward campaigns and milestone offers will appear here when synced with the backend.',
                            style: t.bodyMd(),
                          ),
                        )
                      else
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: rewards.campaigns.map((camp) {
                            return SizedBox(
                              width: isDesktop ? 330 : double.infinity,
                              child: EditorialSurfaceCard(
                                tokens: t,
                                radius: 20,
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(camp.title, style: t.titleMd()),
                                          const SizedBox(height: 2),
                                          Text(
                                            camp.subtitle,
                                            style: t.bodySm(),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: t.primaryContainer,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        camp.badge,
                                        style: t.labelSm(t.primary),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Text('Redeem Rewards', style: t.headlineSm()),
                          ),
                          TextButton(
                            onPressed: () =>
                                context.push(RoutePaths.redeemRewards),
                            child: const Text('Browse all offers'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (rewards.offers.isEmpty)
                        EditorialSurfaceCard(
                          tokens: t,
                          radius: 20,
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Redeemable vouchers and promotional credits will appear here once offers load from the backend.',
                            style: t.bodyMd(),
                          ),
                        )
                      else
                        ...rewards.offers
                            .take(2)
                            .map(
                              (offer) => _RewardOfferCard(
                                tokens: t,
                                offer: offer,
                              ),
                            ),
                      const SizedBox(height: 20),
                      Text('Reward-Token Ledger', style: t.headlineSm()),
                      const SizedBox(height: 10),
                      _RewardLedgerList(tokens: t, entries: rewards.history),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReferAndEarnScreen extends ConsumerStatefulWidget {
  const ReferAndEarnScreen({super.key});

  @override
  ConsumerState<ReferAndEarnScreen> createState() => _ReferAndEarnScreenState();
}

class _ReferAndEarnScreenState extends ConsumerState<ReferAndEarnScreen> {
  _LedgerFilter _filter = _LedgerFilter.all;

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final rewards = ref.watch(rewardsProvider);
    final isMobile = Responsive.isMobile(context);
    final isDesktop = Responsive.isDesktop(context);
    final target = rewards.milestoneTarget <= 0 ? 5 : rewards.milestoneTarget;
    final progressRatio = (rewards.referralsCount / target).clamp(0.0, 1.0);
    final remaining = (target - rewards.referralsCount).clamp(0, target);

    final filteredHistory = rewards.history.where((entry) {
      return switch (_filter) {
        _LedgerFilter.all => true,
        _LedgerFilter.earned =>
          entry.resolvedStatus == RewardLedgerStatus.earned,
        _LedgerFilter.redeemed =>
          entry.resolvedStatus == RewardLedgerStatus.redeemed,
        _LedgerFilter.pending =>
          entry.resolvedStatus == RewardLedgerStatus.pending,
      };
    }).toList();

    final leftColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RewardTokenHeroCard(
          tokens: t,
          rewards: rewards,
          onRefresh: () => ref.read(rewardsProvider.notifier).refreshRewards(),
        ),
        const SizedBox(height: 16),
        EditorialSurfaceCard(
          tokens: t,
          radius: 24,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Referral progress',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleMd(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${rewards.referralsCount} / $target friends',
                    style: t.labelMd(t.secondary, true),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progressRatio,
                  minHeight: 10,
                  backgroundColor: t.softSurface,
                  color: t.primary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                rewards.isBackendConnected
                    ? '$remaining more verified referral(s) toward the next milestone reward.'
                    : 'Verified referral milestones will update automatically once backend sync is connected.',
                style: t.bodySm(),
              ),
            ],
          ),
        ),
        if (rewards.errorMessage != null) ...[
          const SizedBox(height: 12),
          EditorialSurfaceCard(
            tokens: t,
            radius: 16,
            hasShadow: false,
            backgroundColor: t.softSurface,
            padding: const EdgeInsets.all(14),
            child: Text(rewards.errorMessage!, style: t.bodySm()),
          ),
        ],
      ],
    );

    final rightColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Reward-Token Ledger', style: t.headlineMd()),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in _LedgerFilter.values)
              Material(
                color: _filter == f ? t.primary : t.surface,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: _filter == f ? t.primary : t.outlineVariant,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => setState(() => _filter = f),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Text(
                      f.label,
                      style: t.labelMd(
                        _filter == f ? t.onPrimary : t.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _RewardLedgerList(tokens: t, entries: filteredHistory),
      ],
    );

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: 'Back to Wallet',
            onBack: () => context.canPop()
                ? context.pop()
                : context.go(RoutePaths.wallet),
            title: 'Refer & Earn Tokens',
            horizontalPadding: isMobile ? 16 : 24,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 16 : 24,
                20,
                isMobile ? 16 : 24,
                32,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isDesktop ? 1080 : 640),
                  child: isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 5, child: leftColumn),
                            const SizedBox(width: 24),
                            Expanded(flex: 7, child: rightColumn),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            leftColumn,
                            const SizedBox(height: 20),
                            rightColumn,
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RedeemRewardsScreen extends ConsumerWidget {
  const RedeemRewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = EditorialTokens.of(context);
    final rewards = ref.watch(rewardsProvider);
    final isMobile = Responsive.isMobile(context);

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: 'Back to Rewards',
            onBack: () => context.canPop()
                ? context.pop()
                : context.go(RoutePaths.rewards),
            title: 'Redeem Rewards',
            horizontalPadding: isMobile ? 16 : 24,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 16 : 24,
                20,
                isMobile ? 16 : 24,
                32,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: rewards.offers.isEmpty
                      ? EditorialSurfaceCard(
                          tokens: t,
                          radius: 24,
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: t.rewardTokenContainer,
                                child: Icon(
                                  Icons.redeem_outlined,
                                  color: t.onRewardTokenContainer,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No reward offers available yet.',
                                style: t.headlineSm(),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Redeemable vouchers and promotional credits will load from the backend.',
                                textAlign: TextAlign.center,
                                style: t.bodySm(),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          children: rewards.offers
                              .map(
                                (offer) => _RewardOfferCard(
                                  tokens: t,
                                  offer: offer,
                                ),
                              )
                              .toList(),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RewardOfferCard extends ConsumerWidget {
  const _RewardOfferCard({required this.tokens, required this.offer});

  final EditorialTokens tokens;
  final RewardOffer offer;

  Future<void> _confirmAndRedeem(BuildContext context, WidgetRef ref) async {
    final t = tokens;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm redemption'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(offer.title, style: t.titleMd())),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: t.rewardTokenContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${offer.pointsCost} Tokens',
                    style: t.labelSm(t.onRewardTokenContainer),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: t.rewardTokenContainer,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: t.outlineVariant),
              ),
              child: Text(
                'Server-verified redemption applies the eligible discount or voucher once confirmed by the backend.',
                style: t.bodySm(t.onRewardTokenContainer),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: t.primary,
              foregroundColor: t.onPrimary,
              shape: const StadiumBorder(),
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final res = await ref
        .read(rewardsProvider.notifier)
        .requestRedemption(offer);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res.message)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rewards = ref.watch(rewardsProvider);
    final canRedeem =
        rewards.isBackendConnected && rewards.points >= offer.pointsCost;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: EditorialSurfaceCard(
        tokens: tokens,
        radius: 20,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.rewardTokenContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${offer.pointsCost} Tokens',
                      style: tokens.labelSm(tokens.onRewardTokenContainer),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(offer.title, style: tokens.titleMd()),
                  const SizedBox(height: 2),
                  Text(offer.description, style: tokens.bodySm()),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: canRedeem
                  ? () => _confirmAndRedeem(context, ref)
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: tokens.primary,
                foregroundColor: tokens.onPrimary,
                shape: const StadiumBorder(),
              ),
              child: const Text('Redeem'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RewardLedgerList extends StatelessWidget {
  const _RewardLedgerList({required this.tokens, required this.entries});

  final EditorialTokens tokens;
  final List<RewardHistoryEntry> entries;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final astroColors = context.astroColors;

    if (entries.isEmpty) {
      return EditorialSurfaceCard(
        tokens: t,
        radius: 24,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: t.softSurface,
              child: Icon(Icons.history_outlined, color: t.onSurfaceVariant),
            ),
            const SizedBox(height: 10),
            Text('No reward activity yet.', style: t.titleMd()),
            const SizedBox(height: 4),
            Text(
              'Reward Tokens earned from verified referrals and redemptions will appear here.',
              textAlign: TextAlign.center,
              style: t.bodySm(),
            ),
          ],
        ),
      );
    }

    return EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: EdgeInsets.zero,
      child: Column(
        children: entries.asMap().entries.map((entry) {
          final idx = entry.key;
          final h = entry.value;
          final status = h.resolvedStatus;
          final deltaColor = switch (status) {
            RewardLedgerStatus.earned => t.onRewardTokenContainer,
            RewardLedgerStatus.redeemed => t.onSurface,
            RewardLedgerStatus.pending => astroColors.warning,
          };
          final deltaLabel = switch (status) {
            RewardLedgerStatus.pending => '+${h.pointsDelta.abs()} Pending',
            RewardLedgerStatus.earned => '+${h.pointsDelta.abs()} Tokens',
            RewardLedgerStatus.redeemed => '-${h.pointsDelta.abs()} Tokens',
          };

          return Column(
            children: [
              if (idx > 0)
                Divider(height: 1, thickness: 1, color: t.outlineVariant),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(h.title, style: t.titleMd()),
                          const SizedBox(height: 2),
                          Text(
                            '${h.dateLabel} · ${status.label}',
                            style: t.bodySm(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(deltaLabel, style: t.labelLg(deltaColor, true)),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
