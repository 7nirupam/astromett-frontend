import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/astrology_models.dart';
import '../services/astrology_service.dart';

class AstrologyState {
  const AstrologyState({
    this.horoscopes = const [],
    this.events = const [],
    this.planetaryPositions = const [],
    this.moonPhase,
    this.savedInsightIds = const {},
    this.astrologyNotificationsEnabled = true,
    this.isLoading = false,
    this.errorMessage,
    this.lastSyncedAt,
    this.isPersonalized = false,
  });

  final List<DailyHoroscope> horoscopes;
  final List<CosmicEvent> events;
  final List<PlanetaryPosition> planetaryPositions;
  final MoonPhaseInfo? moonPhase;
  final Set<String> savedInsightIds;
  final bool astrologyNotificationsEnabled;
  final bool isLoading;
  final String? errorMessage;
  final DateTime? lastSyncedAt;
  final bool isPersonalized;

  AstrologyState copyWith({
    List<DailyHoroscope>? horoscopes,
    List<CosmicEvent>? events,
    List<PlanetaryPosition>? planetaryPositions,
    MoonPhaseInfo? moonPhase,
    Set<String>? savedInsightIds,
    bool? astrologyNotificationsEnabled,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    DateTime? lastSyncedAt,
    bool? isPersonalized,
  }) {
    return AstrologyState(
      horoscopes: horoscopes ?? this.horoscopes,
      events: events ?? this.events,
      planetaryPositions: planetaryPositions ?? this.planetaryPositions,
      moonPhase: moonPhase ?? this.moonPhase,
      savedInsightIds: savedInsightIds ?? this.savedInsightIds,
      astrologyNotificationsEnabled:
          astrologyNotificationsEnabled ?? this.astrologyNotificationsEnabled,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      isPersonalized: isPersonalized ?? this.isPersonalized,
    );
  }
}

/// Starts empty until live astrology/ephemeris endpoints are connected.
class AstrologyNotifier extends Notifier<AstrologyState> {
  @override
  AstrologyState build() => const AstrologyState();

  void toggleSaveInsight(String id) {
    final next = Set<String>.from(state.savedInsightIds);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    state = state.copyWith(savedInsightIds: next);
  }

  void setAstrologyNotifications(bool enabled) {
    state = state.copyWith(astrologyNotificationsEnabled: enabled);
  }

  /// Fetches from [AstrologyService] or reports honest offline status when
  /// live ephemeris endpoints are unavailable (never fabricates readings).
  Future<void> refreshFeed({String? rashi}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final snapshot = await ref
          .read(astrologyServiceProvider)
          .fetchFeed(rashi: rashi);
      if (!ref.mounted) return;
      if (!snapshot.isConnected) {
        state = state.copyWith(
          isLoading: false,
          errorMessage:
              snapshot.statusMessage ??
              'Live astrology backend is currently unavailable.',
        );
        return;
      }
      state = state.copyWith(
        horoscopes: snapshot.horoscopes,
        events: snapshot.events,
        planetaryPositions: snapshot.planetaryPositions,
        moonPhase: snapshot.moonPhase,
        isPersonalized: snapshot.isPersonalized,
        isLoading: false,
        lastSyncedAt: DateTime.now(),
        clearError: true,
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to sync astrology feed right now.',
      );
    }
  }
}

final astrologyProvider = NotifierProvider<AstrologyNotifier, AstrologyState>(
  AstrologyNotifier.new,
);

final dailyHoroscopesProvider = Provider<List<DailyHoroscope>>(
  (ref) => ref.watch(astrologyProvider).horoscopes,
);

final cosmicCalendarProvider = Provider<List<CosmicEvent>>(
  (ref) => ref.watch(astrologyProvider).events,
);
