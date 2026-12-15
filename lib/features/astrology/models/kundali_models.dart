import '../../../models/birth_details.dart';

enum AyanamsaSystem {
  lahiri('Lahiri (Chitrapaksha)', 'Standard Vedic sidereal reference (23°51\' at J2000)'),
  raman('B.V. Raman', 'Classic South Indian traditional ayanamsa'),
  kp('Krishnamurti (KP)', 'KP Stellar astrology ayanamsa');

  final String label;
  final String description;
  const AyanamsaSystem(this.label, this.description);
}

enum HouseSystem {
  wholeSign('Whole Sign (Parashari)', '1 house = 1 complete 30° Rashi from Lagna sign'),
  equalHouse('Equal House', 'Each house spans 30° from the exact Lagna degree');

  final String label;
  final String description;
  const HouseSystem(this.label, this.description);
}

enum DashaSystem {
  vimshottari('Vimshottari (120-Year)', 'Moon Nakshatra planetary period timeline');

  final String label;
  final String description;
  const DashaSystem(this.label, this.description);
}

class KundaliSettings {
  final AyanamsaSystem ayanamsa;
  final HouseSystem houseSystem;
  final DashaSystem dashaSystem;
  final bool showDegrees;
  final bool showRetrogradeAndCombust;
  final bool showD9Navamsa;

  const KundaliSettings({
    this.ayanamsa = AyanamsaSystem.lahiri,
    this.houseSystem = HouseSystem.wholeSign,
    this.dashaSystem = DashaSystem.vimshottari,
    this.showDegrees = true,
    this.showRetrogradeAndCombust = true,
    this.showD9Navamsa = true,
  });

  String get settingsSignature =>
      '${ayanamsa.name}|${houseSystem.name}|${dashaSystem.name}';

