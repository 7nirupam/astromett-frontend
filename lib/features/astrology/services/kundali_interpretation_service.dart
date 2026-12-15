import '../../../core/constants/app_constants.dart';
import '../../profile/widgets/rashi_metadata.dart';
import '../engine/vedic_kundali_engine.dart';
import '../models/kundali_models.dart';

/// Pure interpretive guidance service layered cleanly above [VedicKundaliEngine].
/// Consumes verified calculated [KundaliChartData] and real computed current
/// planetary transits to produce clearly framed Vedic guidance without inventing
/// planetary coordinates or hardcoded generic predictions.
class KundaliInterpretationService {
  KundaliInterpretationService._();

  static const List<String> _houseDomainThemes = [
    'vitality and personal initiative',
    'resources, speech, and family harmony',
    'courage, communication, and short journeys',
    'home peace, emotional grounding, and property',
    'creativity, romance, and learning',
    'daily discipline, wellness, and problem-solving',
    'partnerships, commitments, and mutual diplomacy',
    'inner resilience, shared assets, and transformation',
    'wisdom, mentors, and purposeful travel',
    'career responsibility, recognition, and dharma',
    'collaborations, social networks, and gains',
    'restoration, reflection, and spiritual release',
  ];

  static PersonalizedHoroscopeBundle buildPersonalizedHoroscope({
    required KundaliChartData kundali,
    DateTime? referenceUtc,
  }) {
    final nowUtc = (referenceUtc ?? DateTime.now()).toUtc();
    final offsetMin = kundali.utcOffsetMinutes ?? 330;
    final localNow = nowUtc.add(Duration(minutes: offsetMin));

    final transits = VedicKundaliEngine.calculateTransits(
      momentUtc: nowUtc,
      ayanamsa: kundali.settings.ayanamsa,
      natalLagnaSignIndex: kundali.lagnaSignIndex,
    );

    final todayPanchang = VedicKundaliEngine.computePanchang(
      utcMoment: nowUtc,
      localDate: DateTime(localNow.year, localNow.month, localNow.day),
      localHourMinute: (localNow.hour, localNow.minute),
      latitude: kundali.resolvedLatitude,
      longitude: kundali.resolvedLongitude,
      utcOffsetMinutes: offsetMin,
      ayanamsa: kundali.settings.ayanamsa,
    );

    final currentMaha = kundali.dashaTimeline.mahadashaAt(nowUtc);
    final currentAntar = kundali.dashaTimeline.antardashaAt(nowUtc);
    final dashaLabel = (currentMaha != null && currentAntar != null)
        ? '${currentMaha.lord} Mahadasha / ${currentAntar.antardashaLord} Antardasha'
        : 'Vimshottari ${kundali.dashaTimeline.startingLord}';

    final tMoon = transits.firstWhere((p) => p.planet == VedicPlanet.moon);
    final tSun = transits.firstWhere((p) => p.planet == VedicPlanet.sun);
    final tJupiter = transits.firstWhere((p) => p.planet == VedicPlanet.jupiter);
    final tSaturn = transits.firstWhere((p) => p.planet == VedicPlanet.saturn);
    final tVenus = transits.firstWhere((p) => p.planet == VedicPlanet.venus);
    final tMars = transits.firstWhere((p) => p.planet == VedicPlanet.mars);
    final tMercury = transits.firstWhere((p) => p.planet == VedicPlanet.mercury);

    final moonToMoonHouse = ((tMoon.rashiIndex - kundali.moonSignIndex + 12) % 12) + 1;
    final jupToMoonHouse = ((tJupiter.rashiIndex - kundali.moonSignIndex + 12) % 12) + 1;
    final satToMoonHouse = ((tSaturn.rashiIndex - kundali.moonSignIndex + 12) % 12) + 1;
    final sunToMoonHouse = ((tSun.rashiIndex - kundali.moonSignIndex + 12) % 12) + 1;

    final lagnaSuffix = kundali.hasAccurateLagnaAndHouses
        ? ' and ${kundali.lagnaSanskrit} Lagna'
        : ' (Janma Rashi reference)';

    final dailySummary = _dailySummaryForGochara(
      moonGocharaHouse: moonToMoonHouse,
      tMoon: tMoon,
      moonSignSanskrit: kundali.moonSignSanskrit,
      mahaLord: currentMaha?.lord ?? 'Moon',
      antarLord: currentAntar?.antardashaLord ?? 'Moon',
      lagnaHouse: kundali.hasAccurateLagnaAndHouses ? tMoon.houseNumber : null,
      tithiLabel: '${todayPanchang.paksha} ${todayPanchang.tithiName}',
    );

    final weeklySummary =
        'Through the week ahead, Sun in ${tSun.rashiSanskrit} (${_ordinal(sunToMoonHouse)} from natal Moon) works alongside Mars in ${tMars.rashiSanskrit} and Venus in ${tVenus.rashiSanskrit}. For ${kundali.moonSignSanskrit} Rashi$lagnaSuffix, prioritize steady momentum around ${_houseDomainThemes[(sunToMoonHouse - 1) % 12]} while keeping tone patient during ${todayPanchang.rahukaalWindow != 'Location needed' ? 'daily Rahukaal (${todayPanchang.rahukaalWindow})' : 'midday transitions'}.';

    final monthlySummary =
        'Your monthly cycle is anchored by Jupiter transiting ${tJupiter.rashiSanskrit} (${_ordinal(jupToMoonHouse)} from Moon) and Saturn in ${tSaturn.rashiSanskrit} (${_ordinal(satToMoonHouse)} from Moon)${tSaturn.isRetrograde ? ' (Retrograde)' : ''}. Under your active $dashaLabel period, sustainable growth favors ${_houseDomainThemes[(jupToMoonHouse - 1) % 12]} paired with disciplined commitment around ${_houseDomainThemes[(satToMoonHouse - 1) % 12]}.';

    final periods = <String, HoroscopePeriodGuidance>{
      'daily': HoroscopePeriodGuidance(
        periodKey: 'daily',
        headline:
            'Moon in ${tMoon.rashiSanskrit} (${tMoon.nakshatraName}) • ${_ordinal(moonToMoonHouse)} from ${kundali.moonSignSanskrit}',
        summary: dailySummary,
        focusArea: kundali.hasAccurateLagnaAndHouses && tMoon.houseNumber > 0
            ? 'House ${tMoon.houseNumber}: ${_capitalize(_houseDomainThemes[tMoon.houseNumber - 1])}'
            : _capitalize(_houseDomainThemes[(moonToMoonHouse - 1) % 12]),
        transitBasis:
            'Gochara Moon ${tMoon.shortDegreeLabel} ${tMoon.rashiSanskrit} • ${todayPanchang.paksha} ${todayPanchang.tithiName} • ${todayPanchang.yogaName} Yoga',
        dashaContext: dashaLabel,
        luckyColor: _signColor(kundali.moonSignIndex),
        favorableTimeWindow: todayPanchang.sunriseLocal == 'Location needed'
            ? 'Morning hours after local sunrise'
            : '${todayPanchang.sunriseLocal} – Midday (avoiding ${todayPanchang.rahukaalWindow})',
      ),
      'weekly': HoroscopePeriodGuidance(
        periodKey: 'weekly',
        headline:
            'Solar & Inner-Planet Alignment for ${kundali.moonSignSanskrit} Moon',
        summary: weeklySummary,
        focusArea: _capitalize(_houseDomainThemes[(sunToMoonHouse - 1) % 12]),
        transitBasis:
            'Sun in ${tSun.rashiSanskrit} • Mercury in ${tMercury.rashiSanskrit} • Venus in ${tVenus.rashiSanskrit}',
        dashaContext: dashaLabel,
        luckyColor: _planetColor(currentAntar?.antardashaLord ?? 'Venus'),
        favorableTimeWindow: 'Thursday & Friday mornings',
      ),
      'monthly': HoroscopePeriodGuidance(
        periodKey: 'monthly',
        headline:
            'Jupiter (${tJupiter.rashiSanskrit}) & Saturn (${tSaturn.rashiSanskrit}) Long-Arc Outlook',
        summary: monthlySummary,
        focusArea: _capitalize(_houseDomainThemes[(jupToMoonHouse - 1) % 12]),
        transitBasis:
            'Jupiter ${_ordinal(jupToMoonHouse)} & Saturn ${_ordinal(satToMoonHouse)} from ${kundali.moonSignSanskrit}',
        dashaContext: dashaLabel,
        luckyColor: _planetColor(currentMaha?.lord ?? 'Jupiter'),
        favorableTimeWindow: 'Waxing Moon (Shukla Paksha) milestones',
      ),
    };

    final natalByPlanet = {for (final p in kundali.planets) p.planet: p};
    final nVenus = natalByPlanet[VedicPlanet.venus]!;
    final nJupiter = natalByPlanet[VedicPlanet.jupiter]!;
    final nMercury = natalByPlanet[VedicPlanet.mercury]!;
    final nSaturn = natalByPlanet[VedicPlanet.saturn]!;
    final nMoon = natalByPlanet[VedicPlanet.moon]!;
    final nMars = natalByPlanet[VedicPlanet.mars]!;

    final lifeAreas = <LifeAreaGuidance>[
      LifeAreaGuidance(
        areaKey: 'love',
        title: 'Love & Relationship Compatibility',
        alignmentLabel: _gocharaTone(moonToMoonHouse),
        guidance:
            'Natal Venus in ${nVenus.rashiSanskrit}${nVenus.houseNumber > 0 ? ' (House ${nVenus.houseNumber})' : ''} emphasizes ${(AppConstants.zodiacElements[RashiMetadata.all[nVenus.rashiIndex].english] ?? 'balanced').toLowerCase()}-element bonding, while today\'s Moon in ${tMoon.rashiSanskrit} invites sincere, unhurried dialogue.',
        natalBasis: 'Natal Venus ${nVenus.shortDegreeLabel} ${nVenus.rashiSanskrit} • Transit Venus in ${tVenus.rashiSanskrit}',
      ),
      LifeAreaGuidance(
        areaKey: 'career',
        title: 'Career & Education',
        alignmentLabel: _gocharaTone(jupToMoonHouse),
        guidance:
            'Natal Mercury in ${nMercury.rashiSanskrit} alongside Saturn in ${nSaturn.rashiSanskrit}${nSaturn.houseNumber > 0 ? ' (House ${nSaturn.houseNumber})' : ''} rewards structured execution and steady skill building during $dashaLabel.',
        natalBasis: 'Natal Mercury ${nMercury.rashiSanskrit} • Transit Jupiter ${tJupiter.rashiSanskrit}',
      ),
      LifeAreaGuidance(
        areaKey: 'finance',
        title: 'Finance & Stability',
        alignmentLabel: _gocharaTone(sunToMoonHouse),
        guidance:
            'Jupiter\'s ${_ordinal(jupToMoonHouse)} Gochara from natal Moon highlights long-term prudence over impulse. Review commitments carefully and favor transparent agreements.',
        natalBasis: 'Natal Jupiter ${nJupiter.rashiSanskrit} (${nJupiter.dignity.label})',
      ),
      LifeAreaGuidance(
        areaKey: 'health',
        title: 'Health & Energy',
        alignmentLabel: _gocharaTone(satToMoonHouse),
        guidance:
            'With natal Mars in ${nMars.rashiSanskrit} and current Mars in ${tMars.rashiSanskrit}, balance physical effort with deliberate rest so nervous energy stays grounded.',
        natalBasis: 'Natal Mars ${nMars.rashiSanskrit} • Transit Mars ${tMars.rashiSanskrit}',
      ),
      LifeAreaGuidance(
        areaKey: 'family',
        title: 'Family & Emotional Life',
        alignmentLabel: _gocharaTone(moonToMoonHouse),
        guidance:
            'Natal Moon in ${nMoon.rashiSanskrit} (${nMoon.nakshatraName}, Pada ${nMoon.pada}) responds best to calm routines and attentive listening with close family today.',
        natalBasis: 'Janma Nakshatra ${nMoon.nakshatraName} • Transit Moon ${tMoon.rashiSanskrit}',
      ),
      LifeAreaGuidance(
        areaKey: 'spiritual',
        title: 'Spiritual & Inner Growth',
        alignmentLabel: 'Reflective',
        guidance:
            'Observed ${todayPanchang.paksha} ${todayPanchang.tithiName} and ${todayPanchang.yogaName} Yoga favor quiet contemplation, journaling, and gratitude grounded in your $dashaLabel cycle.',
        natalBasis: 'Today\'s Panchang: ${todayPanchang.tithiName} • ${todayPanchang.nakshatraName}',
      ),
    ];

    return PersonalizedHoroscopeBundle(
      generatedAtUtc: nowUtc,
      moonRashiLabel: '${kundali.moonSignSanskrit} (${kundali.moonSignEnglish})',
      lagnaLabel: kundali.hasAccurateLagnaAndHouses
          ? '${kundali.lagnaSanskrit} (${kundali.lagnaEnglish})'
          : null,
      nakshatraLabel: '${kundali.moonNakshatra} • Pada ${kundali.moonPada}',
      currentDashaLabel: dashaLabel,
      todayPanchang: todayPanchang,
      todayTransits: transits,
      periods: periods,
      lifeAreas: lifeAreas,
      usesAccurateHouses: kundali.hasAccurateLagnaAndHouses,
    );
  }

