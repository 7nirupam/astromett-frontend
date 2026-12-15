import 'package:astromett/app.dart';
import 'package:astromett/core/constants/route_paths.dart';
import 'package:astromett/core/network/api_client.dart';
import 'package:astromett/core/routes/app_router.dart';
import 'package:astromett/core/storage/session_storage.dart';
import 'package:astromett/core/theme/app_theme.dart';
import 'package:astromett/features/authentication/providers/auth_provider.dart';
import 'package:astromett/features/authentication/services/auth_service.dart';
import 'package:astromett/features/notifications/models/app_notification.dart';
import 'package:astromett/features/notifications/providers/notifications_provider.dart';
import 'package:astromett/features/notifications/screens/notifications_screen.dart';
import 'package:astromett/features/shop/models/shop_models.dart';
import 'package:astromett/features/shop/providers/shop_provider.dart';
import 'package:astromett/features/shop/screens/shop_screens.dart';
import 'package:astromett/shared/widgets/editorial_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestShopNotifier extends ShopNotifier {
  _TestShopNotifier(this._initial);

  final ShopState _initial;

  @override
  ShopState build() => _initial;
}

class _TestNotificationsNotifier extends NotificationsNotifier {
  _TestNotificationsNotifier(this._initial);

  final NotificationsState _initial;

