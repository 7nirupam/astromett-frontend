import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/media_service.dart';

class ProfilePhotoItem {
  const ProfilePhotoItem({
    required this.id,
    required this.name,
    required this.mimeType,
    required this.sizeBytes,
    required this.bytes,
    this.isPrimary = false,
  });

  final String id;
  final String name;
  final String mimeType;
  final int sizeBytes;
  final Uint8List bytes;
  final bool isPrimary;

  ProfilePhotoItem copyWith({
    String? name,
    String? mimeType,
    int? sizeBytes,
    Uint8List? bytes,
    bool? isPrimary,
  }) {
    return ProfilePhotoItem(
      id: id,
      name: name ?? this.name,
      mimeType: mimeType ?? this.mimeType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      bytes: bytes ?? this.bytes,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }
}

/// Manages real user-selected profile photos locally for preview until
/// a backend Cloud Object Storage upload endpoint is integrated.
class ProfilePhotosNotifier extends Notifier<List<ProfilePhotoItem>> {
  int _seq = 0;

  @override
  List<ProfilePhotoItem> build() => const [];

  ProfilePhotoItem? get primaryPhoto {
    if (state.isEmpty) return null;
    for (final p in state) {
      if (p.isPrimary) return p;
    }
    return state.first;
  }

  void addPhoto(PickedMediaItem item, {bool makePrimary = false}) {
    final shouldBePrimary = makePrimary || state.isEmpty;
    final nextId = 'photo_${++_seq}_${item.name.hashCode}';
    final created = ProfilePhotoItem(
      id: nextId,
      name: item.name,
      mimeType: item.mimeType,
      sizeBytes: item.sizeBytes,
      bytes: item.bytes,
      isPrimary: shouldBePrimary,
    );

    if (shouldBePrimary) {
      state = [
        for (final existing in state) existing.copyWith(isPrimary: false),
        created,
      ];
    } else {
      state = [...state, created];
    }
  }

  void replacePhoto(String targetId, PickedMediaItem item) {
    state = [
      for (final p in state)
        if (p.id == targetId)
          p.copyWith(
            name: item.name,
            mimeType: item.mimeType,
            sizeBytes: item.sizeBytes,
            bytes: item.bytes,
          )
        else
          p,
    ];
  }

  void removePhoto(String id) {
    final remaining = state.where((p) => p.id != id).toList();
    if (remaining.isNotEmpty && !remaining.any((p) => p.isPrimary)) {
      remaining[0] = remaining[0].copyWith(isPrimary: true);
    }
    state = remaining;
  }

  void setPrimary(String id) {
    state = [for (final p in state) p.copyWith(isPrimary: p.id == id)];
  }

  void clear() {
    state = const [];
  }
}

final profilePhotosProvider =
    NotifierProvider<ProfilePhotosNotifier, List<ProfilePhotoItem>>(
      ProfilePhotosNotifier.new,
    );