  KundaliSettings copyWith({
    AyanamsaSystem? ayanamsa,
    HouseSystem? houseSystem,
    DashaSystem? dashaSystem,
    bool? showDegrees,
    bool? showRetrogradeAndCombust,
    bool? showD9Navamsa,
  }) {
    return KundaliSettings(
      ayanamsa: ayanamsa ?? this.ayanamsa,
      houseSystem: houseSystem ?? this.houseSystem,
      dashaSystem: dashaSystem ?? this.dashaSystem,
      showDegrees: showDegrees ?? this.showDegrees,
      showRetrogradeAndCombust: showRetrogradeAndCombust ?? this.showRetrogradeAndCombust,
      showD9Navamsa: showD9Navamsa ?? this.showD9Navamsa,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is KundaliSettings &&
          ayanamsa == other.ayanamsa &&
          houseSystem == other.houseSystem &&
          dashaSystem == other.dashaSystem &&
          showDegrees == other.showDegrees &&
          showRetrogradeAndCombust == other.showRetrogradeAndCombust &&
          showD9Navamsa == other.showD9Navamsa;

  @override
  int get hashCode => Object.hash(
        ayanamsa,
        houseSystem,
        dashaSystem,
        showDegrees,
        showRetrogradeAndCombust,
        showD9Navamsa,
      );
}

enum VedicPlanet {
  sun('Su', 'Sun', 'Surya', '☉'),
  moon('Mo', 'Moon', 'Chandra', '☽'),
  mars('Ma', 'Mars', 'Mangala', '♂'),
  mercury('Me', 'Mercury', 'Budha', '☿'),
  jupiter('Ju', 'Jupiter', 'Guru', '♃'),
  venus('Ve', 'Venus', 'Shukra', '♀'),
  saturn('Sa', 'Saturn', 'Shani', '♄'),
  rahu('Ra', 'Rahu', 'Rahu (North Node)', '☊'),
  ketu('Ke', 'Ketu', 'Ketu (South Node)', '☋');

  final String shortCode;
  final String englishName;
  final String sanskritName;
  final String symbol;
  const VedicPlanet(this.shortCode, this.englishName, this.sanskritName, this.symbol);
}

enum PlanetaryDignity {
  exalted('Exalted'),
  moolatrikona('Moolatrikona'),
  ownSign('Own Sign'),
  friend('Friendly'),
  neutral('Neutral'),
  enemy('Inimical'),
  debilitated('Debilitated'),
  node('Shadow Node');

  final String label;
  const PlanetaryDignity(this.label);
}

enum BirthDataValidationStatus {
  completeExact,
  incompleteMissingTime,
  approximateTime,
  missingBirthplace,
  ambiguousBirthplace,
  unresolvedBirthplace,
  noBirthDetails,
}

class KundaliPlanetPosition {
  final VedicPlanet planet;
  final double siderealLongitude;
  final double tropicalLongitude;
  final int rashiIndex;
  final String rashiSanskrit;
  final String rashiEnglish;
  final double degreeInSign;
  final int degrees;
  final int minutes;
  final int seconds;
  final int nakshatraIndex;
  final String nakshatraName;
  final int pada;
  final String nakshatraLord;
  final int houseNumber;
  final bool isRetrograde;
  final double dailySpeedDegPerDay;
  final bool isCombust;
  final PlanetaryDignity dignity;
  final int d9SignIndex;
  final String d9SignSanskrit;
  final String d9SignEnglish;
  final int d9HouseNumber;

  const KundaliPlanetPosition({
    required this.planet,
    required this.siderealLongitude,
    required this.tropicalLongitude,
    required this.rashiIndex,
    required this.rashiSanskrit,
    required this.rashiEnglish,
    required this.degreeInSign,
    required this.degrees,
    required this.minutes,
    required this.seconds,
    required this.nakshatraIndex,
    required this.nakshatraName,
    required this.pada,
    required this.nakshatraLord,
    required this.houseNumber,
    required this.isRetrograde,
    required this.dailySpeedDegPerDay,
    required this.isCombust,
    required this.dignity,
    required this.d9SignIndex,
    required this.d9SignSanskrit,
    required this.d9SignEnglish,
    required this.d9HouseNumber,
  });

  String get shortDegreeLabel =>
      "${degrees.toString().padLeft(2, '0')}°${minutes.toString().padLeft(2, '0')}'";

  String get fullDmsLabel =>
      "${degrees.toString().padLeft(2, '0')}° ${minutes.toString().padLeft(2, '0')}' ${seconds.toString().padLeft(2, '0')}\"";

  /// Matches the concise Stitch chart notation (e.g. "Su 13°39'", "Ra® 22°50'").
  String chartTag({bool includeDegrees = true, bool showStatus = true}) {
    final retro = showStatus && isRetrograde && planet != VedicPlanet.ketu ? '®' : '';
    final combust = showStatus && isCombust ? '*' : '';
    if (!includeDegrees) {
      return '${planet.shortCode}$retro$combust';
    }
    return '${planet.shortCode}$retro$combust $shortDegreeLabel';
  }
}

class KundaliHouseInfo {
  final int houseNumber;
  final int rashiIndex;
  final String rashiSanskrit;
  final String rashiEnglish;
  final String lordName;
  final String significance;
  final List<KundaliPlanetPosition> planets;

  const KundaliHouseInfo({
    required this.houseNumber,
    required this.rashiIndex,
    required this.rashiSanskrit,
    required this.rashiEnglish,
    required this.lordName,
    required this.significance,
    required this.planets,
  });

  int get rashiNumber => rashiIndex + 1;
}

class DivisionalChartData {
  final String chartCode;
  final String title;
  final String subtitle;
  final int lagnaSignIndex;
  final String lagnaSanskrit;
  final String lagnaEnglish;
  final double lagnaDegreeInSign;
  final List<KundaliHouseInfo> houses;

  const DivisionalChartData({
    required this.chartCode,
    required this.title,
    required this.subtitle,
    required this.lagnaSignIndex,
    required this.lagnaSanskrit,
    required this.lagnaEnglish,
    required this.lagnaDegreeInSign,
    required this.houses,
  });

  int get lagnaRashiNumber => lagnaSignIndex + 1;
}

class PanchangInfo {
  final String varaName;
  final String varaLord;
  final int tithiNumber;
  final String tithiName;
  final String paksha;
  final double tithiProgressPct;
  final String nakshatraName;
  final int nakshatraPada;
  final String yogaName;
  final String karanaName;
  final String sunriseLocal;
  final String sunsetLocal;
  final bool? isDayBirth;
  final String rahukaalWindow;

  const PanchangInfo({
    required this.varaName,
    required this.varaLord,
    required this.tithiNumber,
    required this.tithiName,
    required this.paksha,
    required this.tithiProgressPct,
    required this.nakshatraName,
    required this.nakshatraPada,
    required this.yogaName,
    required this.karanaName,
    required this.sunriseLocal,
    required this.sunsetLocal,
    this.isDayBirth,
    required this.rahukaalWindow,
  });
}

class VimshottariAntardasha {
  final String mahadashaLord;
  final String antardashaLord;
  final DateTime startDate;
  final DateTime endDate;

  const VimshottariAntardasha({
    required this.mahadashaLord,
    required this.antardashaLord,
    required this.startDate,
    required this.endDate,
  });

  bool contains(DateTime dt) => !dt.isBefore(startDate) && dt.isBefore(endDate);
}

class VimshottariMahadasha {
  final String lord;
  final DateTime startDate;
  final DateTime endDate;
  final double totalYears;
  final bool isBirthBalance;
  final List<VimshottariAntardasha> antardashas;

  const VimshottariMahadasha({
    required this.lord,
    required this.startDate,
    required this.endDate,
    required this.totalYears,
    this.isBirthBalance = false,
    required this.antardashas,
  });

  bool contains(DateTime dt) => !dt.isBefore(startDate) && dt.isBefore(endDate);
}

class VimshottariDashaTimeline {
  final String birthMoonNakshatra;
  final String startingLord;
  final String birthBalanceDescription;
  final List<VimshottariMahadasha> mahadashas;

  const VimshottariDashaTimeline({
    required this.birthMoonNakshatra,
    required this.startingLord,
    required this.birthBalanceDescription,
    required this.mahadashas,
  });

  VimshottariMahadasha? mahadashaAt(DateTime dt) {
    for (final m in mahadashas) {
      if (m.contains(dt)) return m;
    }
    return mahadashas.isNotEmpty ? mahadashas.last : null;
  }

  VimshottariAntardasha? antardashaAt(DateTime dt) {
    final maha = mahadashaAt(dt);
    if (maha == null) return null;
    for (final a in maha.antardashas) {
      if (a.contains(dt)) return a;
    }
    return maha.antardashas.isNotEmpty ? maha.antardashas.last : null;
  }

  String remainingDurationLabel(DateTime dt) {
    final antar = antardashaAt(dt);
    if (antar == null) return '—';
    final diff = antar.endDate.difference(dt);
    if (diff.isNegative) return '0d';
    final totalDays = diff.inDays;
    final years = totalDays ~/ 365;
    final months = (totalDays % 365) ~/ 30;
    final days = (totalDays % 365) % 30;
    if (years > 0) return '${years}y ${months}m';
    if (months > 0) return '${months}m ${days}d';
    return '${days}d';
  }
}

class KundaliYogaIndicator {
  final String name;
  final String category; // 'Yoga' or 'Dosha'
  final bool isPresent;
  final String strengthOrSeverity;
  final String ruleSummary;
  final List<String> involvedPlanets;

  const KundaliYogaIndicator({
    required this.name,
    required this.category,
    required this.isPresent,
    required this.strengthOrSeverity,
    required this.ruleSummary,
    required this.involvedPlanets,
  });
}

class KundaliChartData {
  final String ownerName;
  final BirthDetails birthDetails;
  final String birthProfileSignature;
  final String cacheKey;
  final BirthDataValidationStatus validationStatus;
  final List<String> limitations;
  final KundaliSettings settings;

  // Time & Geographic provenance
  final DateTime? birthMomentUtc;
  final int? utcOffsetMinutes;
  final bool isDstActive;
  final String? resolvedTimezone;
  final String? resolvedPlaceLabel;
  final double? resolvedLatitude;
  final double? resolvedLongitude;
  final String timezoneNote;

  // Core Sidereal Outputs (Moon/Sun can exist even without exact time; Lagna/Houses require exact time+place)
  final double ayanamsaValueDeg;
  final bool hasAccurateLagnaAndHouses;
  final double? lagnaLongitudeDeg;
  final int? lagnaSignIndex;
  final String? lagnaSanskrit;
  final String? lagnaEnglish;
  final String? lagnaNakshatra;
  final int? lagnaPada;

  final int moonSignIndex;
  final String moonSignSanskrit;
  final String moonSignEnglish;
  final String moonNakshatra;
  final int moonPada;

  final int sunSignIndex;
  final String sunSignSanskrit;
  final String sunSignEnglish;

  final List<KundaliPlanetPosition> planets;
  final DivisionalChartData? d1Chart;
  final DivisionalChartData? d9Chart;
  final PanchangInfo birthPanchang;
  final VimshottariDashaTimeline dashaTimeline;
  final List<KundaliYogaIndicator> yogasAndDoshas;
  final DateTime computedAtUtc;

  const KundaliChartData({
    required this.ownerName,
    required this.birthDetails,
    required this.birthProfileSignature,
    required this.cacheKey,
    required this.validationStatus,
    required this.limitations,
    required this.settings,
    this.birthMomentUtc,
    this.utcOffsetMinutes,
    this.isDstActive = false,
    this.resolvedTimezone,
    this.resolvedPlaceLabel,
    this.resolvedLatitude,
    this.resolvedLongitude,
    required this.timezoneNote,
    required this.ayanamsaValueDeg,
    required this.hasAccurateLagnaAndHouses,
    this.lagnaLongitudeDeg,
    this.lagnaSignIndex,
    this.lagnaSanskrit,
    this.lagnaEnglish,
    this.lagnaNakshatra,
    this.lagnaPada,
    required this.moonSignIndex,
    required this.moonSignSanskrit,
    required this.moonSignEnglish,
    required this.moonNakshatra,
    required this.moonPada,
    required this.sunSignIndex,
    required this.sunSignSanskrit,
    required this.sunSignEnglish,
    required this.planets,
    this.d1Chart,
    this.d9Chart,
    required this.birthPanchang,
    required this.dashaTimeline,
    required this.yogasAndDoshas,
    required this.computedAtUtc,
  });

  static String computeBirthProfileSignature(BirthDetails details) {
    return [
      details.dateOfBirth.year.toString().padLeft(4, '0'),
      details.dateOfBirth.month.toString().padLeft(2, '0'),
      details.dateOfBirth.day.toString().padLeft(2, '0'),
      details.timeOfBirth.trim(),
      details.placeOfBirth.trim().toLowerCase(),
      details.timeAccuracy.name,
      details.latitude?.toStringAsFixed(4) ?? 'null',
      details.longitude?.toStringAsFixed(4) ?? 'null',
      details.timezone?.trim() ?? 'null',
    ].join('|');
  }
}

class LifeAreaGuidance {
  final String areaKey;
  final String title;
  final String alignmentLabel;
  final String guidance;
  final String natalBasis;

  const LifeAreaGuidance({
    required this.areaKey,
    required this.title,
    required this.alignmentLabel,
    required this.guidance,
    required this.natalBasis,
  });
}

class HoroscopePeriodGuidance {
  final String periodKey; // 'daily', 'weekly', 'monthly'
  final String headline;
  final String summary;
  final String focusArea;
  final String transitBasis;
  final String dashaContext;
  final String luckyColor;
  final String favorableTimeWindow;

  const HoroscopePeriodGuidance({
    required this.periodKey,
    required this.headline,
    required this.summary,
    required this.focusArea,
    required this.transitBasis,
    required this.dashaContext,
    required this.luckyColor,
    required this.favorableTimeWindow,
  });
}

class PersonalizedHoroscopeBundle {
  final DateTime generatedAtUtc;
  final String moonRashiLabel;
  final String? lagnaLabel;
  final String nakshatraLabel;
  final String currentDashaLabel;
  final PanchangInfo todayPanchang;
  final List<KundaliPlanetPosition> todayTransits;
  final Map<String, HoroscopePeriodGuidance> periods;
  final List<LifeAreaGuidance> lifeAreas;
  final bool usesAccurateHouses;

  const PersonalizedHoroscopeBundle({
    required this.generatedAtUtc,
    required this.moonRashiLabel,
    this.lagnaLabel,
    required this.nakshatraLabel,
    required this.currentDashaLabel,
    required this.todayPanchang,
    required this.todayTransits,
    required this.periods,
    required this.lifeAreas,
    required this.usesAccurateHouses,
  });
}
