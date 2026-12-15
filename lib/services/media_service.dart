import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

const int kMaxProfilePhotoBytes = 10 * 1024 * 1024; // 10 MB

const Set<String> kSupportedImageExtensions = {'jpg', 'jpeg', 'png', 'webp'};

enum MediaPickSource { fileExplorer, gallery, camera }

class PickedMediaItem {
  const PickedMediaItem({
    required this.name,
    required this.mimeType,
    required this.sizeBytes,
    required this.bytes,
    this.localPath,
  });

  final String name;
  final String mimeType;
  final int sizeBytes;
  final Uint8List bytes;
  final String? localPath;
}

class MediaValidationException implements Exception {
  const MediaValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Validates extension, file size (<= 10 MB), binary signature, and decodability.
Future<PickedMediaItem> validatePickedImage({
  required String name,
  required Uint8List bytes,
  String? localPath,
  bool decodeCheck = true,
}) async {
  if (bytes.isEmpty) {
    throw const MediaValidationException(
      'The selected file is empty or unreadable.',
    );
  }

  if (bytes.length > kMaxProfilePhotoBytes) {
    throw const MediaValidationException(
      'Image is larger than 10 MB. Please choose a smaller photo.',
    );
  }

  final dotIdx = name.lastIndexOf('.');
  final ext = dotIdx != -1 ? name.substring(dotIdx + 1).toLowerCase() : '';
  if (ext.isNotEmpty && !kSupportedImageExtensions.contains(ext)) {
    throw const MediaValidationException(
      'Unsupported file format. Please choose a JPG, JPEG, PNG, or WEBP image.',
    );
  }

  final detectedMime = _detectImageMimeType(bytes);
  if (detectedMime == null) {
    throw const MediaValidationException(
      'Invalid or unsupported image file. Please select a valid JPG, JPEG, PNG, or WEBP image.',
    );
  }

  if (decodeCheck) {
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      codec.dispose();
    } catch (_) {
      throw const MediaValidationException(
        'This image file appears corrupted and could not be loaded.',
      );
    }
  }

  return PickedMediaItem(
    name: name,
    mimeType: detectedMime,
    sizeBytes: bytes.length,
    bytes: bytes,
    localPath: localPath,
  );
}

String? _detectImageMimeType(Uint8List bytes) {
  // JPEG: FF D8 FF
  if (bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF) {
    return 'image/jpeg';
  }
  // PNG: 89 50 4E 47 0D 0A 1A 0A
  if (bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47 &&
      bytes[4] == 0x0D &&
      bytes[5] == 0x0A &&
      bytes[6] == 0x1A &&
      bytes[7] == 0x0A) {
    return 'image/png';
  }
  // WEBP: RIFF....WEBP
  if (bytes.length >= 12 &&
      bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50) {
    return 'image/webp';
  }
  return null;
}

/// Device & browser image picker boundary. Returns `null` when cancelled.
/// Throws [MediaValidationException] on invalid format, size, corruption, or
/// denied device permission.
abstract class MediaService {
  Future<PickedMediaItem?> pickImage({required MediaPickSource source});
}

class DeviceMediaService implements MediaService {
  DeviceMediaService({ImagePicker? imagePicker})
    : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  @override
  Future<PickedMediaItem?> pickImage({required MediaPickSource source}) async {
    try {
      if (source == MediaPickSource.fileExplorer) {
        final picked = await FilePicker.pickFile(
          type: FileType.custom,
          allowedExtensions: kSupportedImageExtensions.toList(),
        );
        if (picked == null) {
          return null;
        }
        final fileLen = await picked.length();
        if (fileLen != null && fileLen > kMaxProfilePhotoBytes) {
          throw const MediaValidationException(
            'Image is larger than 10 MB. Please choose a smaller photo.',
          );
        }
        final bytes = await picked.readAsBytes();
        return await validatePickedImage(
          name: picked.name,
          bytes: bytes,
          localPath: picked.path,
        );
      }

      final XFile? picked = await _imagePicker.pickImage(
        source: source == MediaPickSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 90,
      );
      if (picked == null) {
        return null;
      }
      final bytes = await picked.readAsBytes();
      return await validatePickedImage(
        name: picked.name,
        bytes: bytes,
        localPath: picked.path,
      );
    } on MediaValidationException {
      rethrow;
    } on PlatformException catch (e) {
      final code = e.code.toLowerCase();
      if (code.contains('camera')) {
        throw const MediaValidationException(
          'Camera permission was denied. Please enable camera access in settings.',
        );
      }
      if (code.contains('photo') ||
          code.contains('permission') ||
          code.contains('access')) {
        throw const MediaValidationException(
          'Photo access was denied. Please allow photo permissions to choose an image.',
        );
      }
      throw MediaValidationException(
        e.message?.isNotEmpty == true
            ? e.message!
            : 'Unable to access image from your device.',
      );
    } catch (_) {
      throw const MediaValidationException(
        'Could not read the selected image. Please try another file.',
      );
    }
  }
}

final mediaServiceProvider = Provider<MediaService>(
  (ref) => DeviceMediaService(),
);
