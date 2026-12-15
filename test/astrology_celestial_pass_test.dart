import 'package:astromett/core/theme/app_theme.dart';
import 'package:astromett/features/astrologer/models/astrologer_models.dart';
import 'package:astromett/features/astrologer/providers/astrologer_provider.dart';
import 'package:astromett/features/astrologer/screens/astrologer_list_screen.dart';
import 'package:astromett/features/astrology/models/astrology_models.dart';
import 'package:astromett/features/astrology/providers/astrology_provider.dart';
import 'package:astromett/features/astrology/screens/astrology_hub_screen.dart';
import 'package:astromett/features/astrology/screens/astrology_subscreens.dart';
import 'package:astromett/features/authentication/providers/auth_provider.dart';
import 'package:astromett/features/authentication/screens/onboarding_screen.dart';
import 'package:astromett/features/celestial_pass/models/celestial_pass_state.dart';
import 'package:astromett/features/celestial_pass/providers/celestial_pass_provider.dart';
import 'package:astromett/features/home/screens/home_screen.dart';
import 'package:astromett/features/profile/widgets/rashi_metadata.dart';
import 'package:astromett/models/birth_details.dart';
import 'package:astromett/services/demo_profile_fixture.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _PopulatedTestAstrologyNotifier extends AstrologyNotifier {
  @override
  AstrologyState build() => const AstrologyState(
    horoscopes: [
      DailyHoroscope(
        sign: 'Taurus',
        element: 'Earth',
        loveInsight: 'Test-only Taurus daily insight.',
        weeklyInsight: 'Test-only Taurus weekly insight.',
        monthlyInsight: 'Test-only Taurus monthly insight.',
        careerInsight: 'Test-only career guidance.',
        mindfulTip: 'Test-only calm reflection.',
        luckyColor: 'Ivory',
        luckyNumber: 6,
        luckyWindow: '4–6 PM',
        mood: 'Grounded',
      ),
    ],
    events: [
      CosmicEvent(
        title: 'Test Venus Transit',
        dateLabel: 'Today',
        category: 'Transit',
        description: 'Test-only transit event.',
      ),
    ],
  );
}

class _MultiSignAstrologyNotifier extends AstrologyNotifier {
  @override
  AstrologyState build() => const AstrologyState(
    horoscopes: [
      DailyHoroscope(
        sign: 'Libra',
        element: 'Air',
        loveInsight: 'Solar Libra insight.',
        weeklyInsight: 'Solar Libra weekly.',
        monthlyInsight: 'Solar Libra monthly.',
        careerInsight: 'Solar career.',
        mindfulTip: 'Solar tip.',
        luckyColor: 'Silver',
        luckyNumber: 3,
        luckyWindow: '10–11 AM',
        mood: 'Balanced',
      ),
      DailyHoroscope(
        sign: 'Taurus',
        element: 'Earth',
        loveInsight: 'Moon Vrishabha insight.',
        weeklyInsight: 'Moon Vrishabha weekly.',
        monthlyInsight: 'Moon Vrishabha monthly.',
        careerInsight: 'Moon career.',
        mindfulTip: 'Moon tip.',
        luckyColor: 'Ivory',
        luckyNumber: 6,
        luckyWindow: '4–6 PM',
        mood: 'Grounded',
      ),
    ],
  );
}