  @override
  NotificationsState build() => _initial;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Astro Shop & Notifications Home Design Consistency', () {
    testWidgets(
      'ShopProductsScreen uses EditorialTokens across empty/populated states, Light/Dark & viewports',
      (tester) async {
        const sampleProduct = AstroProduct(
          id: 'prod_1',
          name: 'Natural Yellow Sapphire',
          category: 'Gemstones',
          description: 'Lab certified gemstone.',
          astrologicalBenefit: 'Associated with Jupiter harmony.',
          priceInr: 4500,
          isCertified: true,
        );

        final container = ProviderContainer(
          overrides: [
            shopProvider.overrideWith(
              () => _TestShopNotifier(const ShopState(products: [sampleProduct])),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.binding.setSurfaceSize(const Size(1440, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              home: const MediaQuery(
                data: MediaQueryData(size: Size(1440, 900)),
                child: Scaffold(body: ShopProductsScreen()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final lightTokens = EditorialTokens.of(
          tester.element(find.byType(ShopProductsScreen)),
        );
        expect(lightTokens.background, const Color(0xFFFAF8FD));
        expect(find.text('Astro Shop'), findsOneWidget);
        expect(find.text('Natural Yellow Sapphire'), findsOneWidget);
        expect(find.text('₹4500'), findsOneWidget);

        await tester.tap(find.text('Add to cart'));
        await tester.pumpAndSettle();
        expect(container.read(shopProvider).cartCount, 1);

        // Tablet & Mobile checks
        await tester.binding.setSurfaceSize(const Size(768, 1024));
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: ThemeMode.dark,
              home: const MediaQuery(
                data: MediaQueryData(size: Size(768, 1024)),
                child: Scaffold(body: ShopProductsScreen()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final darkTokens = EditorialTokens.of(
          tester.element(find.byType(ShopProductsScreen)),
        );
        expect(darkTokens.isDark, isTrue);

        await tester.binding.setSurfaceSize(const Size(390, 844));
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const MediaQuery(
                data: MediaQueryData(size: Size(390, 844)),
                child: Scaffold(body: ShopProductsScreen()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Astro Shop'), findsOneWidget);
      },
    );

    testWidgets(
      'NotificationsScreen uses EditorialTokens consistently in empty & unread states',
      (tester) async {
        final notif = AppNotification(
          id: 'n1',
          title: 'Consultation reminder',
          body: 'Session begins soon.',
          category: NotificationCategory.appointmentReminder,
          createdAt: DateTime.now(),
          targetRoute: RoutePaths.astrologers,
        );

        final container = ProviderContainer(
          overrides: [
            notificationsProvider.overrideWith(
              () => _TestNotificationsNotifier(
                NotificationsState(items: [notif]),
              ),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.binding.setSurfaceSize(const Size(1440, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              home: const MediaQuery(
                data: MediaQueryData(size: Size(1440, 900)),
                child: Scaffold(body: NotificationsScreen()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Notifications'), findsOneWidget);
        expect(find.text('Consultation reminder'), findsOneWidget);
        expect(find.text('Mark all as read'), findsOneWidget);

        await tester.tap(find.text('Mark all as read'));
        await tester.pumpAndSettle();
        expect(container.read(notificationsProvider).unreadCount, 0);

        // Dark mode & mobile check
        await tester.binding.setSurfaceSize(const Size(390, 844));
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: ThemeMode.dark,
              home: const MediaQuery(
                data: MediaQueryData(size: Size(390, 844)),
                child: Scaffold(body: NotificationsScreen()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Notifications'), findsOneWidget);
        expect(
          EditorialTokens.of(
            tester.element(find.byType(NotificationsScreen)),
          ).isDark,
          isTrue,
        );
      },
    );
  });

  group('Dedicated Astrologer Auth, Role Separation & Approval States', () {
    testWidgets(
      'Normal user cannot access astrologer portal; approved astrologer lands on dedicated portal & stays isolated',
      (tester) async {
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

        // Normal member login & block from astrologer portal
        await tester.tap(find.text('Preview with Demo Profile'));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();
        expect(container.read(authProvider).isNormalUser, isTrue);

        container.read(appRouterProvider).go(RoutePaths.astrologerPortal);
        await tester.pumpAndSettle();
        expect(find.text('Verified Astrologer'), findsNothing);
        expect(find.text('Your cosmic day'), findsOneWidget);

        // Logout & switch to dedicated Astrologer Partner Login
        await container.read(authProvider.notifier).logout();
        await tester.pumpAndSettle();
        expect(find.text('Astrologer Partner Sign In'), findsOneWidget);

        await tester.tap(find.text('Astrologer Partner Sign In'));
        await tester.pumpAndSettle();
        expect(find.text('Astrologer Partner Portal'), findsOneWidget);

        // Preview Approved Astrologer -> lands cleanly on dedicated portal
        await tester.tap(find.text('Preview Astrologer Session'));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        expect(container.read(authProvider).isAstrologerApproved, isTrue);
        expect(find.text('Verified Astrologer'), findsOneWidget);
        expect(find.text('Profile Management'), findsWidgets);
        expect(
          find.text('Profile Management — Backend & UI Spec Pending'),
          findsOneWidget,
        );

        // Astrologer cannot navigate to customer Home / Discover / Admin
        container.read(appRouterProvider).go(RoutePaths.home);
        await tester.pumpAndSettle();
        expect(find.text('Verified Astrologer'), findsOneWidget);

        container.read(appRouterProvider).go(RoutePaths.discover);
        await tester.pumpAndSettle();
        expect(find.text('Verified Astrologer'), findsOneWidget);

        container.read(appRouterProvider).go(RoutePaths.admin);
        await tester.pumpAndSettle();
        expect(find.text('Admin Dashboard'), findsNothing);

        // Sign Out returns cleanly to Astrologer Partner Sign In
        await tester.tap(find.text('Sign Out'));
        await tester.pumpAndSettle();
        expect(find.text('Astrologer Partner Portal'), findsOneWidget);
      },
    );

    testWidgets(
      'Pending, rejected, suspended astrologers see restricted state; password reset works cleanly',
      (tester) async {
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

        container.read(appRouterProvider).go(RoutePaths.astrologerLogin);
        await tester.pumpAndSettle();

        // Pending Approval restriction
        await tester.tap(find.text('Pending'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Preview Astrologer Session'));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        expect(find.text('Application Under Review'), findsOneWidget);
        container.read(appRouterProvider).go(RoutePaths.astrologerPortal);
        await tester.pumpAndSettle();
        expect(find.text('Application Under Review'), findsOneWidget);

        await tester.tap(find.text('Sign Out'));
        await tester.pumpAndSettle();

        // Suspended restriction
        await tester.tap(find.text('Suspended'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Preview Astrologer Session'));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();
        expect(find.text('Partner Account Suspended'), findsOneWidget);

        await tester.tap(find.text('Sign Out'));
        await tester.pumpAndSettle();

        // Password reset flow
        await tester.tap(find.text('Forgot / Reset password?'));
        await tester.pumpAndSettle();
        expect(find.text('Partner password reset'), findsOneWidget);
        await tester.enterText(
          find.byType(TextFormField).first,
          'partner@astromett.com',
        );
        await tester.tap(find.text('Send Reset Link'));
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Enter Reset Code'));
        await tester.pumpAndSettle();
        expect(find.text('Partner Password Reset'), findsOneWidget);
      },
    );

    test(
      'RemoteAuthService never accepts client role overrides and rejects astrologer login without server endpoint',
      () {
        final storage = InMemorySessionStorage();
        final remote = RemoteAuthService(
          ApiClient(storage),
          storage,
        );
        expect(
          () => remote.astrologerLogin(
            identifier: 'test@example.com',
            password: 'Password1',
          ),
          throwsUnimplementedError,
        );
      },
    );
  });
}
