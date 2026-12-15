import 'package:astromett/core/theme/app_theme.dart';
import 'package:astromett/features/admin/screens/admin_screens.dart';
import 'package:astromett/shared/widgets/editorial_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Admin Panel Theme Alignment', () {
    testWidgets(
      'AdminDashboardScreen matches EditorialTokens across Desktop, Tablet, Mobile & Dark Mode',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1440, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              home: const MediaQuery(
                data: MediaQueryData(size: Size(1440, 900)),
                child: Scaffold(body: AdminDashboardScreen()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final light = EditorialTokens.of(
          tester.element(find.byType(AdminDashboardScreen)),
        );
        expect(light.background, const Color(0xFFFAF8FD));
        expect(find.text('Admin Dashboard'), findsOneWidget);
        expect(find.text('Admin Access'), findsOneWidget);
        expect(find.text('User Management'), findsOneWidget);
        expect(find.text('--'), findsNWidgets(4));

        // Search filters modules without altering data
        await tester.enterText(find.byType(TextField), 'Astrologer');
        await tester.pumpAndSettle();
        expect(find.text('Astrologer Management'), findsOneWidget);
        expect(find.text('User Management'), findsNothing);

        // Tablet Dark Mode
        await tester.binding.setSurfaceSize(const Size(768, 1024));
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: ThemeMode.dark,
              home: const MediaQuery(
                data: MediaQueryData(size: Size(768, 1024)),
                child: Scaffold(body: AdminDashboardScreen()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          EditorialTokens.of(
            tester.element(find.byType(AdminDashboardScreen)),
          ).isDark,
          isTrue,
        );

        // Mobile 390x844
        await tester.binding.setSurfaceSize(const Size(390, 844));
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const MediaQuery(
                data: MediaQueryData(size: Size(390, 844)),
                child: Scaffold(body: AdminDashboardScreen()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Astromett'), findsOneWidget);
        expect(find.text('Admin Dashboard'), findsOneWidget);
      },
    );

    testWidgets(
      'AdminSectionScreen renders empty state & semantic status badges cleanly',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1440, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const MediaQuery(
                data: MediaQueryData(size: Size(1440, 900)),
                child: Scaffold(
                  body: AdminSectionScreen(
                    title: 'Profile Verification',
                    records: [
                      ('Member A', 'Submitted chart & ID', 'Pending Review'),
                      ('Member B', 'KYC confirmed', 'Approved'),
                      ('Member C', 'Policy violation', 'Suspended'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Profile Verification'), findsOneWidget);
        expect(find.text('3 records'), findsOneWidget);
        expect(find.text('Pending Review'), findsWidgets);
        expect(find.text('Approved'), findsWidgets);
        expect(find.text('Suspended'), findsWidgets);
      },
    );
  });
}
