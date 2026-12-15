import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../providers/rewards_provider.dart';

/// Warm-gold Reward Token & Referral Code hero card matching
/// `astromett_refer_earn.html` without fabricating referral codes.
class RewardTokenHeroCard extends StatefulWidget {
  const RewardTokenHeroCard({
    super.key,
    required this.tokens,
    required this.rewards,
    required this.onRefresh,
  });

  final EditorialTokens tokens;
  final RewardsState rewards;
  final VoidCallback onRefresh;

  @override
  State<RewardTokenHeroCard> createState() => _RewardTokenHeroCardState();
}

class _RewardTokenHeroCardState extends State<RewardTokenHeroCard> {
  bool _copied = false;

  void _copy(String text, {String label = 'Referral code copied.'}) {
    Clipboard.setData(ClipboardData(text: text));
    setState(() => _copied = true);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(label)));
    Future<void>.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final r = widget.rewards;

    return EditorialSurfaceCard(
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
              Expanded(
                child: Text(
                  'Reward Token Balance',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.labelMd(t.onRewardTokenContainer),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${r.points} Tokens',
                style: t.headlineSm(t.onRewardTokenContainer),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Invite friends, earn Reward Tokens',
            style: t.headlineMd(t.onRewardTokenContainer),
          ),
          const SizedBox(height: 6),
          Text(
            'Share your personal code. Non-withdrawable Reward Tokens are credited by the backend after an invited friend completes profile verification and a qualifying consultation or order.',
            style: t.bodySm(t.onRewardTokenContainer),
          ),
          const SizedBox(height: 14),
          if (r.referralCode.trim().isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: t.outlineVariant),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Referral code unavailable', style: t.titleMd()),
                        const SizedBox(height: 2),
                        Text(
                          'Your personal referral code will load once connected to the backend.',
                          style: t.bodySm(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: r.isLoading ? null : widget.onRefresh,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: t.primary,
                      side: BorderSide(color: t.outlineVariant),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(r.isLoading ? 'Syncing...' : 'Check'),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: t.outlineVariant),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SelectableText(
                          r.referralCode,
                          style: t.monoMd(t.primary),
                        ),
                        if (r.referralLink.trim().isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            r.referralLink,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.bodySm(),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (r.referralLink.trim().isNotEmpty) ...[
                    IconButton(
                      tooltip: 'Copy invite link',
                      onPressed: () => _copy(
                        r.referralLink,
                        label: 'Referral invite link copied.',
                      ),
                      icon: Icon(Icons.link_rounded, size: 19, color: t.primary),
                    ),
                  ],
                  ElevatedButton(
                    onPressed: () => _copy(r.referralCode),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: t.primary,
                      foregroundColor: t.onPrimary,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                    child: Text(_copied ? 'Copied!' : 'Copy Code'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