class _ActiveTestPassNotifier extends CelestialPassNotifier {
  @override
  CelestialPassState build() => const CelestialPassState(
    isActive: true,
    isBillingAvailable: true,
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('RashiMetadata.sunSignForDate derives solar Sun sign accurately', () {
    expect(RashiMetadata.sunSignForDate(DateTime(1998, 10, 14)), 'Libra');
    expect(RashiMetadata.sunSignForDate(DateTime(1997, 8, 14)), 'Leo');
    expect(RashiMetadata.sunSignForDate(DateTime(1995, 1, 5)), 'Capricorn');
    expect(RashiMetadata.sunSignForDate(DateTime(1995, 3, 25)), 'Aries');
  });

  testWidgets(
    'OnboardingScreen preserves Sun sign separation and BirthTimeAccuracy.unknown',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container
          .read(authProvider.notifier)
          .updateCurrentUser(DemoProfileFixture.demoUser);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MediaQuery(
              data: MediaQueryData(size: Size(390, 844)),
              child: OnboardingScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text("I don't know"));
      await tester.pump();
      await tester.tap(find.text('Continue to Rashi'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Meena'));
      await tester.pump();
      await tester.tap(find.text('Continue to Intentions'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Enter Astromett Home'));
      await tester.pumpAndSettle();

      final saved = container.read(authProvider).currentUser!;
      expect(saved.birthDetails.rashi, 'Meena');
      expect(saved.moonSign, 'Pisces');
      expect(saved.zodiacSign, 'Libra'); // Derived from 14 Oct 1998, NOT overwritten
      expect(saved.birthDetails.timeAccuracy, BirthTimeAccuracy.unknown);
      expect(saved.birthDetails.isChartVerified, isFalse);
    },
  );

  testWidgets(
    'DailyHoroscopeScreen & CelestialPassSheet show empty-ready state & disabled billing when mock',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container
          .read(authProvider.notifier)
          .updateCurrentUser(DemoProfileFixture.demoUser);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: const MediaQuery(
              data: MediaQueryData(size: Size(390, 844)),
              child: Scaffold(body: DailyHoroscopeScreen()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Daily Horoscope'), findsOneWidget);
      expect(find.text('Vrishabha (Yours)'), findsOneWidget);
      expect(find.text('No Vrishabha daily horoscope yet.'), findsOneWidget);
      expect(find.text('Deepen your cosmic insights'), findsOneWidget);
      expect(find.text('₹499'), findsNothing);

      // Open Celestial Pass modal cleanly without fake wallet payment
      await tester.tap(find.text('Pass'));
      await tester.pumpAndSettle();

      expect(find.text('Upgrade to Celestial Pass'), findsOneWidget);
      expect(find.text('Subscription Checkout Unavailable Yet'), findsOneWidget);
      expect(find.textContaining('₹0'), findsWidgets);
    },
  );

  testWidgets(
    'AstrologyHubScreen renders populated Stitch overview metrics, transits & dark mode cleanly',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          astrologyProvider.overrideWith(_PopulatedTestAstrologyNotifier.new),
        ],
      );
      addTearDown(container.dispose);
      container
          .read(authProvider.notifier)
          .updateCurrentUser(DemoProfileFixture.demoUser);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.dark,
            home: const MediaQuery(
              data: MediaQueryData(size: Size(1440, 900)),
              child: Scaffold(body: AstrologyHubScreen()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Vrishabha Rashi Overview'), findsOneWidget);
      expect(find.text('Grounded'), findsOneWidget);
      expect(find.text('4–6 PM'), findsOneWidget);
      expect(find.text('Earth'), findsOneWidget);
      expect(find.text('Test Venus Transit'), findsOneWidget);

      await tester.tap(find.text('Save insight'));
      await tester.pump();
      expect(find.text('Saved'), findsOneWidget);
    },
  );

  testWidgets('CosmicCalendarScreen displays current year and real month days', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(768, 1024));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MediaQuery(
            data: MediaQueryData(size: Size(768, 1024)),
            child: Scaffold(body: CosmicCalendarScreen()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('${now.year}'), findsWidgets);
    expect(find.text('$daysInMonth'), findsOneWidget);
  });

  test('BirthDetails defaults manglikStatus to Unverified and resets on clearDerived', () {
    final bd = BirthDetails(
      dateOfBirth: DateTime(1998, 10, 14),
      timeOfBirth: '06:00 AM',
      placeOfBirth: 'Bengaluru, India',
    );
    expect(bd.manglikStatus, 'Unverified');
    expect(bd.isChartVerified, isFalse);

    final verified = bd.copyWith(
      manglikStatus: 'Non-Manglik',
      ascendant: 'Tula',
      isChartVerified: true,
    );
    final cleared = verified.copyWith(clearDerived: true);
    expect(cleared.manglikStatus, 'Unverified');
    expect(cleared.ascendant, isNull);
    expect(cleared.isChartVerified, isFalse);
  });

  test('AstrologyNotifier.refreshFeed reports offline backend instead of silent sync', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(astrologyProvider.notifier).refreshFeed();
    final state = container.read(astrologyProvider);
    expect(state.isLoading, isFalse);
    expect(state.errorMessage, isNotNull);
    expect(state.horoscopes, isEmpty);
  });

  testWidgets('HomeScreen prioritizes Moon Rashi over Solar zodiacSign cleanly', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final container = ProviderContainer(
      overrides: [
        astrologyProvider.overrideWith(_MultiSignAstrologyNotifier.new),
      ],
    );
    addTearDown(container.dispose);
    container
        .read(authProvider.notifier)
        .updateCurrentUser(DemoProfileFixture.demoUser);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MediaQuery(
            data: MediaQueryData(size: Size(390, 844)),
            child: Scaffold(body: HomeScreen()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Moon Vrishabha insight.'), findsOneWidget);
    expect(find.text('Lucky: 4–6 PM'), findsOneWidget);
  });

  testWidgets('AstrologerListScreen renders Stitch Editorial layout and pass discount only when verified', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    const testAstro = AstrologerProfile(
      id: 'astro_test_1',
      name: 'Test Jyotish',
      specialty: 'Vedic & Kundali Milan',
      languages: ['English', 'Hindi'],
      experienceYears: 12,
      rating: 4.9,
      consultationsCount: 120,
      feePerSession: 500,
      isAvailableNow: true,
      bio: 'Test astrologer profile.',
    );

    final unsubContainer = ProviderContainer(
      overrides: [
        astrologerProvider.overrideWith(
          () => _PopulatedTestAstrologerNotifier(testAstro),
        ),
      ],
    );
    addTearDown(unsubContainer.dispose);
    expect(
      unsubContainer.read(astrologerProvider.notifier).effectiveFeeFor(500),
      500,
    );

    final passContainer = ProviderContainer(
      overrides: [
        celestialPassProvider.overrideWith(_ActiveTestPassNotifier.new),
        astrologerProvider.overrideWith(
          () => _PopulatedTestAstrologerNotifier(testAstro),
        ),
      ],
    );
    addTearDown(passContainer.dispose);
    expect(
      passContainer.read(astrologerProvider.notifier).effectiveFeeFor(500),
      425,
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: passContainer,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MediaQuery(
            data: MediaQueryData(size: Size(390, 844)),
            child: Scaffold(body: AstrologerListScreen()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Consult an astrologer'), findsOneWidget);
    expect(find.text('Test Jyotish'), findsOneWidget);
    expect(find.text('₹425'), findsOneWidget);
    expect(find.text('15% Celestial Pass savings applied'), findsOneWidget);
  });
}

class _PopulatedTestAstrologerNotifier extends AstrologerNotifier {
  _PopulatedTestAstrologerNotifier(this._astro);
  final AstrologerProfile _astro;

  @override
  AstrologerState build() => AstrologerState(astrologers: [_astro]);
}
