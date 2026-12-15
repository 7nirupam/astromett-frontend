import 'package:astromett/core/theme/app_theme.dart';
import 'package:astromett/features/authentication/providers/auth_provider.dart';
import 'package:astromett/features/private_chat/providers/chat_provider.dart';
import 'package:astromett/features/profile/screens/profile_screens.dart';
import 'package:astromett/models/app_enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget wrap(
    Widget child, {
    Size size = const Size(1440, 900),
    ThemeMode mode = ThemeMode.light,
  }) {
    return ProviderScope(
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: mode,
        home: MediaQuery(
          data: MediaQueryData(size: size),
          child: Scaffold(body: child),
        ),
      ),
    );
  }

  testWidgets('Profile desktop renders Stitch master-detail and panels', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(wrap(const MyProfileScreen()));
    await tester.pump();

    expect(find.text('Profile & Settings'), findsOneWidget);
    expect(find.text('Edit personal profile'), findsOneWidget);
    expect(find.text('Save changes'), findsOneWidget);

    await tester.tap(find.text('Birth Details'));
    await tester.pumpAndSettle();
    expect(
      find.text('Private by default. Used only to calculate compatibility.'),
      findsOneWidget,
    );
    expect(find.text('Save birth details'), findsOneWidget);

    await tester.tap(find.text('Partner Preferences').first);
    await tester.pumpAndSettle();
    expect(find.text('Update preferences'), findsOneWidget);

    await tester.tap(find.text('Follow Requests').first);
    await tester.pumpAndSettle();
    expect(find.text('No pending follow requests.'), findsOneWidget);
  });

  testWidgets(
    'Profile tablet & mobile responsive views render cleanly without overflow',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(768, 1024));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        wrap(
          const MyProfileScreen(),
          size: const Size(768, 1024),
          mode: ThemeMode.dark,
        ),
      );
      await tester.pump();
      expect(find.text('Profile & Settings'), findsOneWidget);

      await tester.binding.setSurfaceSize(const Size(390, 844));
      await tester.pumpWidget(
        wrap(const MyProfileScreen(), size: const Size(390, 844)),
      );
      await tester.pump();
      expect(find.text('Services'), findsOneWidget);
      expect(find.text('AI Assistant'), findsOneWidget);
      expect(find.text('Astro Shop'), findsOneWidget);
      expect(find.text('Partner Preferences'), findsOneWidget);
    },
  );

  testWidgets(
    'Privacy, Notifications & Account hub wires real settings & delete dialog',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 900));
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
              data: MediaQueryData(size: Size(1440, 900)),
              child: PrivacySettingsScreen(),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Privacy, Notifications & Account'), findsOneWidget);
      expect(find.text('People I follow'), findsOneWidget);
      expect(find.text('Read receipts'), findsOneWidget);

      await tester.tap(find.text('People I follow'));
      await tester.pump();
      expect(
        container.read(chatProvider).myMessagingPermission,
        MessagingPermission.followedUsers,
      );

      await tester.tap(find.text('Notifications'));
      await tester.pumpAndSettle();
      expect(find.text('Notification Preferences'), findsOneWidget);

      await tester.tap(find.text('Account & Security'));
      await tester.pumpAndSettle();
      expect(find.text('Account and Security'), findsOneWidget);
      expect(find.text('Sign Out'), findsOneWidget);
      expect(find.text('Danger zone'), findsOneWidget);

      await tester.tap(find.text('Delete account'));
      await tester.pumpAndSettle();
      expect(find.text('Type DELETE to confirm'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(container.read(authProvider).isLoading, isFalse);
    },
  );
}
