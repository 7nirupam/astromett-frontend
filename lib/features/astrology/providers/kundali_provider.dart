import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/birth_details.dart';
import '../../authentication/providers/auth_provider.dart';
import '../../profile/widgets/rashi_metadata.dart';
import '../engine/birthplace_resolver.dart';
import '../engine/vedic_kundali_engine.dart';
import '../models/kundali_models.dart';
import '../services/kundali_interpretation_service.dart';

class KundaliControllerState {
  final KundaliSettings settings;
  final KundaliChartData? chart;
  final PersonalizedHoroscopeBundle? horoscope;
  final bool lastCalculationWasCacheHit;
  final String? activeCacheKey;
  final int calculationCount;

  const KundaliControllerState({
    this.settings = const KundaliSettings(),
    this.chart,
    this.horoscope,
    this.lastCalculationWasCacheHit = false,
    this.activeCacheKey,
    this.calculationCount = 0,
  });

  KundaliControllerState copyWith({
    KundaliSettings? settings,
    KundaliChartData? chart,
    PersonalizedHoroscopeBundle? horoscope,
    bool? lastCalculationWasCacheHit,
    String? activeCacheKey,
    int? calculationCount,
    bool clearChart = false,
  }) {
    return KundaliControllerState(
      settings: settings ?? this.settings,
      chart: clearChart ? null : (chart ?? this.chart),
      horoscope: clearChart ? null : (horoscope ?? this.horoscope),
      lastCalculationWasCacheHit:
          lastCalculationWasCacheHit ?? this.lastCalculationWasCacheHit,
      activeCacheKey: clearChart ? null : (activeCacheKey ?? this.activeCacheKey),
      calculationCount: calculationCount ?? this.calculationCount,
    );
  }
}

/// Manages Vedic Kundali computation, signature-keyed caching, automatic
/// invalidation when authenticated user birth details change, and interpretive
/// personalized horoscope bundling.
class KundaliNotifier extends Notifier<KundaliControllerState> {
  final Map<String, KundaliChartData> _chartCache = {};
  final Map<String, PersonalizedHoroscopeBundle> _horoscopeCache = {};

  static const _prefAyanamsa = 'astromett_kundali_ayanamsa';
  static const _prefHouseSystem = 'astromett_kundali_house_system';
  static const _prefShowDegrees = 'astromett_kundali_show_degrees';
  static const _prefShowStatus = 'astromett_kundali_show_status';
  static const _prefShowD9 = 'astromett_kundali_show_d9';

  @override
  KundaliControllerState build() {
    final auth = ref.watch(authProvider);
    final user = auth.currentUser;
    if (user == null) {
      return const KundaliControllerState();
    }

    final currentSettings = stateOrNull?.settings ?? const KundaliSettings();
    final birthSig =
        KundaliChartData.computeBirthProfileSignature(user.birthDetails);
    final cacheKey = '${user.id}::$birthSig::${currentSettings.settingsSignature}';

    final existingCount = stateOrNull?.calculationCount ?? 0;
    final todayUtc = DateTime.now().toUtc();
    final dayKey =
        '$cacheKey::${todayUtc.year}-${todayUtc.month}-${todayUtc.day}';

    if (_chartCache.containsKey(cacheKey) &&
        _horoscopeCache.containsKey(dayKey)) {
      return KundaliControllerState(
        settings: currentSettings,
        chart: _chartCache[cacheKey],
        horoscope: _horoscopeCache[dayKey],
        lastCalculationWasCacheHit: true,
        activeCacheKey: cacheKey,
        calculationCount: existingCount,
      );
    }

    // Evict stale entries belonging to this user if birth details changed
    final userPrefix = '${user.id}::';
    _chartCache.removeWhere((k, _) => k.startsWith(userPrefix) && !k.startsWith('${user.id}::$birthSig::'));
    _horoscopeCache.removeWhere((k, _) => k.startsWith(userPrefix) && !k.startsWith('${user.id}::$birthSig::'));

    final generatedChart = VedicKundaliEngine.generateKundali(
      ownerName: user.fullName,
      birthDetails: user.birthDetails,
      settings: currentSettings,
      calculationClockUtc: todayUtc,
    );
    final generatedHoroscope =
        KundaliInterpretationService.buildPersonalizedHoroscope(
      kundali: generatedChart,
      referenceUtc: todayUtc,
    );

    _chartCache[cacheKey] = generatedChart;
    _horoscopeCache[dayKey] = generatedHoroscope;

    return KundaliControllerState(
      settings: currentSettings,
      chart: generatedChart,
      horoscope: generatedHoroscope,
      lastCalculationWasCacheHit: false,
      activeCacheKey: cacheKey,
      calculationCount: existingCount + 1,
    );
  }

