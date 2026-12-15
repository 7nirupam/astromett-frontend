import 'package:astromett/core/theme/app_theme.dart';
import 'package:astromett/features/authentication/providers/auth_provider.dart';
import 'package:astromett/features/authentication/screens/onboarding_screen.dart';
import 'package:astromett/features/compatibility/screens/compatibility_screen.dart';
import 'package:astromett/features/discover/providers/discover_provider.dart';
import 'package:astromett/features/discover/screens/profile_detail_screen.dart';
import 'package:astromett/features/notifications/providers/notifications_provider.dart';
import 'package:astromett/features/profile/screens/profile_screens.dart';
import 'package:astromett/models/app_enums.dart';
import 'package:astromett/models/birth_details.dart';
import 'package:astromett/models/user_profile.dart';
import 'package:astromett/services/demo_profile_fixture.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  final testPartner = UserProfile(
    id: 'test_partner_1',
    fullName: 'Test Partner',
    age: 27,
    gender: 'Woman',
    city: 'Bengaluru',
    country: 'India',
    education: 'M.Des',
    profession: 'Product Designer',
    zodiacSign: 'Gemini',
    moonSign: 'Taurus',
    nakshatra: 'Rohini',
    marriageIntent: 'Marriage within 1 year',
    bio: 'Test-only bio for compatibility widget verification.',
    interests: const ['Design', 'Classical music'],
    compatibilityScore: 86,
    gunaScore: 28.0,
    email: 'partner@test.local',
    phone: '+910000000001',
    role: UserRole.user,
    verificationStatus: VerificationStatus.verified,
    isPrivateProfile: false,
    messagingPermission: MessagingPermission.everyone,
    showOnlineStatus: false,
    showBirthTimeToFollowers: false,
    isOnline: false,
    followersCount: 12,
    followingCount: 9,
    avatarSeed: 0xFF724AA4,
    birthDetails: BirthDetails(
      dateOfBirth: DateTime(1999, 6, 4),
      timeOfBirth: '08:15 AM',
      placeOfBirth: 'Bengaluru, India',
      nakshatra: 'Rohini',
      rashi: 'Vrishabha',
    ),
  );

  testWidgets(
    'MyProfileScreen mobile renders Stitch shortcuts & quick toggles wired to real state',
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
            darkTheme: AppTheme.darkTheme,
            home: const MediaQuery(
              data: MediaQueryData(size: Size(390, 844)),
              child: Scaffold(body: MyProfileScreen()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Profile & Settings'), findsOneWidget);
      expect(find.text('Upgrade to Celestial Pass'), findsOneWidget);
      expect(find.text('Wallet & Transactions'), findsOneWidget);
      expect(find.text('Refer & Earn Tokens'), findsOneWidget);
      expect(find.text('0 Tokens'), findsOneWidget);
      expect(find.text('Order History & Tracking'), findsOneWidget);
      expect(find.text('Daily horoscope alerts'), findsOneWidget);
      expect(find.text('Hide exact birth time on profile'), findsOneWidget);
      expect(find.text('Sign Out'), findsOneWidget);

      await tester.ensureVisible(find.text('Daily horoscope alerts'));
      await tester.tap(find.text('Daily horoscope alerts'));
      await tester.pump();
      expect(
        container.read(notificationsProvider).preferences.matchesAndAstrology,
        isFalse,
      );
    },
  );

  testWidgets(
    'OnboardingScreen renders 3-step Stitch Birth & Rashi wizard and updates currentUser',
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
              child: OnboardingScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Step 1 of 3 · Birth Details'), findsOneWidget);
      expect(find.text('Your birth blueprint'), findsOneWidget);
      expect(find.text('Continue to Rashi'), findsOneWidget);

      await tester.tap(find.text("I don't know"));
      await tester.pump();
      await tester.tap(find.text('Continue to Rashi'));
      await tester.pumpAndSettle();

      expect(find.text('Step 2 of 3 · Rashi Selection'), findsOneWidget);
      expect(find.text('Select your Rashi'), findsOneWidget);
      expect(find.text('Meena'), findsOneWidget);

      await tester.tap(find.text('Meena'));
      await tester.pump();
      await tester.tap(find.text('Continue to Intentions'));
      await tester.pumpAndSettle();

      expect(find.text('Step 3 of 3 · Intentions'), findsOneWidget);
      expect(find.text('Your intentions & vibe'), findsOneWidget);

      await tester.tap(find.text('Mindfulness'));
      await tester.pump();
      await tester.tap(find.text('Enter Astromett Home'));
      await tester.pumpAndSettle();

      final saved = container.read(authProvider).currentUser!;
      expect(saved.birthDetails.rashi, 'Meena');
      expect(saved.birthDetails.timeOfBirth, 'Unknown');
      expect(saved.interests, contains('Mindfulness'));
    },
  );

  testWidgets(
    'ProfileDetailScreen & CompatibilityScreen render Stitch 4-axis breakdown & keep birth time private',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          discoverProfilesSourceProvider.overrideWithValue([testPartner]),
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
            home: MediaQuery(
              data: const MediaQueryData(size: Size(1440, 900)),
              child: Scaffold(
                body: ProfileDetailScreen(userId: testPartner.id),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Profile & Compatibility'), findsOneWidget);
      expect(find.text('Test Partner, 27'), findsOneWidget);
      expect(find.text('Sun: Mithuna · Moon: Vrishabha'), findsOneWidget);
      expect(find.text('86% Insight'), findsOneWidget);
      expect(find.text('Compatibility insights'), findsOneWidget);
      expect(find.text('Emotional'), findsOneWidget);
      expect(find.text('Intellectual'), findsOneWidget);
      expect(find.text('Physical'), findsOneWidget);
      expect(find.text('Spiritual'), findsOneWidget);
      expect(find.text('Want a deeper Kundali Milan?'), findsOneWidget);
      expect(find.text('Hidden (Private)'), findsOneWidget);
      expect(find.text('08:15 AM'), findsNothing);
      expect(find.text('Start Chat'), findsOneWidget);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: MediaQuery(
              data: const MediaQueryData(size: Size(390, 844)),
              child: Scaffold(
                body: CompatibilityScreen(userId: testPartner.id),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Compatibility · Test Partner'), findsOneWidget);
      expect(find.text('Key Strengths'), findsOneWidget);
      expect(find.text('Possible Differences'), findsOneWidget);
    },
  );
}
