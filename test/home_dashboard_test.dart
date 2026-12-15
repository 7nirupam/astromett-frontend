import 'package:astromett/app.dart';
import 'package:astromett/core/constants/route_paths.dart';
import 'package:astromett/core/routes/app_router.dart';
import 'package:astromett/core/theme/app_theme.dart';
import 'package:astromett/core/theme/theme_provider.dart';
import 'package:astromett/features/discover/providers/discover_provider.dart';
import 'package:astromett/features/home/screens/home_screen.dart';
import 'package:astromett/features/home/widgets/home_tokens.dart';
import 'package:astromett/models/birth_details.dart';
import 'package:astromett/models/user_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('New Stitch Home Dashboard', () {
    testWidgets(
      'renders Unified Superapp sections, empty states, and Light/Dark tokens across viewports',
      (tester) async {
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        tester.view.devicePixelRatio = 1.0;

        final container = ProviderContainer();
        addTearDown(container.dispose);

        // Mobile 390x844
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

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.text('Astromett'), findsOneWidget);
        expect(find.text('₹0'), findsOneWidget);
        expect(find.text('0 Tokens'), findsOneWidget);
        expect(find.text('Your cosmic day'), findsOneWidget);
        expect(find.text('Daily Cosmic Energy'), findsOneWidget);
        expect(find.text('Live sync ready'), findsOneWidget);
        expect(find.text('Read full transit insight'), findsOneWidget);
        expect(find.text('Match'), findsOneWidget);
        expect(find.text('Horoscope'), findsOneWidget);
        expect(find.text('Shop'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('No matches yet.'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('No matches yet.'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('No curated items yet.'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('No curated items yet.'), findsOneWidget);
        expect(find.text('Invite friends, earn reward tokens'), findsOneWidget);

        // Dark mode adaptation
        await container
            .read(themeModeProvider.notifier)
            .setThemeMode(ThemeMode.dark);
        await tester.pumpAndSettle();
        final darkTokens = HomeTokens.of(
          tester.element(find.byType(HomeScreen)),
        );
        expect(darkTokens.isDark, isTrue);
        expect(darkTokens.background, const Color(0xFF14111D));

        // Tablet 768x1024 and Desktop 1440x900
        tester.view.physicalSize = const Size(768, 1024);
        await tester.pumpAndSettle();
        expect(find.text('Your cosmic day'), findsOneWidget);

        tester.view.physicalSize = const Size(1440, 900);
        await tester.pumpAndSettle();
        expect(find.text('Your cosmic day'), findsOneWidget);

        // Quick action navigation check
        await tester.tap(find.text('Astrologer').first);
        await tester.pumpAndSettle();
        expect(
          find.text('Astrologer profiles will appear here.'),
          findsOneWidget,
        );

        container.read(appRouterProvider).go(RoutePaths.home);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Read full transit insight'));
        await tester.pumpAndSettle();
        expect(find.text('Daily Horoscope'), findsWidgets);
      },
    );

    testWidgets('renders populated matches grid when real profiles exist', (
      tester,
    ) async {
      final sampleMatch = UserProfile(
        id: 'match_1',
        fullName: 'Aarohi Deshmukh',
        age: 27,
        gender: 'Female',
        city: 'Pune',
        country: 'India',
        education: 'M.Des',
        profession: 'Architect',
        zodiacSign: 'Taurus',
        moonSign: 'Taurus',
        nakshatra: 'Rohini',
        marriageIntent: 'Marriage within 1 year',
        bio: 'Calm architectural planner.',
        interests: const ['Design'],
        compatibilityScore: 88,
        gunaScore: 29,
        birthDetails: BirthDetails(
          dateOfBirth: DateTime(1998, 5, 10),
          timeOfBirth: '07:15 AM',
          placeOfBirth: 'Pune, India',
          rashi: 'Vrishabha',
        ),
      );

      final container = ProviderContainer(
        overrides: [
          discoverProfilesSourceProvider.overrideWithValue([sampleMatch]),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(body: HomeScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aarohi, 27'), findsOneWidget);
      expect(find.text('Pune · Vrishabha'), findsOneWidget);
      expect(find.text('88% Insight'), findsOneWidget);
    });
  });
}