  @override
  KundaliControllerState? get stateOrNull {
    try {
      return state;
    } catch (_) {
      return null;
    }
  }

  Future<void> loadSavedSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ayName = prefs.getString(_prefAyanamsa);
      final hsName = prefs.getString(_prefHouseSystem);
      final showDeg = prefs.getBool(_prefShowDegrees);
      final showSt = prefs.getBool(_prefShowStatus);
      final showD9 = prefs.getBool(_prefShowD9);

      final updated = state.settings.copyWith(
        ayanamsa: ayName != null
            ? AyanamsaSystem.values.firstWhere(
                (e) => e.name == ayName,
                orElse: () => AyanamsaSystem.lahiri,
              )
            : null,
        houseSystem: hsName != null
            ? HouseSystem.values.firstWhere(
                (e) => e.name == hsName,
                orElse: () => HouseSystem.wholeSign,
              )
            : null,
        showDegrees: showDeg,
        showRetrogradeAndCombust: showSt,
        showD9Navamsa: showD9,
      );
      if (updated != state.settings) {
        updateSettings(updated, persist: false);
      }
    } catch (_) {
      // Safe fallback to defaults when preferences are unavailable in tests.
    }
  }

  void updateSettings(KundaliSettings next, {bool persist = true}) {
    if (next == state.settings) return;
    if (persist) {
      _persistSettings(next);
    }

    final user = ref.read(authProvider).currentUser;
    if (user == null) {
      state = state.copyWith(settings: next);
      return;
    }

    final birthSig =
        KundaliChartData.computeBirthProfileSignature(user.birthDetails);
    final cacheKey = '${user.id}::$birthSig::${next.settingsSignature}';
    final todayUtc = DateTime.now().toUtc();
    final dayKey =
        '$cacheKey::${todayUtc.year}-${todayUtc.month}-${todayUtc.day}';

    if (_chartCache.containsKey(cacheKey) &&
        _horoscopeCache.containsKey(dayKey)) {
      state = state.copyWith(
        settings: next,
        chart: _chartCache[cacheKey],
        horoscope: _horoscopeCache[dayKey],
        lastCalculationWasCacheHit: true,
        activeCacheKey: cacheKey,
      );
      return;
    }

    final chart = VedicKundaliEngine.generateKundali(
      ownerName: user.fullName,
      birthDetails: user.birthDetails,
      settings: next,
      calculationClockUtc: todayUtc,
    );
    final horoscope = KundaliInterpretationService.buildPersonalizedHoroscope(
      kundali: chart,
      referenceUtc: todayUtc,
    );
    _chartCache[cacheKey] = chart;
    _horoscopeCache[dayKey] = horoscope;

    state = state.copyWith(
      settings: next,
      chart: chart,
      horoscope: horoscope,
      lastCalculationWasCacheHit: false,
      activeCacheKey: cacheKey,
      calculationCount: state.calculationCount + 1,
    );
  }

  Future<void> _persistSettings(KundaliSettings next) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefAyanamsa, next.ayanamsa.name);
      await prefs.setString(_prefHouseSystem, next.houseSystem.name);
      await prefs.setBool(_prefShowDegrees, next.showDegrees);
      await prefs.setBool(_prefShowStatus, next.showRetrogradeAndCombust);
      await prefs.setBool(_prefShowD9, next.showD9Navamsa);
    } catch (_) {}
  }

  /// Applies verified birth detail edits onto the authenticated [UserProfile],
  /// recomputing & syncing derived astronomical values while automatically
  /// invalidating stale cache entries.
  void saveVerifiedBirthDetails({
    required DateTime dateOfBirth,
    required String timeOfBirth,
    required String placeOfBirth,
    required BirthTimeAccuracy timeAccuracy,
    BirthplaceCandidate? confirmedPlace,
    double? manualLatitude,
    double? manualLongitude,
    String? manualTimezone,
  }) {
    final user = ref.read(authProvider).currentUser;
    if (user == null) return;

    final resolvedPlaceText = confirmedPlace?.displayLabel ?? placeOfBirth.trim();
    final draftDetails = BirthDetails(
      dateOfBirth: dateOfBirth,
      timeOfBirth: timeAccuracy == BirthTimeAccuracy.unknown
          ? 'Unknown'
          : timeOfBirth.trim(),
      placeOfBirth: resolvedPlaceText,
      timeAccuracy: timeAccuracy,
      latitude: confirmedPlace?.latitude ?? manualLatitude,
      longitude: confirmedPlace?.longitude ?? manualLongitude,
      timezone: confirmedPlace?.ianaTimezone ?? manualTimezone,
    );

    final enriched = enrichBirthDetailsWithEngine(
      ownerName: user.fullName,
      draft: draftDetails,
      settings: state.settings,
    );

    final sunEnglish = RashiMetadata.sunSignForDate(dateOfBirth);
    final moonRashi = enriched.rashi;
    final moonEnglish =
        moonRashi != null ? RashiMetadata.englishFor(moonRashi) : user.moonSign;

    ref.read(authProvider.notifier).updateCurrentUser(
          user.copyWith(
            zodiacSign: sunEnglish,
            moonSign: moonEnglish,
            nakshatra: enriched.nakshatra ?? user.nakshatra,
            birthDetails: enriched,
          ),
        );
  }

  /// Helper used across forms (`OnboardingScreen`, `EditProfileScreen`, inline
  /// profile editor, and `KundaliScreen`) to enrich [BirthDetails] with real
  /// derived Rashi / Nakshatra / Lagna / Mangal status & verified coords.
  static BirthDetails enrichBirthDetailsWithEngine({
    required String ownerName,
    required BirthDetails draft,
    KundaliSettings settings = const KundaliSettings(),
  }) {
    final preview = VedicKundaliEngine.generateKundali(
      ownerName: ownerName,
      birthDetails: draft,
      settings: settings,
    );

    final manglikIndicator = preview.yogasAndDoshas.where(
      (y) => y.name.startsWith('Mangal Dosha'),
    );
    final manglikText = !preview.hasAccurateLagnaAndHouses
        ? 'Unverified'
        : (manglikIndicator.isNotEmpty
            ? (manglikIndicator.first.isPresent ? 'Manglik' : 'Non-Manglik')
            : 'Unverified');

    return draft.copyWith(
      latitude: preview.resolvedLatitude,
      longitude: preview.resolvedLongitude,
      timezone: preview.resolvedTimezone,
      rashi: preview.hasAccurateLagnaAndHouses
          ? preview.moonSignSanskrit
          : (draft.rashi?.isNotEmpty == true
                ? draft.rashi
                : preview.moonSignSanskrit),
      nakshatra: preview.hasAccurateLagnaAndHouses
          ? preview.moonNakshatra
          : (draft.nakshatra?.isNotEmpty == true
                ? draft.nakshatra
                : preview.moonNakshatra),
      ascendant: preview.hasAccurateLagnaAndHouses
          ? preview.lagnaSanskrit
          : null,
      manglikStatus: manglikText,
      isChartVerified:
          preview.validationStatus == BirthDataValidationStatus.completeExact,
      clearDerived: !preview.hasAccurateLagnaAndHouses,
    );
  }
}

final kundaliProvider = NotifierProvider<KundaliNotifier, KundaliControllerState>(
  KundaliNotifier.new,
);
