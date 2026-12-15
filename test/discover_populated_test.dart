import 'package:astromett/core/theme/app_theme.dart';
import 'package:astromett/features/discover/providers/discover_provider.dart';
import 'package:astromett/features/discover/screens/discover_screen.dart';
import 'package:astromett/features/follow/providers/follow_provider.dart';
import 'package:astromett/features/notifications/models/app_notification.dart';
import 'package:astromett/features/notifications/providers/notifications_provider.dart';
import 'package:astromett/models/app_enums.dart';
import 'package:astromett/models/birth_details.dart';
import 'package:astromett/models/user_profile.dart';
import 'package:astromett/shared/widgets/editorial_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _sampleProfiles = <UserProfile>[
  UserProfile(
    id: 'test-match-1',
    fullName: 'Test Match One',
    age: 27,
    gender: 'Female',
    city: 'Pune',
    country: 'India',
    education: 'M.Des, NID',
    profession: 'UX Researcher',
    zodiacSign: 'Libra',
    moonSign: 'Taurus',
    nakshatra: 'Rohini',
    marriageIntent: 'Marriage within 1 year',
    bio: 'Aligned on family values and calm thoughtful weekends.',
    interests: const ['Travel', 'Classical music', 'Trekking'],
    compatibilityScore: 86,
    gunaScore: 29.0,
    birthDetails: BirthDetails(
      dateOfBirth: DateTime(1999, 5, 14),
      timeOfBirth: '08:15 AM',
      placeOfBirth: 'Pune',
      rashi: 'Vrishabha',
    ),
    verificationStatus: VerificationStatus.verified,
  ),
  UserProfile(
    id: 'test-match-2',
    fullName: 'Test Match Two',
    age: 29,
    gender: 'Male',
    city: 'Bengaluru',
    country: 'India',
    education: 'B.Tech, IIIT',
    profession: 'Software Engineer',
    zodiacSign: 'Gemini',
    moonSign: 'Aquarius',
    nakshatra: 'Swati',
    marriageIntent: 'Serious matchmaking',
    bio: 'Steady mutual respect and patience.',
    interests: const ['Classical music', 'Travel', 'Cycling'],
    compatibilityScore: 81,
    gunaScore: 27.0,
    birthDetails: BirthDetails(
      dateOfBirth: DateTime(1997, 6, 3),
      timeOfBirth: '11:20 AM',
      placeOfBirth: 'Bengaluru',
    ),
    verificationStatus: VerificationStatus.verified,
  ),
];

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget wrapDiscover({
    required Size size,
    List<UserProfile> profiles = const [],
    ThemeMode themeMode = ThemeMode.light,
    ProviderContainer? container,
  }) {
    final child = MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: const Scaffold(body: DiscoverScreen()),
      ),
    );
    if (container != null) {
      return UncontrolledProviderScope(container: container, child: child);
    }
    return ProviderScope(
      overrides: [discoverProfilesSourceProvider.overrideWithValue(profiles)],
      child: child,
    );
  }

  testWidgets(
    'Discover empty state renders Stitch Match discovery, Cosmic Matches & Notification panel',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(wrapDiscover(size: const Size(1440, 900)));
      await tester.pump();

      expect(find.text('Matches'), findsOneWidget);
      expect(find.text('0 Tokens'), findsOneWidget);
      expect(find.text('No matches available yet.'), findsOneWidget);
      expect(find.text('Adjust filters'), findsOneWidget);
      expect(find.text('Showing 0 verified profiles'), findsOneWidget);

      // Interactive Notification Bell popover empty state
      await tester.tap(find.byTooltip('Notifications'));
      await tester.pumpAndSettle();
      expect(find.text("You're all caught up."), findsOneWidget);
      expect(find.text('View all notifications'), findsOneWidget);
      await tester.tap(find.byTooltip('Close notifications'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cosmic Matches'));
      await tester.pumpAndSettle();

      expect(find.text('No calculated matches yet.'), findsOneWidget);
      expect(find.text('Add birth details'), findsOneWidget);
    },
  );

  testWidgets(
    'Discover populated desktop, Stitch cards, Discovery preferences, Cosmic matches & Pass/Match modal',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          discoverProfilesSourceProvider.overrideWithValue(_sampleProfiles),
        ],
      );
      addTearDown(container.dispose);

      // Make Test Match One a mutual follower so Chat/Match triggers the Match modal cleanly
      final followNotifier = container.read(followProvider.notifier);
      followNotifier.toggleFollow(_sampleProfiles.first);
      followNotifier.acceptIncomingRequest(_sampleProfiles.first.id);

      // Also add one real notification to verify Mark all read inside popover
      container.read(notificationsProvider.notifier).state = NotificationsState(
        items: [
          AppNotification(
            id: 'n_1',
            title: 'Compatibility Insight',
            body: 'New natal overview ready.',
            category: NotificationCategory.matchAlert,
            createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
            targetRoute: '/discover',
          ),
        ],
      );

      await tester.pumpWidget(
        wrapDiscover(
          size: const Size(1440, 900),
          profiles: _sampleProfiles,
          container: container,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Showing 2 of 2 verified profiles'), findsOneWidget);
      expect(find.text('Test Match One, 27'), findsOneWidget);
      expect(find.text('Vrishabha Rashi'), findsOneWidget);
      expect(find.text('86% Insight'), findsOneWidget);
      expect(find.text('Pass'), findsNWidgets(2));
      expect(find.text('View Profile'), findsNWidgets(2));
      expect(find.text('Like'), findsOneWidget);
      expect(find.text('Chat'), findsOneWidget);

      // Notification popover mark-all-read
      await tester.tap(find.byTooltip('Notifications'));
      await tester.pumpAndSettle();
      expect(find.text('Compatibility Insight'), findsOneWidget);
      await tester.tap(find.text('Mark all read'));
      await tester.pumpAndSettle();
      expect(container.read(notificationsProvider).unreadCount, 0);
      await tester.tap(find.byTooltip('Close notifications'));
      await tester.pumpAndSettle();

      // Open collapsible Discovery preferences panel
      await tester.tap(find.text('Filters'));
      await tester.pumpAndSettle();
      expect(find.text('Discovery preferences'), findsOneWidget);
      expect(find.text('Age range'), findsOneWidget);
      expect(find.text('Show 2 profiles'), findsOneWidget);

      // Live city chip filter works
      await tester.tap(find.text('Pune'));
      await tester.pumpAndSettle();
      expect(find.text('Showing 1 of 2 verified profiles'), findsOneWidget);
      await tester.tap(find.text('All Cities'));
      await tester.pumpAndSettle();
      expect(find.text('Show 2 profiles'), findsOneWidget);

      await tester.tap(find.text('Show 2 profiles'));
      await tester.pumpAndSettle();

      // Passing a card removes it from the current session
      await tester.tap(find.text('Pass').last);
      await tester.pumpAndSettle();
      expect(find.text('Test Match Two, 29'), findsNothing);

      // Clicking Chat on allowed mutual match opens celebratory Match modal
      await tester.tap(find.text('Chat'));
      await tester.pumpAndSettle();
      expect(find.text("It's a Match!"), findsOneWidget);
      expect(find.text('Start Chat'), findsOneWidget);
      await tester.tap(find.text('Keep Discovering'));
      await tester.pumpAndSettle();

      // Switch to Cosmic Matches tab
      await tester.tap(find.text('Cosmic Matches'));
      await tester.pumpAndSettle();
      expect(find.text('View compatibility'), findsOneWidget);
      expect(
        find.text('Interpretive guidance, not a guarantee.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Discover tablet and mobile responsive layouts & dark mode',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(768, 1024));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        wrapDiscover(
          size: const Size(768, 1024),
          profiles: _sampleProfiles,
          themeMode: ThemeMode.dark,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Matches'), findsOneWidget);
      expect(find.text('Test Match One, 27'), findsOneWidget);
      final darkTokens = EditorialTokens.of(
        tester.element(find.byType(DiscoverScreen)),
      );
      expect(darkTokens.isDark, isTrue);

      await tester.binding.setSurfaceSize(const Size(390, 844));
      await tester.pumpWidget(
        wrapDiscover(size: const Size(390, 844), profiles: _sampleProfiles),
      );
      await tester.pumpAndSettle();

      expect(find.text('Astromett'), findsOneWidget);
      expect(find.text('Matches'), findsOneWidget);
      expect(find.text('Filters'), findsOneWidget);
    },
  );
}
