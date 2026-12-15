import 'dart:convert';
import 'dart:typed_data';

import 'package:astromett/core/theme/app_theme.dart';
import 'package:astromett/features/profile/providers/profile_photos_provider.dart';
import 'package:astromett/features/profile/screens/profile_screens.dart';
import 'package:astromett/services/media_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Valid 1x1 transparent PNG
final Uint8List _validPngBytes = Uint8List.fromList(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
  ),
);

class _FakeMediaService implements MediaService {
  _FakeMediaService(this.handler);

  final Future<PickedMediaItem?> Function(MediaPickSource source) handler;
  MediaPickSource? lastSource;

  @override
  Future<PickedMediaItem?> pickImage({required MediaPickSource source}) {
    lastSource = source;
    return handler(source);
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Image Validation Unit Tests', () {
    test('accepts valid PNG within 10 MB', () async {
      final item = await validatePickedImage(
        name: 'portrait.png',
        bytes: _validPngBytes,
      );
      expect(item.mimeType, 'image/png');
      expect(item.sizeBytes, _validPngBytes.length);
    });

    test('rejects unsupported file format (.gif / .pdf)', () async {
      await expectLater(
        () => validatePickedImage(
          name: 'notes.pdf',
          bytes: Uint8List.fromList(utf8.encode('%PDF-1.4 fake pdf')),
        ),
        throwsA(isA<MediaValidationException>()),
      );
    });

    test('rejects files larger than 10 MB', () async {
      final huge = Uint8List(kMaxProfilePhotoBytes + 1);
      await expectLater(
        () => validatePickedImage(name: 'huge.png', bytes: huge),
        throwsA(isA<MediaValidationException>()),
      );
    });

    test('rejects corrupted bytes masquerading as .jpg', () async {
      final bogus = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0x00, 0x01, 0x02]);
      await expectLater(
        () => validatePickedImage(name: 'broken.jpg', bytes: bogus),
        throwsA(isA<MediaValidationException>()),
      );
    });
  });

  group('EditProfileScreen Photo Upload Flows', () {
    Widget wrapEdit(MediaService media, ProviderContainer container) {
      return UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme.copyWith(platform: TargetPlatform.windows),
          darkTheme: AppTheme.darkTheme.copyWith(
            platform: TargetPlatform.windows,
          ),
          home: const MediaQuery(
            data: MediaQueryData(size: Size(1024, 900)),
            child: EditProfileScreen(),
          ),
        ),
      );
    }

    testWidgets(
      'cancel picker or cancel preview leaves photos untouched and never adds random image',
      (tester) async {
        final fake = _FakeMediaService((_) async => null);
        final container = ProviderContainer(
          overrides: [mediaServiceProvider.overrideWithValue(fake)],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(wrapEdit(fake, container));
        await tester.pump();

        expect(container.read(profilePhotosProvider), isEmpty);

        await tester.tap(find.text('Add Photo'));
        await tester.pumpAndSettle();

        expect(fake.lastSource, MediaPickSource.fileExplorer);
        expect(container.read(profilePhotosProvider), isEmpty);

        // Now return a valid photo, then click Cancel inside the preview dialog.
        final fakeWithCancelDialog = _FakeMediaService(
          (_) async => PickedMediaItem(
            name: 'avatar.png',
            mimeType: 'image/png',
            sizeBytes: _validPngBytes.length,
            bytes: _validPngBytes,
          ),
        );
        final c2 = ProviderContainer(
          overrides: [
            mediaServiceProvider.overrideWithValue(fakeWithCancelDialog),
          ],
        );
        addTearDown(c2.dispose);

        await tester.pumpWidget(wrapEdit(fakeWithCancelDialog, c2));
        await tester.tap(find.text('Add Photo'));
        await tester.pumpAndSettle();

        expect(find.text('Preview selected photo'), findsOneWidget);
        expect(find.text('avatar.png'), findsOneWidget);

        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(c2.read(profilePhotosProvider), isEmpty);
      },
    );

    testWidgets(
      'add, preview, replace, set primary, remove, and error banner preserve profile fields',
      (tester) async {
        var callCount = 0;
        final fake = _FakeMediaService((_) async {
          callCount++;
          if (callCount == 3) {
            throw const MediaValidationException(
              'Unsupported file format. Please choose a JPG, JPEG, PNG, or WEBP image.',
            );
          }
          return PickedMediaItem(
            name: 'photo_$callCount.png',
            mimeType: 'image/png',
            sizeBytes: _validPngBytes.length,
            bytes: _validPngBytes,
          );
        });

        final container = ProviderContainer(
          overrides: [mediaServiceProvider.overrideWithValue(fake)],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(wrapEdit(fake, container));
        await tester.pump();

        // Add first photo -> Confirm
        await tester.tap(find.text('Add Photo'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Confirm Photo'));
        await tester.pumpAndSettle();

        expect(container.read(profilePhotosProvider).length, 1);
        expect(container.read(profilePhotosProvider).first.isPrimary, isTrue);
        expect(find.text('Primary'), findsOneWidget);

        // Add second photo -> Confirm
        await tester.tap(find.text('Add Photo'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Confirm Photo'));
        await tester.pumpAndSettle();

        expect(container.read(profilePhotosProvider).length, 2);
        expect(find.text('Set primary'), findsOneWidget);

        // Make second photo primary
        await tester.tap(find.text('Set primary'));
        await tester.pump();
        expect(container.read(profilePhotosProvider)[1].isPrimary, isTrue);

        // Trigger validation error on 3rd attempt
        await tester.tap(find.text('Add Photo'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Unsupported file format'), findsWidgets);
        expect(container.read(profilePhotosProvider).length, 2);

        // Replace first photo
        callCount = 3; // next pick returns photo_4.png
        await tester.tap(find.byTooltip('Replace photo').first);
        await tester.pumpAndSettle();
        expect(find.text('Confirm replacement photo'), findsOneWidget);
        await tester.tap(find.text('Replace Photo'));
        await tester.pumpAndSettle();
        expect(container.read(profilePhotosProvider).first.name, 'photo_4.png');

        // Remove first photo -> second remains and is primary
        await tester.tap(find.byTooltip('Remove photo').first);
        await tester.pump();
        expect(container.read(profilePhotosProvider).length, 1);
        expect(container.read(profilePhotosProvider).first.isPrimary, isTrue);

        // Existing profile info remains intact
        expect(find.text('Demo Preview User'), findsOneWidget);
      },
    );

    testWidgets('mobile Android shows Gallery and Camera source options', (
      tester,
    ) async {
      final fake = _FakeMediaService(
        (_) async => PickedMediaItem(
          name: 'camera_shot.png',
          mimeType: 'image/png',
          sizeBytes: _validPngBytes.length,
          bytes: _validPngBytes,
        ),
      );
      final container = ProviderContainer(
        overrides: [mediaServiceProvider.overrideWithValue(fake)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme.copyWith(
              platform: TargetPlatform.android,
            ),
            home: const MediaQuery(
              data: MediaQueryData(size: Size(390, 844)),
              child: EditProfileScreen(),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Add Photo'));
      await tester.pumpAndSettle();

      expect(find.text('Choose from Gallery'), findsOneWidget);
      expect(find.text('Take a Photo using Camera'), findsOneWidget);

      await tester.tap(find.text('Take a Photo using Camera'));
      await tester.pumpAndSettle();

      expect(fake.lastSource, MediaPickSource.camera);
      expect(find.text('Confirm Photo'), findsOneWidget);

      await tester.tap(find.text('Confirm Photo'));
      await tester.pumpAndSettle();
      expect(container.read(profilePhotosProvider).length, 1);
    });
  });
}
