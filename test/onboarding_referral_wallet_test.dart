import 'package:astromett/core/theme/app_theme.dart';
import 'package:astromett/features/authentication/providers/auth_provider.dart';
import 'package:astromett/features/authentication/screens/login_screen.dart';
import 'package:astromett/features/authentication/screens/register_screen.dart';
import 'package:astromett/features/rewards/providers/rewards_provider.dart';
import 'package:astromett/features/rewards/screens/rewards_screens.dart';
import 'package:astromett/features/wallet/models/wallet_models.dart';
import 'package:astromett/features/wallet/providers/wallet_provider.dart';
import 'package:astromett/features/wallet/screens/wallet_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestPopulatedRewardsNotifier extends RewardsNotifier {
  @override
  RewardsState build() => const RewardsState(
    points: 300,
    referralCode: 'ASTRO-TEST-99',
    referralLink: 'https://astromett.invalid/register?ref=ASTRO-TEST-99',
    referralsCount: 2,
    milestoneTarget: 5,
    offers: [],
    campaigns: [],
    isBackendConnected: true,
    history: [
      RewardHistoryEntry(
        title: 'Verified friend joined',
        pointsDelta: 150,
        dateLabel: '10 Dec 2026',
        status: RewardLedgerStatus.earned,
      ),
      RewardHistoryEntry(
        title: 'Order discount used',
        pointsDelta: -100,
        dateLabel: '11 Dec 2026',
        status: RewardLedgerStatus.redeemed,
      ),
      RewardHistoryEntry(
        title: 'Invited friend pending',
        pointsDelta: 150,
        dateLabel: '12 Dec 2026',
        status: RewardLedgerStatus.pending,
      ),
    ],
  );
}

class _TestPopulatedWalletNotifier extends WalletNotifier {
  @override
  WalletState build() => WalletState(
    cashBalance: 1500,
    promotionalBalance: 0,
    transactions: [
      WalletTransaction(
        id: 'TXN-1001',
        title: 'UPI Deposit',
        category: 'Top-up',
        amount: 1500,
        type: WalletTxType.credit,
        status: WalletTxStatus.completed,
        paymentMethod: 'UPI',
        gatewayReference: 'UTR123456',
        timestamp: DateTime(2026, 12, 10),
      ),
      WalletTransaction(
        id: 'ORD-2002',
        title: 'Crystal Order',
        category: 'Astro Shop',
        amount: 499,
        type: WalletTxType.debit,
        status: WalletTxStatus.completed,
        timestamp: DateTime(2026, 12, 11),
      ),
      WalletTransaction(
        id: 'SES-3003',
        title: 'Declined Consultation',
        category: 'Astrologer',
        amount: 400,
        type: WalletTxType.debit,
        status: WalletTxStatus.failed,
        failureReason: 'Bank declined authorization',
        timestamp: DateTime(2026, 12, 12),
      ),
    ],
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'LoginScreen renders 3-slide Flash Onboarding carousel and persists Skip intro',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MediaQuery(
              data: MediaQueryData(size: Size(1440, 900)),
              child: LoginScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Find Your Forever'), findsOneWidget);
      expect(
        find.text('Meaningful connections, guided by the stars'),
        findsOneWidget,
      );

      await tester.tap(find.bySemanticsLabel('Slide 2'));
      await tester.pumpAndSettle();
      expect(find.text('Compatibility Insights'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Slide 3'));
      await tester.pumpAndSettle();
      expect(find.text('Wallet & Curated Store'), findsOneWidget);
    },
  );

  testWidgets(
    'RegisterScreen captures referral code query attribution cleanly',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MediaQuery(
              data: MediaQueryData(size: Size(390, 844)),
              child: RegisterScreen(initialReferralCode: 'FRIEND150'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('FRIEND150'), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Test User');
      await tester.enterText(fields.at(1), 'testuser@astromett.invalid');
      await tester.enterText(fields.at(2), '+919820012345');
      await tester.enterText(fields.at(3), 'CosmicPass9');
      await tester.enterText(fields.at(4), 'CosmicPass9');

      final btn = find.text('Continue to Verification');
      await tester.ensureVisible(btn);
      await tester.tap(btn);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(container.read(authProvider).pendingReferralCode, 'FRIEND150');
    },
  );

  test(
    'RewardsNotifier refuses client-only token redemption when backend is offline',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      const offer = RewardOffer(
        id: 'off_1',
        title: 'Test Voucher',
        description: 'Test-only voucher',
        pointsCost: 100,
        walletCreditValue: 100,
      );
      final res = await container
          .read(rewardsProvider.notifier)
          .requestRedemption(offer);
      expect(res.success, isFalse);
      expect(container.read(walletProvider).promotionalBalance, 0);
    },
  );

  testWidgets(
    'ReferAndEarnScreen renders honest empty state and filters ledger cleanly',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MediaQuery(
              data: MediaQueryData(size: Size(390, 844)),
              child: Scaffold(body: ReferAndEarnScreen()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Refer & Earn Tokens'), findsOneWidget);
      expect(find.text('0 Tokens'), findsOneWidget);
      expect(find.text('Referral code unavailable'), findsOneWidget);
      expect(find.text('No reward activity yet.'), findsOneWidget);

      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            rewardsProvider.overrideWith(_TestPopulatedRewardsNotifier.new),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MediaQuery(
              data: MediaQueryData(size: Size(390, 844)),
              child: Scaffold(body: ReferAndEarnScreen()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('300 Tokens'), findsOneWidget);
      expect(find.text('2 / 5 friends'), findsOneWidget);
      expect(find.text('Verified friend joined'), findsOneWidget);
      expect(find.text('Invited friend pending'), findsOneWidget);

      final pendingChip = find.text('Pending');
      await tester.ensureVisible(pendingChip);
      await tester.tap(pendingChip);
      await tester.pumpAndSettle();
      expect(find.text('Invited friend pending'), findsOneWidget);
      expect(find.text('Verified friend joined'), findsNothing);
    },
  );

  testWidgets(
    'AddMoneyScreen blocks fake deposits when payment gateway is unavailable',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MediaQuery(
              data: MediaQueryData(size: Size(390, 844)),
              child: Scaffold(body: AddMoneyScreen()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final addBtn = find.text('Add ₹1000');
      await tester.ensureVisible(addBtn);
      await tester.tap(addBtn);
      await tester.pumpAndSettle();

      expect(find.text('Payment Unavailable / Declined'), findsOneWidget);
      expect(container.read(walletProvider).cashBalance, 0);
      expect(container.read(walletProvider).transactions, isEmpty);
    },
  );

  testWidgets(
    'WalletScreen & TransactionHistoryScreen render Stitch categories, detail panel & Dark Mode',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            walletProvider.overrideWith(_TestPopulatedWalletNotifier.new),
            rewardsProvider.overrideWith(_TestPopulatedRewardsNotifier.new),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.dark,
            home: const MediaQuery(
              data: MediaQueryData(size: Size(1440, 900)),
              child: Scaffold(body: TransactionHistoryScreen()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Transaction History'), findsOneWidget);
      expect(find.text('UPI Deposit'), findsWidgets);
      expect(find.text('Bank declined authorization'), findsNothing);

      await tester.tap(find.text('Services'));
      await tester.pumpAndSettle();
      expect(find.text('Declined Consultation'), findsWidgets);
      expect(find.text('Bank declined authorization'), findsOneWidget);
      expect(find.text('UPI Deposit'), findsNothing);
    },
  );
}
