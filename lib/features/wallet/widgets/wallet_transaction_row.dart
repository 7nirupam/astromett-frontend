import 'package:flutter/material.dart';
import '../../../core/theme/astromett_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../models/wallet_models.dart';

/// Single divided ledger row matching `astromett_wallet_transactions.html`.
class WalletTransactionRow extends StatelessWidget {
  const WalletTransactionRow({
    super.key,
    required this.tokens,
    required this.tx,
    this.selected = false,
    this.onTap,
  });

  final EditorialTokens tokens;
  final WalletTransaction tx;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final c = context.astroColors;
    final cat = tx.filterCategory;
    final isDebit = tx.type == WalletTxType.debit;

    final (IconData icon, Color bg, Color fg) = switch (cat) {
      WalletTxFilterCategory.money => (
        tx.type == WalletTxType.refund
            ? Icons.replay_rounded
            : (isDebit
                  ? Icons.north_east_rounded
                  : Icons.south_west_rounded),
        tx.status == WalletTxStatus.failed
            ? t.errorContainer
            : c.success.withValues(alpha: 0.14),
        tx.status == WalletTxStatus.failed ? t.onErrorContainer : c.success,
      ),
      WalletTxFilterCategory.rewards => (
        Icons.stars_outlined,
        t.rewardTokenContainer,
        t.onRewardTokenContainer,
      ),
      WalletTxFilterCategory.shopping => (
        Icons.shopping_bag_outlined,
        t.softSurface,
        t.primary,
      ),
      WalletTxFilterCategory.services || WalletTxFilterCategory.all => (
        Icons.auto_awesome_outlined,
        t.softSurface,
        t.primary,
      ),
    };

    final Color statusColor = switch (tx.status) {
      WalletTxStatus.completed => c.success,
      WalletTxStatus.pending => c.warning,
      WalletTxStatus.failed => t.error,
      WalletTxStatus.refunded || WalletTxStatus.reversed => c.info,
    };

    final String statusLabel = switch (tx.status) {
      WalletTxStatus.completed =>
        cat == WalletTxFilterCategory.rewards ? 'Credited' : 'Completed',
      WalletTxStatus.pending => 'Pending',
      WalletTxStatus.failed => 'Failed',
      WalletTxStatus.refunded => 'Refunded',
      WalletTxStatus.reversed => 'Reversed',
    };

    final signedAmount =
        '${isDebit ? '-' : '+'}${Formatters.currencyInr(tx.amount, includeDecimals: true)}';

    return Material(
      color: selected ? t.primaryContainer.withValues(alpha: 0.35) : t.surface,
      child: InkWell(
        onTap: onTap,
        hoverColor: t.softSurface,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Icon(icon, size: 18, color: fg),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleMd(),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${tx.id} · ${Formatters.shortDate(tx.timestamp)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.monoMd(t.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    signedAmount,
                    style: t.labelLg(
                      isDebit ? t.onSurface : statusColor,
                      true,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(statusLabel, style: t.labelSm(statusColor)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WalletTransactionDetailPanel extends StatelessWidget {
  const WalletTransactionDetailPanel({
    super.key,
    required this.tokens,
    required this.tx,
  });

  final EditorialTokens tokens;
  final WalletTransaction tx;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final c = context.astroColors;
    final isDebit = tx.type == WalletTxType.debit;
    final statusColor = switch (tx.status) {
      WalletTxStatus.completed => c.success,
      WalletTxStatus.pending => c.warning,
      WalletTxStatus.failed => t.error,
      WalletTxStatus.refunded || WalletTxStatus.reversed => c.info,
    };

    return EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Transaction detail', style: t.bodySm()),
                    const SizedBox(height: 2),
                    Text(tx.title, style: t.headlineSm()),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${tx.status.name[0].toUpperCase()}${tx.status.name.substring(1)}',
                  style: t.labelSm(statusColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _DetailRow(
            tokens: t,
            label: 'Amount',
            value:
                '${isDebit ? '-' : '+'}${Formatters.currencyInr(tx.amount, includeDecimals: true)}',
            emphasize: true,
          ),
          const SizedBox(height: 10),
          _DetailRow(
            tokens: t,
            label: 'Payment method',
            value: tx.paymentMethod ??
                (tx.isPromotional ? 'Reward Tokens' : 'Wallet cash balance'),
          ),
          const SizedBox(height: 10),
          _DetailRow(tokens: t, label: 'Category', value: tx.category),
          const SizedBox(height: 10),
          _DetailRow(tokens: t, label: 'Transaction ID', value: tx.id),
          if (tx.gatewayReference != null) ...[
            const SizedBox(height: 10),
            _DetailRow(
              tokens: t,
              label: 'Gateway Ref',
              value: tx.gatewayReference!,
            ),
          ],
          const SizedBox(height: 10),
          _DetailRow(
            tokens: t,
            label: 'Date',
            value: Formatters.shortDate(tx.timestamp),
          ),
          if (tx.failureReason != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: t.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(tx.failureReason!, style: t.bodySm(t.onErrorContainer)),
            ),
          ],
          if (tx.refundNote != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: t.softSurface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(tx.refundNote!, style: t.bodySm()),
            ),
          ],
        ],
      ),
    );
  }
}

Future<void> showTransactionDetailSheet(
  BuildContext context,
  EditorialTokens tokens,
  WalletTransaction tx,
) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.all(16),
      child: SafeArea(
        top: false,
        child: WalletTransactionDetailPanel(tokens: tokens, tx: tx),
      ),
    ),
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.tokens,
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final EditorialTokens tokens;
  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: tokens.bodySm())),
        Text(
          value,
          style: emphasize
              ? tokens.headlineSm(tokens.primary)
              : tokens.monoMd(tokens.onSurface),
        ),
      ],
    );
  }
}