  static String _dailySummaryForGochara({
    required int moonGocharaHouse,
    required KundaliPlanetPosition tMoon,
    required String moonSignSanskrit,
    required String mahaLord,
    required String antarLord,
    required int? lagnaHouse,
    required String tithiLabel,
  }) {
    final housePart = lagnaHouse != null
        ? 'activating House $lagnaHouse (${_houseDomainThemes[lagnaHouse - 1]}) in your Lagna chart'
        : 'touching the ${_ordinal(moonGocharaHouse)} house from your $moonSignSanskrit Janma Rashi';
    final tone = switch (moonGocharaHouse) {
      1 || 3 || 6 || 10 || 11 =>
        'Chandra Gochara favors clarity, decisive collaboration, and measurable progress.',
      2 || 4 || 5 || 7 || 9 =>
        'Steady emotional balance supports thoughtful conversations and creative follow-through.',
      _ =>
        'Move mindfully through sensitive decisions; prioritize rest, patience, and reflection over haste.',
    };
    return 'Under $tithiLabel, the transiting Moon in ${tMoon.rashiSanskrit} (${tMoon.nakshatraName}) is $housePart. Alongside your active $mahaLord–$antarLord Dasha, $tone (Interpretive Vedic guidance.)';
  }

  static String _gocharaTone(int house) {
    if (const {1, 3, 5, 6, 9, 10, 11}.contains(house)) return 'Favorable';
    if (const {2, 4, 7}.contains(house)) return 'Balanced';
    return 'Mindful';
  }

  static String _signColor(int signIdx) {
    const colors = [
      'Warm Saffron',
      'Ivory Pearl',
      'Sage Green',
      'Moonstone Silver',
      'Amber Gold',
      'Olive Leaf',
      'Soft Lavender',
      'Deep Plum',
      'Saffron Gold',
      'Slate Indigo',
      'Royal Violet',
      'Seafoam Teal',
    ];
    return colors[signIdx % 12];
  }

  static String _planetColor(String lord) {
    switch (lord) {
      case 'Sun':
        return 'Amber Gold';
      case 'Moon':
        return 'Pearl White';
      case 'Mars':
        return 'Coral Terracotta';
      case 'Mercury':
        return 'Emerald Green';
      case 'Jupiter':
        return 'Turmeric Saffron';
      case 'Venus':
        return 'Iridescent Lavender';
      case 'Saturn':
        return 'Midnight Indigo';
      default:
        return 'Royal Plum';
    }
  }

  static String _ordinal(int n) {
    if (n % 100 >= 11 && n % 100 <= 13) return '${n}th';
    return switch (n % 10) {
      1 => '${n}st',
      2 => '${n}nd',
      3 => '${n}rd',
      _ => '${n}th',
    };
  }

  static String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}
