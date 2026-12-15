import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/theme/astromett_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/editorial_header.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../rewards/providers/rewards_provider.dart';
import '../models/wallet_models.dart';
import '../providers/wallet_provider.dart';
import '../services/wallet_service.dart';
import '../widgets/wallet_balance_cards.dart';
import '../widgets/wallet_transaction_row.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  WalletTxFilterCategory _category = WalletTxFilterCategory.all;

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final wallet = ref.watch(walletProvider);
    final rewards = ref.watch(rewardsProvider);
    final isMobile = Responsive.isMobile(context);
    final isDesktop = Responsive.isDesktop(context);

    final filtered = wallet.transactions.where((tx) {
      if (_category == WalletTxFilterCategory.all) return true;
      return tx.filterCategory == _category;
    }).toList();

    final referPill = Material(
      color: t.rewardTokenContainer,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(RoutePaths.referAndEarn),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.card_giftcard_outlined,
                size: 15,
                color: t.onRewardTokenContainer,
              ),
              const SizedBox(width: 5),
              Text('Refer', style: t.labelMd(t.onRewardTokenContainer)),
            ],
          ),
        ),
      ),
    );

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          if (isMobile)
            EditorialContextualHeader(
              tokens: t,
              backTooltip: 'Back to Home',
              onBack: () => context.canPop()
                  ? context.pop()
                  : context.go(RoutePaths.home),
              title: 'Wallet & Rewards',
              trailing: referPill,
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
                                    'Astromett Wallet',
                                    style: t.headlineLg(),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Separate INR Wallet Money & non-withdrawable Reward Tokens',
                                    style: t.bodySm(),
                                  ),
                                ],
                              ),
                            ),
                            referPill,
                          ],
                        ),
                        const SizedBox(height: 18),
                      ],
                      WalletBalanceCards(
                        tokens: t,
                        wallet: wallet,
                        rewardTokens: rewards.points,
                        isWide: !isMobile,
                        onAddMoney: () => context.push(RoutePaths.addMoney),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Transaction history',
                              style: t.headlineMd(),
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                context.push(RoutePaths.transactions),
                            child: const Text('Transaction History'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final cat in WalletTxFilterCategory.values) ...[
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: Material(
                                  color: _category == cat
                                      ? t.primary
                                      : t.surface,
                                  shape: StadiumBorder(
                                    side: BorderSide(
                                      color: _category == cat
                                          ? t.primary
                                          : t.outlineVariant,
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: () =>
                                        setState(() => _category = cat),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      child: Text(
                                        cat.label,
                                        style: t.labelMd(
                                          _category == cat
                                              ? t.onPrimary
                                              : t.onSurface,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (filtered.isEmpty)
                        EditorialSurfaceCard(
                          tokens: t,
                          radius: 24,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 28,
                          ),
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: t.softSurface,
                                child: Icon(
                                  Icons.receipt_long_outlined,
                                  color: t.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No wallet transactions yet.',
                                style: t.headlineSm(),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Your top-ups, consultation payments, and refunds will appear here.',
                                textAlign: TextAlign.center,
                                style: t.bodySm(),
                              ),
                              const SizedBox(height: 14),
                              ElevatedButton(
                                onPressed: () =>
                                    context.push(RoutePaths.addMoney),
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
                        )
                      else
                        EditorialSurfaceCard(
                          tokens: t,
                          radius: 24,
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: filtered.take(8).toList().asMap().entries.map(
                              (entry) {
                                final idx = entry.key;
                                final tx = entry.value;
                                return Column(
                                  children: [
                                    if (idx > 0)
                                      Divider(
                                        height: 1,
                                        thickness: 1,
                                        color: t.outlineVariant,
                                      ),
                                    WalletTransactionRow(
                                      tokens: t,
                                      tx: tx,
                                      onTap: () => showTransactionDetailSheet(
                                        context,
                                        t,
                                        tx,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ).toList(),
                          ),
                        ),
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

class AddMoneyScreen extends ConsumerStatefulWidget {
  const AddMoneyScreen({super.key});

  @override
  ConsumerState<AddMoneyScreen> createState() => _AddMoneyScreenState();
}

class _AddMoneyScreenState extends ConsumerState<AddMoneyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController(text: '1000');
  String _method = 'UPI';
  WalletTopUpResult? _result;

  static const List<int> _presets = [500, 1000, 2000];
  static const List<(String, String, bool)> _methods = [
    ('UPI', 'UPI (GPay / PhonePe / BHIM)', true),
    ('Debit / Credit Card', 'Debit / Credit Card', false),
    ('NetBanking', 'Net banking (All major banks)', false),
  ];

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.parse(_amountController.text.trim());
    final res = await ref
        .read(walletProvider.notifier)
        .initiateTopUp(amount: amount, method: _method);
    if (!mounted) return;
    setState(() => _result = res);
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final astroColors = context.astroColors;
    final wallet = ref.watch(walletProvider);
    final parsedAmount = double.tryParse(_amountController.text.trim()) ?? 0;
    final isMobile = Responsive.isMobile(context);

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
            title: 'Add Money',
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
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: EditorialSurfaceCard(
                    tokens: t,
                    radius: 24,
                    padding: const EdgeInsets.all(20),
                    child: _result != null
                        ? _buildOutcomeView(t, astroColors, _result!)
                        : Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (!wallet.isGatewayAvailable) ...[
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: t.softSurface,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: t.outlineVariant,
                                      ),
                                    ),
                                    child: Text(
                                      'Live payment gateway is not connected yet. Top-up intents cannot be settled until backend payment endpoints go live.',
                                      style: t.bodySm(),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                Text('Enter amount (₹)', style: t.labelMd()),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _amountController,
                                  keyboardType: TextInputType.number,
                                  style: t.monoMd(),
                                  validator: (v) =>
                                      Validators.amount(v, min: 100),
                                  onChanged: (_) => setState(() {}),
                                  decoration: const InputDecoration(
                                    hintText: 'Enter amount (min ₹100)',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    for (final amt in _presets) ...[
                                      Expanded(
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                            right: amt == _presets.last ? 0 : 8,
                                          ),
                                          child: Material(
                                            color:
                                                _amountController.text
                                                        .trim() ==
                                                    amt.toString()
                                                ? t.primaryContainer
                                                : t.softSurface,
                                            shape: StadiumBorder(
                                              side: BorderSide(
                                                color:
                                                    _amountController.text
                                                            .trim() ==
                                                        amt.toString()
                                                    ? t.primary
                                                    : t.outlineVariant,
                                              ),
                                            ),
                                            clipBehavior: Clip.antiAlias,
                                            child: InkWell(
                                              onTap: () => setState(
                                                () => _amountController.text =
                                                    amt.toString(),
                                              ),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 9,
                                                    ),
                                                child: Center(
                                                  child: Text(
                                                    Formatters.currencyInr(amt),
                                                    style: t.labelMd(
                                                      _amountController.text
                                                                  .trim() ==
                                                              amt.toString()
                                                          ? t.primary
                                                          : t.onSurface,
                                                      true,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 18),
                                Text('Payment method', style: t.labelMd()),
                                const SizedBox(height: 8),
                                for (final m in _methods) ...[
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Material(
                                      color: _method == m.$1
                                          ? t.primaryContainer.withValues(
                                              alpha: 0.45,
                                            )
                                          : t.surface,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        side: BorderSide(
                                          color: _method == m.$1
                                              ? t.primary
                                              : t.outlineVariant,
                                        ),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: InkWell(
                                        onTap: () =>
                                            setState(() => _method = m.$1),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 12,
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                _method == m.$1
                                                    ? Icons
                                                          .radio_button_checked_rounded
                                                    : Icons
                                                          .radio_button_off_rounded,
                                                size: 18,
                                                color: _method == m.$1
                                                    ? t.primary
                                                    : t.onSurfaceVariant,
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  m.$2,
                                                  style: t.bodyMd(t.onSurface),
                                                ),
                                              ),
                                              if (m.$3)
                                                Text(
                                                  'Default',
                                                  style: t.labelSm(t.primary),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Divider(height: 1, color: t.outlineVariant),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Top-up amount', style: t.bodySm()),
                                    Text(
                                      Formatters.currencyInr(
                                        parsedAmount,
                                        includeDecimals: true,
                                      ),
                                      style: t.labelLg(t.onSurface, true),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Platform fee', style: t.bodySm()),
                                    Text(
                                      '₹0.00',
                                      style: t.labelMd(
                                        astroColors.success,
                                        true,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 18),
                                ElevatedButton(
                                  onPressed: wallet.isLoading ? null : _submit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: t.primary,
                                    foregroundColor: t.onPrimary,
                                    shape: const StadiumBorder(),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                  ),
                                  child: Text(
                                    wallet.isLoading
                                        ? 'Checking gateway...'
                                        : (parsedAmount >= 100
                                              ? 'Add ${Formatters.currencyInr(parsedAmount)}'
                                              : 'Add Money'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutcomeView(
    EditorialTokens t,
    AstromettColors astroColors,
    WalletTopUpResult res,
  ) {
    final (IconData icon, Color color, String heading) = switch (res.status) {
      WalletTxStatus.completed => (
        Icons.check_circle_outline_rounded,
        astroColors.success,
        'Payment Successful',
      ),
      WalletTxStatus.pending => (
        Icons.hourglass_top_rounded,
        astroColors.warning,
        'Payment Pending',
      ),
      WalletTxStatus.failed ||
      WalletTxStatus.refunded ||
      WalletTxStatus.reversed => (
        Icons.error_outline_rounded,
        t.error,
        'Payment Unavailable / Declined',
      ),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        Icon(icon, size: 44, color: color),
        const SizedBox(height: 12),
        Text(heading, textAlign: TextAlign.center, style: t.headlineSm()),
        const SizedBox(height: 6),
        Text(
          res.message,
          textAlign: TextAlign.center,
          style: t.bodyMd(t.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _result = null),
                style: OutlinedButton.styleFrom(
                  foregroundColor: t.primary,
                  side: BorderSide(color: t.outlineVariant),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Back'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.go(RoutePaths.wallet),
                style: ElevatedButton.styleFrom(
                  backgroundColor: t.primary,
                  foregroundColor: t.onPrimary,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class TransactionHistoryScreen extends ConsumerStatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  ConsumerState<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState
    extends ConsumerState<TransactionHistoryScreen> {
  WalletTxFilterCategory _filter = WalletTxFilterCategory.all;
  String _query = '';
  String? _selectedTxId;

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final txs = ref.watch(walletProvider).transactions;
    final filtered = txs.where((tx) {
      final matchesFilter =
          _filter == WalletTxFilterCategory.all || tx.filterCategory == _filter;
      final q = _query.trim().toLowerCase();
      final matchesQuery =
          q.isEmpty ||
          tx.title.toLowerCase().contains(q) ||
          tx.id.toLowerCase().contains(q) ||
          (tx.gatewayReference?.toLowerCase().contains(q) ?? false);
      return matchesFilter && matchesQuery;
    }).toList();

    final selected = filtered.isEmpty
        ? null
        : filtered.firstWhere(
            (tx) => tx.id == _selectedTxId,
            orElse: () => filtered.first,
          );
    final isMobile = Responsive.isMobile(context);
    final isDesktop = Responsive.isDesktop(context);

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
            title: 'Transaction History',
            horizontalPadding: isMobile ? 16 : 24,
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 16 : 24,
                16,
                isMobile ? 16 : 24,
                24,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isDesktop ? 1080 : 760),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final f
                                    in WalletTxFilterCategory.values) ...[
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: Material(
                                      color: _filter == f
                                          ? t.primary
                                          : t.surface,
                                      shape: StadiumBorder(
                                        side: BorderSide(
                                          color: _filter == f
                                              ? t.primary
                                              : t.outlineVariant,
                                        ),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: InkWell(
                                        onTap: () =>
                                            setState(() => _filter = f),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 8,
                                          ),
                                          child: Text(
                                            f.label,
                                            style: t.labelMd(
                                              _filter == f
                                                  ? t.onPrimary
                                                  : t.onSurface,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          SizedBox(
                            width: isMobile ? double.infinity : 250,
                            child: TextField(
                              onChanged: (v) => setState(() => _query = v),
                              style: t.bodyMd(t.onSurface),
                              decoration: const InputDecoration(
                                hintText: 'Search by ID or title...',
                                prefixIcon: Icon(Icons.search_rounded, size: 19),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: filtered.isEmpty
                            ? Center(
                                child: EditorialSurfaceCard(
                                  tokens: t,
                                  radius: 24,
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircleAvatar(
                                        radius: 24,
                                        backgroundColor: t.softSurface,
                                        child: Icon(
                                          Icons.receipt_long_outlined,
                                          color: t.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'No wallet transactions yet.',
                                        style: t.headlineSm(),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Credits, debits, and refunds will appear here.',
                                        style: t.bodySm(),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : !isMobile
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: EditorialSurfaceCard(
                                      tokens: t,
                                      radius: 24,
                                      padding: EdgeInsets.zero,
                                      child: ListView.separated(
                                        shrinkWrap: true,
                                        itemCount: filtered.length,
                                        separatorBuilder: (_, _) => Divider(
                                          height: 1,
                                          thickness: 1,
                                          color: t.outlineVariant,
                                        ),
                                        itemBuilder: (_, index) {
                                          final tx = filtered[index];
                                          return WalletTransactionRow(
                                            tokens: t,
                                            tx: tx,
                                            selected: selected?.id == tx.id,
                                            onTap: () => setState(
                                              () => _selectedTxId = tx.id,
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  if (selected != null) ...[
                                    const SizedBox(width: 18),
                                    Expanded(
                                      flex: 2,
                                      child: WalletTransactionDetailPanel(
                                        tokens: t,
                                        tx: selected,
                                      ),
                                    ),
                                  ],
                                ],
                              )
                            : EditorialSurfaceCard(
                                tokens: t,
                                radius: 24,
                                padding: EdgeInsets.zero,
                                child: ListView.separated(
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, _) => Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: t.outlineVariant,
                                  ),
                                  itemBuilder: (_, index) {
                                    final tx = filtered[index];
                                    return WalletTransactionRow(
                                      tokens: t,
                                      tx: tx,
                                      onTap: () => showTransactionDetailSheet(
                                        context,
                                        t,
                                        tx,
                                      ),
                                    );
                                  },
                                ),
                              ),
                      ),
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
