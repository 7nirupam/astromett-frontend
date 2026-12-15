import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/user_profile.dart';
import '../../follow/providers/follow_provider.dart';
import '../models/discover_filter.dart';

class DiscoverFilterNotifier extends Notifier<DiscoverFilter> {
  @override
  DiscoverFilter build() => const DiscoverFilter();

  void updateSearch(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void applyFilter(DiscoverFilter next) {
    state = next.copyWith(searchQuery: state.searchQuery);
  }

  void reset() {
    state = const DiscoverFilter();
  }
}

final discoverFilterProvider =
    NotifierProvider<DiscoverFilterNotifier, DiscoverFilter>(
      DiscoverFilterNotifier.new,
    );

/// Populated by backend discovery API; empty until connected.
final discoverProfilesSourceProvider = Provider<List<UserProfile>>(
  (ref) => const [],
);

/// True while backend discovery recommendations are being fetched.
final discoverLoadingProvider = Provider<bool>((ref) => false);

/// Optional backend error message surfaced cleanly in the UI.
final discoverErrorProvider = Provider<String?>((ref) => null);

final discoverProfilesProvider = Provider<List<UserProfile>>((ref) {
  final filter = ref.watch(discoverFilterProvider);
  final follow = ref.watch(followProvider);
  final source = ref.watch(discoverProfilesSourceProvider);

  return source.where((p) {
    if (follow.isBlocked(p.id)) return false;
    if (p.age < filter.minAge || p.age > filter.maxAge) return false;
    if (filter.verifiedOnly && !p.isVerified) return false;
    if (p.compatibilityScore < filter.minCompatibility) return false;
    if (filter.zodiacSign != null && p.zodiacSign != filter.zodiacSign) {
      return false;
    }
    if (filter.marriageIntent != null &&
        p.marriageIntent != filter.marriageIntent) {
      return false;
    }
    if (filter.city.isNotEmpty &&
        !p.city.toLowerCase().contains(filter.city.toLowerCase())) {
      return false;
    }
    if (filter.education.isNotEmpty &&
        !p.education.toLowerCase().contains(filter.education.toLowerCase())) {
      return false;
    }
    if (filter.searchQuery.isNotEmpty) {
      final q = filter.searchQuery.toLowerCase();
      final hit =
          p.fullName.toLowerCase().contains(q) ||
          p.city.toLowerCase().contains(q) ||
          p.profession.toLowerCase().contains(q) ||
          p.zodiacSign.toLowerCase().contains(q);
      if (!hit) return false;
    }
    return true;
  }).toList();
});

final profileByIdProvider = Provider.family<UserProfile?, String>((ref, id) {
  final source = ref.watch(discoverProfilesSourceProvider);
  final matches = source.where((p) => p.id == id).toList();
  return matches.isEmpty ? null : matches.first;
});
