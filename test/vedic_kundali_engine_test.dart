import 'package:astromett/core/theme/app_theme.dart';
import 'package:astromett/features/astrology/engine/birthplace_resolver.dart';
import 'package:astromett/features/astrology/engine/vedic_kundali_engine.dart';
import 'package:astromett/features/astrology/models/kundali_models.dart';
import 'package:astromett/features/astrology/providers/kundali_provider.dart';
import 'package:astromett/features/astrology/screens/kundali_screen.dart';
import 'package:astromett/features/astrology/widgets/north_indian_kundali_chart.dart';
import 'package:astromett/features/authentication/providers/auth_provider.dart';
import 'package:astromett/models/birth_details.dart';
import 'package:astromett/services/demo_profile_fixture.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Birthplace & Historical Timezone Resolution', () {
    test('Converts local historical timestamps to exact UTC including DST transitions', () {
      // IST Standard Time (Pune 1998-10-14 06:45 -> UTC+05:30 -> 01:15Z)
      final ist = HistoricalTimezoneResolver.toUtc(
        localDate: DateTime(1998, 10, 14),
        hour24: 6,
        minute: 45,
        second: 0,
        ianaTimezone: 'Asia/Kolkata',
      );
      expect(ist.utcOffsetMinutes, 330);
      expect(ist.isDstActive, isFalse);
      expect(ist.utcDateTime, DateTime.utc(1998, 10, 14, 1, 15));

      // WWII India War Time (Mumbai 1943-06-15 14:00 -> UTC+06:30)
      final ww2 = HistoricalTimezoneResolver.toUtc(
        localDate: DateTime(1943, 6, 15),
        hour24: 14,
        minute: 0,
        second: 0,
        ianaTimezone: 'Asia/Kolkata',
      );
      expect(ww2.utcOffsetMinutes, 390);
      expect(ww2.isDstActive, isTrue);

      // New York Summer EDT (1992-07-04 14:30 -> UTC-04:00 -> 18:30Z)
      final edt = HistoricalTimezoneResolver.toUtc(
        localDate: DateTime(1992, 7, 4),
        hour24: 14,
        minute: 30,
        second: 0,
        ianaTimezone: 'America/New_York',
      );
      expect(edt.utcOffsetMinutes, -240);
      expect(edt.isDstActive, isTrue);
      expect(edt.utcDateTime, DateTime.utc(1992, 7, 4, 18, 30));

      // New York Winter EST (1992-01-15 14:30 -> UTC-05:00 -> 19:30Z)
      final est = HistoricalTimezoneResolver.toUtc(
        localDate: DateTime(1992, 1, 15),
        hour24: 14,
        minute: 30,
        second: 0,
        ianaTimezone: 'America/New_York',
      );
      expect(est.utcOffsetMinutes, -300);
      expect(est.isDstActive, isFalse);
      expect(est.utcDateTime, DateTime.utc(1992, 1, 15, 19, 30));
    });

    test('Flags ambiguous city names without guessing coordinates', () {
      final res = BirthplaceResolver.resolve(
        BirthDetails(
          dateOfBirth: DateTime(1996, 5, 10),
          timeOfBirth: '09:30 AM',
          placeOfBirth: 'Hyderabad',
        ),
      );
      expect(res.status, BirthplaceResolutionStatus.ambiguous);
      expect(res.resolved, isNull);
      expect(res.candidates.length, 2);
      expect(
        res.candidates.map((c) => c.country),
        containsAll(['India', 'Pakistan']),
      );
    });
  });

  group('Vedic Kundali Astronomical Benchmark Verification', () {
    test('Matches 1947-08-15 00:00 IST New Delhi Independence chart & D9/Dasha/Panchang', () {
      final chart = VedicKundaliEngine.generateKundali(
        ownerName: 'Benchmark 1947',
        birthDetails: BirthDetails(
          dateOfBirth: DateTime(1947, 8, 15),
          timeOfBirth: '00:00',
          placeOfBirth: 'New Delhi, Delhi, India',
        ),
      );

      expect(chart.validationStatus, BirthDataValidationStatus.completeExact);
      expect(chart.hasAccurateLagnaAndHouses, isTrue);
      expect(chart.ayanamsaValueDeg, closeTo(23.119, 0.01));
      expect(chart.lagnaSanskrit, 'Vrishabha');
      expect(chart.lagnaLongitudeDeg, closeTo(37.73, 0.25));

      KundaliPlanetPosition planet(VedicPlanet p) =>
          chart.planets.firstWhere((e) => e.planet == p);

      expect(planet(VedicPlanet.sun).rashiSanskrit, 'Karka');
      expect(planet(VedicPlanet.sun).degreeInSign, closeTo(27.99, 0.2));
      expect(planet(VedicPlanet.moon).rashiSanskrit, 'Karka');
      expect(planet(VedicPlanet.moon).nakshatraName, 'Pushya');
      expect(planet(VedicPlanet.moon).pada, 1);
      expect(planet(VedicPlanet.mercury).rashiSanskrit, 'Karka');
      expect(planet(VedicPlanet.venus).rashiSanskrit, 'Karka');
      expect(planet(VedicPlanet.saturn).rashiSanskrit, 'Karka');
      expect(planet(VedicPlanet.mars).rashiSanskrit, 'Mithuna');
      expect(planet(VedicPlanet.jupiter).rashiSanskrit, 'Tula');
      expect(planet(VedicPlanet.rahu).rashiSanskrit, 'Vrishabha');
      expect(planet(VedicPlanet.rahu).isRetrograde, isTrue);
      expect(planet(VedicPlanet.ketu).rashiSanskrit, 'Vrishchika');

      // House 1 has Rahu; House 3 (Karka from Vrishabha) has 5 planets
      expect(chart.d1Chart!.houses[0].rashiSanskrit, 'Vrishabha');
      expect(chart.d1Chart!.houses[2].rashiSanskrit, 'Karka');
      expect(chart.d1Chart!.houses[2].planets.length, 5);
      expect(chart.d9Chart, isNotNull);

      // Pushya begins in Saturn Mahadasha
      expect(chart.dashaTimeline.startingLord, 'Saturn');
      expect(chart.dashaTimeline.mahadashas.length, 9);

      // Panchang checks (Friday = Shukravara, Chaturdashi, Krishna Paksha)
      expect(chart.birthPanchang.varaName, contains('Shukravara'));
      expect(chart.birthPanchang.paksha, 'Krishna Paksha');
      expect(chart.birthPanchang.sunriseLocal, contains('AM'));
      expect(chart.birthPanchang.sunsetLocal, contains('PM'));
    });

    test('Never fabricates Lagna or Houses when birth time is missing', () {
      final chart = VedicKundaliEngine.generateKundali(
        ownerName: 'Missing Time',
        birthDetails: BirthDetails(
          dateOfBirth: DateTime(1998, 10, 14),
          timeOfBirth: 'Unknown',
          placeOfBirth: 'Pune, Maharashtra, India',
          timeAccuracy: BirthTimeAccuracy.unknown,
        ),
      );

      expect(chart.validationStatus, BirthDataValidationStatus.incompleteMissingTime);
      expect(chart.hasAccurateLagnaAndHouses, isFalse);
      expect(chart.lagnaSanskrit, isNull);
      expect(chart.d1Chart, isNull);
      expect(chart.d9Chart, isNull);
      expect(chart.planets.length, 9);
      expect(chart.planets.every((p) => p.houseNumber == 0), isTrue);
    });

    test('Shifts sidereal degrees cleanly when switching Ayanamsa systems', () {
      final bd = BirthDetails(
        dateOfBirth: DateTime(1998, 10, 14),
        timeOfBirth: '06:45 AM',
        placeOfBirth: 'Pune, Maharashtra, India',
      );
      final lahiri = VedicKundaliEngine.generateKundali(
        ownerName: 'Ayanamsa Test',
        birthDetails: bd,
        settings: const KundaliSettings(ayanamsa: AyanamsaSystem.lahiri),
      );
      final raman = VedicKundaliEngine.generateKundali(
        ownerName: 'Ayanamsa Test',
        birthDetails: bd,
        settings: const KundaliSettings(ayanamsa: AyanamsaSystem.raman),
      );
      expect(
        (raman.ayanamsaValueDeg - lahiri.ayanamsaValueDeg).abs(),
        closeTo(1.446, 0.01),
      );
    });
  });

  group('Kundali Caching & Invalidation Provider', () {
    test('Reuses cached chart and invalidates automatically when birth data changes', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container
          .read(authProvider.notifier)
          .updateCurrentUser(DemoProfileFixture.demoUser);

      final first = container.read(kundaliProvider);
      expect(first.chart, isNotNull);
      expect(first.horoscope, isNotNull);
      expect(first.calculationCount, 1);

      // Re-reading without changes returns the exact cached chart instance
      final second = container.read(kundaliProvider);
      expect(identical(second.chart, first.chart), isTrue);
      expect(second.calculationCount, 1);

      // Changing birth time invalidates cache & recalculates
      container.read(kundaliProvider.notifier).saveVerifiedBirthDetails(
            dateOfBirth: DateTime(1998, 10, 14),
            timeOfBirth: '06:45 AM',
            placeOfBirth: 'Pune, Maharashtra, India',
            timeAccuracy: BirthTimeAccuracy.exact,
          );
      final afterEdit = container.read(kundaliProvider);
      expect(afterEdit.calculationCount, 2);
      expect(afterEdit.activeCacheKey, isNot(equals(first.activeCacheKey)));
      expect(afterEdit.chart!.resolvedPlaceLabel, 'Pune, Maharashtra, India');
    });
  });

  group('Kundali UI, North Indian Chart & Responsive Verification', () {
    testWidgets('KundaliScreen renders all tabs & North Indian chart in Desktop Light & Mobile Dark', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(authProvider.notifier).updateCurrentUser(
            DemoProfileFixture.demoUser.copyWith(
              birthDetails: BirthDetails(
                dateOfBirth: DateTime(1998, 10, 14),
                timeOfBirth: '06:45 AM',
                placeOfBirth: 'Pune, Maharashtra, India',
                timeAccuracy: BirthTimeAccuracy.exact,
              ),
            ),
          );

      // 1. Desktop Light Mode (1440 x 900)
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.light,
            home: const MediaQuery(
              data: MediaQueryData(size: Size(1440, 900)),
              child: KundaliScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NorthIndianKundaliChart), findsOneWidget);
      expect(find.text('Lagna Kundali (D1 Rashi)'), findsOneWidget);
      expect(find.text('ॐ'), findsOneWidget);
      expect(find.text('Asc'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Switch to D9 Navamsa
      await tester.tap(find.text('D9 Navamsa'));
      await tester.pumpAndSettle();
      expect(find.text('Navamsa Kundali (D9)'), findsOneWidget);

      // Visit Planetary Positions, Dasha, Horoscope, Daily Panchang tabs
      await tester.tap(find.text('Planetary Positions'));
      await tester.pumpAndSettle();
      expect(find.text('Sidereal Planetary Ephemeris'), findsOneWidget);

      await tester.tap(find.text('Dasha & Predictions'));
      await tester.pumpAndSettle();
      expect(find.text('Active Vimshottari Dasha Period'), findsOneWidget);

      await tester.tap(find.text('Horoscope'));
      await tester.pumpAndSettle();
      expect(find.text('Personalized Life Areas'), findsOneWidget);
      expect(find.text('Love & Relationship Compatibility'), findsOneWidget);

      await tester.tap(find.text('Daily Panchang'));
      await tester.pumpAndSettle();
      expect(find.text('Daily Panchang (Today)'), findsOneWidget);

      // 2. Mobile Dark Mode (390 x 844)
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
              child: KundaliScreen(key: ValueKey('mobile_dark')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NorthIndianKundaliChart), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
