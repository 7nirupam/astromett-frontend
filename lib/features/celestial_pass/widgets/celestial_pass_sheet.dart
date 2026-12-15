import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../wallet/providers/wallet_provider.dart';
import '../providers/celestial_pass_provider.dart';

/// Displays the Celestial Pass overview sheet (mobile) or dialog (tablet/desktop)
/// faithful to `#pass-modal` in `astromett_horoscope_celestial_pass.html` without
/// fabricating wallet deductions, active entitlements, or live subscription SKUs.
Future<void> showCelestialPassSheet(BuildContext context) {
  final isMobile = Responsive.isMobile(context);
  if (isMobile) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _CelestialPassModalSurface(isDialog: false),
    );
  }

  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: const _CelestialPassModalSurface(isDialog: true),
      ),
    ),
  );
}

class _CelestialPassModalSurface extends ConsumerWidget {
  const _CelestialPassModalSurface({required this.isDialog});

  final bool isDialog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = EditorialTokens.of(context);
    final pass = ref.watch(celestialPassProvider);
    final wallet = ref.watch(walletProvider);

    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: isDialog
            ? BorderRadius.circular(24)
            : const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: t.outlineVariant),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Upgrade to Celestial Pass',
                      style: t.headlineMd(),
                    ),
                  ),
                  Material(
                    color: t.softSurface,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: 34,
                        height: 34,
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: t.onSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Celestial Pass is designed to connect with your Astromett Wallet (${Formatters.currencyInr(wallet.cashBalance)} available).',
                style: t.bodyMd(),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: t.softSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: t.outlineVariant),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(pass.planLabel, style: t.titleMd()),
                          const SizedBox(height: 2),
                          Text(
                            pass.isBillingAvailable
                                ? 'Verified wallet billing enabled'
                                : 'Backend subscription billing pending integration',
                            style: t.bodySm(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: t.primaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        pass.isActive ? 'Subscribed' : 'Preview',
                        style: t.labelSm(t.primary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              for (final benefit in pass.benefits)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 16,
                        color: t.secondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(benefit, style: t.bodySm())),
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: pass.isBillingAvailable ? () {} : null,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  backgroundColor: t.primary,
                  foregroundColor: t.onPrimary,
                  disabledBackgroundColor: t.surfaceContainer,
                  disabledForegroundColor: t.onSurfaceVariant,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  pass.isBillingAvailable
                      ? 'Pay via Wallet'
                      : 'Subscription Checkout Unavailable Yet',
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  context.go(RoutePaths.wallet);
                },
                child: Text(
                  'View Astromett Wallet (${Formatters.currencyInr(wallet.cashBalance)})',
                  style: t.labelMd(t.primary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
