import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';
import '../../../models/birth_details.dart';
import '../models/astrology_models.dart';

class AstrologyFeedSnapshot {
  const AstrologyFeedSnapshot({
    this.horoscopes = const [],
    this.events = const [],
    this.planetaryPositions = const [],
    this.moonPhase,
    this.isPersonalized = false,
    this.isConnected = false,
    this.statusMessage,
  });

  final List<DailyHoroscope> horoscopes;
  final List<CosmicEvent> events;
  final List<PlanetaryPosition> planetaryPositions;
  final MoonPhaseInfo? moonPhase;
  final bool isPersonalized;
  final bool isConnected;
  final String? statusMessage;
}

/// Service contract for live ephemeris, horoscope feeds, and chart verification.
/// Keeps sample/mock mode strictly free of fabricated predictions.
abstract class AstrologyService {
  Future<AstrologyFeedSnapshot> fetchFeed({String? rashi});
  Future<BirthDetails?> verifyBirthChart(BirthDetails details);
}

class OfflineAstrologyService implements AstrologyService {
  const OfflineAstrologyService();

  @override
  Future<AstrologyFeedSnapshot> fetchFeed({String? rashi}) async {
    return const AstrologyFeedSnapshot(
      isConnected: false,
      statusMessage:
          'Live ephemeris and horoscope backend is not connected yet.',
    );
  }

  @override
  Future<BirthDetails?> verifyBirthChart(BirthDetails details) async => null;
}

class RemoteAstrologyService implements AstrologyService {
  const RemoteAstrologyService(this._client);

  final ApiClient _client;

  @override
  Future<AstrologyFeedSnapshot> fetchFeed({String? rashi}) async {
    // Endpoint integration deferred until backend contract is finalized;
    // fail honestly rather than returning synthetic readings.
    final _ = _client;
    return const AstrologyFeedSnapshot(
      isConnected: false,
      statusMessage:
          'Astrology backend endpoints are pending configuration.',
    );
  }

  @override
  Future<BirthDetails?> verifyBirthChart(BirthDetails details) async {
    final _ = _client;
    return null;
  }
}

final astrologyServiceProvider = Provider<AstrologyService>((ref) {
  if (ApiConfig.useMockData) {
    return const OfflineAstrologyService();
  }
  return RemoteAstrologyService(ref.watch(apiClientProvider));
});
