import 'package:astromett/app.dart';
import 'package:astromett/core/constants/route_paths.dart';
import 'package:astromett/core/routes/app_router.dart';
import 'package:astromett/core/theme/app_theme.dart';
import 'package:astromett/core/theme/astromett_colors.dart';
import 'package:astromett/core/theme/theme_provider.dart';
import 'package:astromett/core/utils/validators.dart';
import 'package:astromett/features/ai_assistant/providers/ai_chat_provider.dart';
import 'package:astromett/features/authentication/providers/auth_provider.dart';
import 'package:astromett/features/private_chat/services/chat_permission_evaluator.dart';
import 'package:astromett/features/shop/models/shop_models.dart';
import 'package:astromett/features/shop/providers/shop_provider.dart';
import 'package:astromett/features/wallet/providers/wallet_provider.dart';
import 'package:astromett/models/app_enums.dart';
import 'package:astromett/services/demo_profile_fixture.dart';
import 'package:astromett/shared/widgets/loading_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Stitch Design System & Dual Theme Persistence', () {
    test(
      'lightTheme and darkTheme provide distinct Stitch semantic AstromettColors',
      () {
        final light = AppTheme.lightTheme.extension<AstromettColors>()!;
        final dark = AppTheme.darkTheme.extension<AstromettColors>()!;

        expect(AppTheme.lightTheme.brightness, Brightness.light);
        expect(AppTheme.darkTheme.brightness, Brightness.dark);
        expect(light.scaffoldBg, const Color(0xFFFAF9F6));
        expect(light.card, const Color(0xFFFFFFFF));
        expect(light.brandPrimary, const Color(0xFF6D4CC3));
        expect(light.warmSurface, const Color(0xFFF2E7CF));
        expect(dark.scaffoldBg, const Color(0xFF14111D));
        expect(dark.card, const Color(0xFF211C2E));
        expect(light.textPrimary, isNot(dark.textPrimary));
      },
    );

    test(
      'persists Light, Dark, and System theme modes in SharedPreferences',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        expect(container.read(themeModeProvider), ThemeMode.light);

        await container
            .read(themeModeProvider.notifier)
            .setThemeMode(ThemeMode.dark);
        expect(container.read(themeModeProvider), ThemeMode.dark);

        final hydrated = ProviderContainer();
        addTearDown(hydrated.dispose);
        hydrated.read(themeModeProvider);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(hydrated.read(themeModeProvider), ThemeMode.dark);

        await hydrated
            .read(themeModeProvider.notifier)
            .setThemeMode(ThemeMode.system);
        expect(hydrated.read(themeModeProvider), ThemeMode.system);
      },
    );

    testWidgets(
      'app adapts smoothly when switched between Light and Dark mode',
      (tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const AstromettApp(),
          ),
        );
        await tester.pumpAndSettle();

        var ctx = tester.element(find.text('Welcome back'));
        expect(Theme.of(ctx).brightness, Brightness.light);
        expect(ctx.astroColors.card, const Color(0xFFFFFFFF));

        await container
            .read(themeModeProvider.notifier)
            .setThemeMode(ThemeMode.dark);
        await tester.pumpAndSettle();

        ctx = tester.element(find.text('Welcome back'));
        expect(Theme.of(ctx).brightness, Brightness.dark);
        expect(ctx.astroColors.card, const Color(0xFF211C2E));
      },
    );

    testWidgets(
      'loading skeletons render cleanly in both Light and Dark themes',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.light,
            home: const Scaffold(
              body: Column(
                children: [ProfileCardSkeleton(), ListTileSkeleton()],
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(ProfileCardSkeleton), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.dark,
            home: const Scaffold(
              body: Column(
                children: [ProfileCardSkeleton(), ListTileSkeleton()],
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(ListTileSkeleton), findsOneWidget);
      },
    );
  });

  group('Authentication, Empty States & Router Guards', () {
    testWidgets('boots to LoginScreen with empty credentials & demo preview', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: AstromettApp()));
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Preview with Demo Profile'), findsOneWidget);
    });

    testWidgets(
      'demo preview signs in and shows clean empty states across mobile, tablet, and desktop',
      (tester) async {
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        tester.view.devicePixelRatio = 1.0;

        final container = ProviderContainer();
        addTearDown(container.dispose);

        tester.view.physicalSize = const Size(390, 844);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const AstromettApp(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Preview with Demo Profile'));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        expect(find.text('Your cosmic day'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('No matches yet.'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('No matches yet.'), findsOneWidget);

        // Tablet & Desktop widths
        tester.view.physicalSize = const Size(768, 1024);
        await tester.pumpAndSettle();
        expect(find.text('Your cosmic day'), findsOneWidget);

        tester.view.physicalSize = const Size(1280, 800);
        await tester.pumpAndSettle();
        expect(find.text('Admin Console'), findsNothing);

        // Verify empty states on Discover, Chats, Notifications, Astrologers, Compatibility
        container.read(appRouterProvider).go(RoutePaths.discover);
        await tester.pumpAndSettle();
        expect(find.text('No matches available yet.'), findsOneWidget);

        container.read(appRouterProvider).go(RoutePaths.chats);
        await tester.pumpAndSettle();
        expect(
          find.text('Your conversations will appear here.'),
          findsOneWidget,
        );

        container.read(appRouterProvider).go(RoutePaths.notifications);
        await tester.pumpAndSettle();
        expect(find.text("You're all caught up."), findsOneWidget);

        container.read(appRouterProvider).go(RoutePaths.astrologers);
        await tester.pumpAndSettle();
        expect(
          find.text('Astrologer profiles will appear here.'),
          findsOneWidget,
        );

        container
            .read(appRouterProvider)
            .go(RoutePaths.compatibilityPath('unknown'));
        await tester.pumpAndSettle();
        expect(
          find.text('Complete your profile to explore compatibility.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('blocks /admin route for member and allows admin role', (
      tester,
    ) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(1280, 800);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const AstromettApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Preview with Demo Profile'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      container.read(appRouterProvider).go(RoutePaths.admin);
      await tester.pumpAndSettle();
      expect(find.text('Admin Dashboard'), findsNothing);

      container.read(appRouterProvider).go(RoutePaths.accountSettings);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);

      await tester.tap(find.text('Admin'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Preview with Demo Profile'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(container.read(authProvider).isAdmin, isTrue);
      expect(find.text('Admin Console'), findsOneWidget);
      await tester.tap(find.text('Admin Console'));
      await tester.pumpAndSettle();
      expect(find.text('Admin Dashboard'), findsOneWidget);
    });
  });

  group('Validators', () {
    test('validates email, phone, password, and amount rules', () {
      expect(Validators.email('invalid'), isNotNull);
      expect(Validators.email('user@example.com'), isNull);
      expect(Validators.phone('123'), isNotNull);
      expect(Validators.phone('+919800000000'), isNull);
      expect(Validators.password('weak'), isNotNull);
      expect(Validators.password('Cosmic99'), isNull);
      expect(Validators.amount('50', min: 100), isNotNull);
      expect(Validators.amount('500', min: 100), isNull);
    });
  });

  group('ChatPermissionEvaluator (Section 5.4)', () {
    test('separates following from messaging permission', () {
      final target = DemoProfileFixture.demoUser.copyWith(
        messagingPermission: MessagingPermission.approvedRequests,
      );

      final decision = ChatPermissionEvaluator.evaluate(
        target: target,
        isTargetFollowingCurrentUser: true,
        isBlocked: false,
        hasExistingConversation: false,
        hasApprovedRequest: false,
      );

      expect(decision, MessagePermissionDecision.requiresRequest);
    });

    test('blocked users cannot initiate conversations', () {
      final target = DemoProfileFixture.demoUser.copyWith(
        messagingPermission: MessagingPermission.everyone,
      );

      final decision = ChatPermissionEvaluator.evaluate(
        target: target,
        isTargetFollowingCurrentUser: true,
        isBlocked: true,
        hasExistingConversation: true,
        hasApprovedRequest: true,
      );

      expect(decision, MessagePermissionDecision.blocked);
    });
  });

  group('AI Assistant Security & Consent (Section 5.7)', () {
    test(
      'personal chart context requires consent and decrements quota',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        expect(
          container.read(aiChatProvider).hasPersonalContextConsent,
          isFalse,
        );
        final initialQuota = container.read(aiChatProvider).remainingQuota;

        container
            .read(aiChatProvider.notifier)
            .updateSettings(hasPersonalContextConsent: true);
        await container
            .read(aiChatProvider.notifier)
            .askQuestion('What does my zodiac sign mean?');

        final state = container.read(aiChatProvider);
        expect(state.hasPersonalContextConsent, isTrue);
        expect(state.remainingQuota, initialQuota - 1);
        expect(state.activeSession.messages.last.isAiGenerated, isTrue);
      },
    );
  });

  group('Shop & Wallet Empty Start + Checkout Mechanics', () {
    test(
      'wallet starts at zero and tracks cash vs promotional balances separately',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        expect(container.read(walletProvider).cashBalance, 0);
        expect(container.read(walletProvider).promotionalBalance, 0);
        expect(container.read(walletProvider).transactions, isEmpty);

        container.read(walletProvider.notifier).addMoney(2000);
        container
            .read(walletProvider.notifier)
            .addPromotionalCredit(250, title: 'Test Promo');

        const testProduct = AstroProduct(
          id: 'test_item',
          name: 'Test Item',
          category: 'Test',
          priceInr: 1200,
          description: 'Test-only fixture',
          astrologicalBenefit: 'Test-only fixture',
          isCertified: true,
        );

        container.read(shopProvider.notifier).addToCart(testProduct);
        final placed = container
            .read(shopProvider.notifier)
            .placeOrder(paymentMethod: 'Astromett Wallet');

        expect(placed, isTrue);
        expect(container.read(walletProvider).cashBalance, 800);
        expect(container.read(walletProvider).promotionalBalance, 250);
      },
    );
  });
}
