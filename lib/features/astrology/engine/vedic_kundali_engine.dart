import 'dart:math' as math;
import '../../../core/constants/app_constants.dart';
import '../../../models/birth_details.dart';
import '../../profile/widgets/rashi_metadata.dart';
import '../models/kundali_models.dart';
import 'birthplace_resolver.dart';

/// Clean-room, pure-Dart Vedic astrology astronomical calculation engine using
/// Meeus / JPL Keplerian elements, ELP-2000 lunar series, light-time correction,
/// IAU precession/nutation, and configurable Sidereal Ayanamsa (Lahiri default).
class VedicKundaliEngine {
  VedicKundaliEngine._();

  static const double _deg2rad = math.pi / 180.0;
  static const double _rad2deg = 180.0 / math.pi;

  static const List<String> _dashaLords = [
    'Ketu',
    'Venus',
    'Sun',
    'Moon',
    'Mars',
    'Rahu',
    'Jupiter',
    'Saturn',
    'Mercury',
  ];

  static const Map<String, double> _dashaYears = {
    'Ketu': 7.0,
    'Venus': 20.0,
    'Sun': 6.0,
    'Moon': 10.0,
    'Mars': 7.0,
    'Rahu': 18.0,
    'Jupiter': 16.0,
    'Saturn': 19.0,
    'Mercury': 17.0,
  };

  static const List<String> _tithiNames = [
    'Pratipada',
    'Dwitiya',
    'Tritiya',
    'Chaturthi',
    'Panchami',
    'Shashthi',
    'Saptami',
    'Ashtami',
    'Navami',
    'Dashami',
    'Ekadashi',
    'Dwadashi',
    'Trayodashi',
    'Chaturdashi',
    'Purnima',
    'Pratipada',
    'Dwitiya',
    'Tritiya',
    'Chaturthi',
    'Panchami',
    'Shashthi',
    'Saptami',
    'Ashtami',
    'Navami',
    'Dashami',
    'Ekadashi',
    'Dwadashi',
    'Trayodashi',
    'Chaturdashi',
    'Amavasya',
  ];

  static const List<String> _nityaYogas = [
    'Vishkumbha',
    'Priti',
    'Ayushman',
    'Saubhagya',
    'Shobhana',
    'Atiganda',
    'Sukarma',
    'Dhriti',
    'Shoola',
    'Ganda',
    'Vriddhi',
    'Dhruva',
    'Vyaghata',
    'Harshana',
    'Vajra',
    'Siddhi',
    'Vyatipata',
    'Variyana',
    'Parigha',
    'Shiva',
    'Siddha',
    'Sadhya',
    'Shubha',
    'Shukla',
    'Brahma',
    'Indra',
    'Vaidhriti',
  ];

  static const List<String> _movableKaranas = [
    'Bava',
    'Balava',
    'Kaulava',
    'Taitila',
    'Garaja',
    'Vanija',
    'Vishti (Bhadra)',
  ];

  static const List<String> _houseSignificances = [
    'Self, vitality, temperament & path',
    'Wealth, family, speech & values',
    'Courage, siblings & communication',
    'Home, mother, comfort & roots',
    'Creativity, intellect & children',
    'Health, service & daily discipline',
    'Partnership, marriage & alliances',
    'Transformation, longevity & depth',
    'Dharma, fortune & higher wisdom',
    'Career, status & public karma',
    'Gains, networks & aspirations',
    'Rest, spirituality & release',
  ];

  static const List<String> _rashiLords = [
    'Mars', // Mesha
    'Venus', // Vrishabha
    'Mercury', // Mithuna
    'Moon', // Karka
    'Sun', // Simha
    'Mercury', // Kanya
    'Venus', // Tula
    'Mars', // Vrishchika
    'Jupiter', // Dhanu
    'Saturn', // Makara
    'Saturn', // Kumbha
    'Jupiter', // Meena
  ];

  // Natural planetary friendships (Naisargika Maitri)
  static const Map<VedicPlanet, List<String>> _naturalFriends = {
    VedicPlanet.sun: ['Moon', 'Mars', 'Jupiter'],
    VedicPlanet.moon: ['Sun', 'Mercury'],
    VedicPlanet.mars: ['Sun', 'Moon', 'Jupiter'],
    VedicPlanet.mercury: ['Sun', 'Venus'],
    VedicPlanet.jupiter: ['Sun', 'Moon', 'Mars'],
    VedicPlanet.venus: ['Mercury', 'Saturn'],
    VedicPlanet.saturn: ['Mercury', 'Venus'],
    VedicPlanet.rahu: ['Venus', 'Saturn', 'Mercury'],
    VedicPlanet.ketu: ['Mars', 'Jupiter', 'Venus'],
  };

  static const Map<VedicPlanet, List<String>> _naturalEnemies = {
    VedicPlanet.sun: ['Venus', 'Saturn'],
    VedicPlanet.moon: [],
    VedicPlanet.mars: ['Mercury'],
    VedicPlanet.mercury: ['Moon'],
    VedicPlanet.jupiter: ['Mercury', 'Venus'],
    VedicPlanet.venus: ['Sun', 'Moon'],
    VedicPlanet.saturn: ['Sun', 'Moon', 'Mars'],
    VedicPlanet.rahu: ['Sun', 'Moon', 'Mars'],
    VedicPlanet.ketu: ['Sun', 'Moon'],
  };

  /// Computes a full Kundali chart directly from authenticated user's saved
  /// [BirthDetails]. Never invents missing birth time or resolves ambiguous
  /// birthplaces arbitrarily.
  static KundaliChartData generateKundali({
    required String ownerName,
    required BirthDetails birthDetails,
    KundaliSettings settings = const KundaliSettings(),
    DateTime? calculationClockUtc,
  }) {
    final nowUtc = (calculationClockUtc ?? DateTime.now().toUtc());
    final limitations = <String>[];
    final parsedTime = BirthplaceResolver.parseBirthTime(birthDetails.timeOfBirth);
    final placeResult = BirthplaceResolver.resolve(birthDetails);

    final hasUsableTime = parsedTime.isValid && !birthDetails.hasUnknownBirthTime;
    final isApproximateTime = birthDetails.timeAccuracy == BirthTimeAccuracy.approximate;

    BirthDataValidationStatus status;
    if (!hasUsableTime) {
      status = BirthDataValidationStatus.incompleteMissingTime;
      limitations.add(
        'Exact birth time is missing — Lagna (Ascendant), house cusps, D9 Navamsa, and exact Sunrise-referenced birth moments are withheld instead of guessed. Planetary Rashi placements are computed for local solar noon.',
      );
    } else if (placeResult.status == BirthplaceResolutionStatus.missing) {
      status = BirthDataValidationStatus.missingBirthplace;
      limitations.add(
        'Birthplace is missing — Lagna (Ascendant), house placements, and local Sunrise/Sunset require geographic coordinates.',
      );
    } else if (placeResult.status == BirthplaceResolutionStatus.ambiguous) {
      status = BirthDataValidationStatus.ambiguousBirthplace;
      limitations.add(placeResult.message);
    } else if (placeResult.status == BirthplaceResolutionStatus.unresolved) {
      status = BirthDataValidationStatus.unresolvedBirthplace;
      limitations.add(placeResult.message);
    } else if (isApproximateTime) {
      status = BirthDataValidationStatus.approximateTime;
      limitations.add(
        'Birth time is marked approximate — Lagna degree and D9 Navamsa ascendant may shift by 1+ signs if birth time differs by more than a few minutes.',
      );
    } else {
      status = BirthDataValidationStatus.completeExact;
    }

    // Use noon UTC if missing place/time solely for planetary Rashi overview (without fabricating Lagna/houses!)
    final resolvedCandidate = placeResult.resolved;
    final hasResolvedGeo = resolvedCandidate != null;
    final hasAccurateLagna = hasUsableTime && hasResolvedGeo;

    final TimeConversionResult timeConversion;
    if (hasResolvedGeo) {
      timeConversion = HistoricalTimezoneResolver.toUtc(
        localDate: birthDetails.dateOfBirth,
        hour24: hasUsableTime ? parsedTime.hour24 : 12,
        minute: hasUsableTime ? parsedTime.minute : 0,
        second: hasUsableTime ? parsedTime.second : 0,
        ianaTimezone: resolvedCandidate.ianaTimezone,
      );
    } else {
      final fallbackUtc = DateTime.utc(
        birthDetails.dateOfBirth.year,
        birthDetails.dateOfBirth.month,
        birthDetails.dateOfBirth.day,
        hasUsableTime ? parsedTime.hour24 : 12,
        hasUsableTime ? parsedTime.minute : 0,
        hasUsableTime ? parsedTime.second : 0,
      );
      timeConversion = TimeConversionResult(
        utcDateTime: fallbackUtc,
        utcOffsetMinutes: 0,
        isDstActive: false,
        ianaTimezone: 'UTC',
        explanationNote: 'Birthplace timezone unresolved; planetary longitudes computed at reference UTC.',
      );
    }

    final birthUtc = timeConversion.utcDateTime;
    final jd = julianDayFromUtc(birthUtc);
    final ayanamsaDeg = computeAyanamsaDeg(jd, settings.ayanamsa);

    double? lagnaSidereal;
    int? lagnaSignIndex;
    String? lagnaSanskrit;
    String? lagnaEnglish;
    String? lagnaNakshatra;
    int? lagnaPada;
    int? d9LagnaSignIndex;
    double? d9LagnaDeg;

    if (hasAccurateLagna) {
      final lagnaTrop = _ascendantTropicalDeg(
        jd,
        resolvedCandidate.latitude,
        resolvedCandidate.longitude,
      );
      lagnaSidereal = _norm360(lagnaTrop - ayanamsaDeg);
      lagnaSignIndex = (lagnaSidereal ~/ 30) % 12;
      final lagnaMeta = RashiMetadata.all[lagnaSignIndex];
      lagnaSanskrit = lagnaMeta.sanskrit;
      lagnaEnglish = lagnaMeta.english;
      final (lNakIdx, lPada) = _nakshatraAndPada(lagnaSidereal);
      lagnaNakshatra = AppConstants.nakshatras[lNakIdx];
      lagnaPada = lPada;

      final degInLagna = lagnaSidereal % 30.0;
      d9LagnaSignIndex = _navamsaSignIndex(lagnaSignIndex, degInLagna);
      d9LagnaDeg = (degInLagna * 9.0) % 30.0;
    }

    // Compute Sun first so other planets can check combustion
    final tropSun = _sunTropicalLonDeg(jd);
    final sidSun = _norm360(tropSun - ayanamsaDeg);

    final computedPlanets = <KundaliPlanetPosition>[];
    for (final planet in VedicPlanet.values) {
      final (tropLon, sidLon, speedDeg) = _planetPositionAndSpeed(
        planet,
        jd,
        settings.ayanamsa,
      );
      final rashiIdx = (sidLon ~/ 30) % 12;
      final degInSign = sidLon % 30.0;
      final (d, m, s) = _toDms(degInSign);
      final (nakIdx, pada) = _nakshatraAndPada(sidLon);
      final nakLord = _dashaLords[nakIdx % 9];
      final d9Idx = _navamsaSignIndex(rashiIdx, degInSign);
      final rashiMeta = RashiMetadata.all[rashiIdx];
      final d9Meta = RashiMetadata.all[d9Idx];

      final isRetro = planet == VedicPlanet.rahu ||
          planet == VedicPlanet.ketu ||
          speedDeg < 0.0;
      final isCombust = _isPlanetCombust(
        planet: planet,
        planetSidereal: sidLon,
        sunSidereal: sidSun,
        isRetrograde: isRetro,
      );
      final dignity = _evaluateDignity(planet, rashiIdx, degInSign);

      final d1House = hasAccurateLagna
          ? _computeHouseNumber(
              planetLon: sidLon,
              planetSignIndex: rashiIdx,
              lagnaLon: lagnaSidereal!,
              lagnaSignIndex: lagnaSignIndex!,
              houseSystem: settings.houseSystem,
            )
          : 0;
      final d9House = hasAccurateLagna
          ? ((d9Idx - d9LagnaSignIndex! + 12) % 12) + 1
          : 0;

      computedPlanets.add(
        KundaliPlanetPosition(
          planet: planet,
          siderealLongitude: sidLon,
          tropicalLongitude: tropLon,
          rashiIndex: rashiIdx,
          rashiSanskrit: rashiMeta.sanskrit,
          rashiEnglish: rashiMeta.english,
          degreeInSign: degInSign,
          degrees: d,
          minutes: m,
          seconds: s,
          nakshatraIndex: nakIdx,
          nakshatraName: AppConstants.nakshatras[nakIdx],
          pada: pada,
          nakshatraLord: nakLord,
          houseNumber: d1House,
          isRetrograde: isRetro,
          dailySpeedDegPerDay: speedDeg,
          isCombust: isCombust,
          dignity: dignity,
          d9SignIndex: d9Idx,
          d9SignSanskrit: d9Meta.sanskrit,
          d9SignEnglish: d9Meta.english,
          d9HouseNumber: d9House,
        ),
      );
    }

    final sunPos = computedPlanets.firstWhere((p) => p.planet == VedicPlanet.sun);
    final moonPos = computedPlanets.firstWhere((p) => p.planet == VedicPlanet.moon);

    DivisionalChartData? d1Chart;
    DivisionalChartData? d9Chart;
    if (hasAccurateLagna) {
      d1Chart = _buildDivisionalChart(
        code: 'D1',
        title: 'Lagna Kundali (D1 Rashi)',
        subtitle: '${settings.houseSystem.label} • ${settings.ayanamsa.label}',
        lagnaSignIndex: lagnaSignIndex!,
        lagnaDegreeInSign: lagnaSidereal! % 30.0,
        planets: computedPlanets,
        isD9: false,
      );
      d9Chart = _buildDivisionalChart(
        code: 'D9',
        title: 'Navamsa Kundali (D9)',
        subtitle: 'Parashari 9th harmonic marriage & dharma chart',
        lagnaSignIndex: d9LagnaSignIndex!,
        lagnaDegreeInSign: d9LagnaDeg!,
        planets: computedPlanets,
        isD9: true,
      );
    }

    final birthPanchang = computePanchang(
      utcMoment: birthUtc,
      localDate: birthDetails.dateOfBirth,
      localHourMinute: hasUsableTime
          ? (parsedTime.hour24, parsedTime.minute)
          : null,
      latitude: resolvedCandidate?.latitude,
      longitude: resolvedCandidate?.longitude,
      utcOffsetMinutes: timeConversion.utcOffsetMinutes,
      ayanamsa: settings.ayanamsa,
    );

    final dashaTimeline = computeVimshottariDasha(
      birthUtc: birthUtc,
      moonSiderealDeg: moonPos.siderealLongitude,
    );

    final yogas = evaluateYogasAndDoshas(
      planets: computedPlanets,
      lagnaSignIndex: lagnaSignIndex,
      hasAccurateHouses: hasAccurateLagna,
    );

    final birthSig = KundaliChartData.computeBirthProfileSignature(birthDetails);
    final cacheKey = '$birthSig::${settings.settingsSignature}';

    return KundaliChartData(
      ownerName: ownerName.trim().isEmpty ? 'User' : ownerName.trim(),
      birthDetails: birthDetails,
      birthProfileSignature: birthSig,
      cacheKey: cacheKey,
      validationStatus: status,
      limitations: limitations,
      settings: settings,
      birthMomentUtc: birthUtc,
      utcOffsetMinutes: hasResolvedGeo ? timeConversion.utcOffsetMinutes : null,
      isDstActive: timeConversion.isDstActive,
      resolvedTimezone: hasResolvedGeo ? resolvedCandidate.ianaTimezone : null,
      resolvedPlaceLabel: hasResolvedGeo ? resolvedCandidate.displayLabel : null,
      resolvedLatitude: resolvedCandidate?.latitude,
      resolvedLongitude: resolvedCandidate?.longitude,
      timezoneNote: timeConversion.explanationNote,
      ayanamsaValueDeg: ayanamsaDeg,
      hasAccurateLagnaAndHouses: hasAccurateLagna,
      lagnaLongitudeDeg: lagnaSidereal,
      lagnaSignIndex: lagnaSignIndex,
      lagnaSanskrit: lagnaSanskrit,
      lagnaEnglish: lagnaEnglish,
      lagnaNakshatra: lagnaNakshatra,
      lagnaPada: lagnaPada,
      moonSignIndex: moonPos.rashiIndex,
      moonSignSanskrit: moonPos.rashiSanskrit,
      moonSignEnglish: moonPos.rashiEnglish,
      moonNakshatra: moonPos.nakshatraName,
      moonPada: moonPos.pada,
      sunSignIndex: sunPos.rashiIndex,
      sunSignSanskrit: sunPos.rashiSanskrit,
      sunSignEnglish: sunPos.rashiEnglish,
      planets: computedPlanets,
      d1Chart: d1Chart,
      d9Chart: d9Chart,
      birthPanchang: birthPanchang,
      dashaTimeline: dashaTimeline,
      yogasAndDoshas: yogas,
      computedAtUtc: nowUtc,
    );
  }

  /// Calculates real planetary transit positions for any UTC moment (e.g., today).
  static List<KundaliPlanetPosition> calculateTransits({
    required DateTime momentUtc,
    AyanamsaSystem ayanamsa = AyanamsaSystem.lahiri,
    int? natalLagnaSignIndex,
  }) {
    final jd = julianDayFromUtc(momentUtc.toUtc());
    final ay = computeAyanamsaDeg(jd, ayanamsa);
    final sidSun = _norm360(_sunTropicalLonDeg(jd) - ay);

    return VedicPlanet.values.map((planet) {
      final (tropLon, sidLon, speed) = _planetPositionAndSpeed(planet, jd, ayanamsa);
      final rashiIdx = (sidLon ~/ 30) % 12;
      final degInSign = sidLon % 30.0;
      final (d, m, s) = _toDms(degInSign);
      final (nakIdx, pada) = _nakshatraAndPada(sidLon);
      final d9Idx = _navamsaSignIndex(rashiIdx, degInSign);
      final rashiMeta = RashiMetadata.all[rashiIdx];
      final d9Meta = RashiMetadata.all[d9Idx];
      final isRetro = planet == VedicPlanet.rahu ||
          planet == VedicPlanet.ketu ||
          speed < 0.0;
      final houseFromLagna = natalLagnaSignIndex != null
          ? ((rashiIdx - natalLagnaSignIndex + 12) % 12) + 1
          : 0;

      return KundaliPlanetPosition(
        planet: planet,
        siderealLongitude: sidLon,
        tropicalLongitude: tropLon,
        rashiIndex: rashiIdx,
        rashiSanskrit: rashiMeta.sanskrit,
        rashiEnglish: rashiMeta.english,
        degreeInSign: degInSign,
        degrees: d,
        minutes: m,
        seconds: s,
        nakshatraIndex: nakIdx,
        nakshatraName: AppConstants.nakshatras[nakIdx],
        pada: pada,
        nakshatraLord: _dashaLords[nakIdx % 9],
        houseNumber: houseFromLagna,
        isRetrograde: isRetro,
        dailySpeedDegPerDay: speed,
        isCombust: _isPlanetCombust(
          planet: planet,
          planetSidereal: sidLon,
          sunSidereal: sidSun,
          isRetrograde: isRetro,
        ),
        dignity: _evaluateDignity(planet, rashiIdx, degInSign),
        d9SignIndex: d9Idx,
        d9SignSanskrit: d9Meta.sanskrit,
        d9SignEnglish: d9Meta.english,
        d9HouseNumber: 0,
      );
    }).toList();
  }

  static PanchangInfo computePanchang({
    required DateTime utcMoment,
    required DateTime localDate,
    (int, int)? localHourMinute,
    double? latitude,
    double? longitude,
    required int utcOffsetMinutes,
    AyanamsaSystem ayanamsa = AyanamsaSystem.lahiri,
  }) {
    final jd = julianDayFromUtc(utcMoment);
    final ay = computeAyanamsaDeg(jd, ayanamsa);
    final sunSid = _norm360(_sunTropicalLonDeg(jd) - ay);
    final moonSid = _norm360(_moonTropicalLonDeg(jd) - ay);

    // Vara
    const varaNames = [
      'Ravivara (Sunday)',
      'Somavara (Monday)',
      'Mangalavara (Tuesday)',
      'Budhavara (Wednesday)',
      'Guruvara (Thursday)',
      'Shukravara (Friday)',
      'Shanivara (Saturday)',
    ];
    const varaLords = ['Sun', 'Moon', 'Mars', 'Mercury', 'Jupiter', 'Venus', 'Saturn'];
    final wdIdx = localDate.weekday % 7; // Sunday = 7 % 7 = 0

    // Tithi (12 deg per tithi)
    final diff = _norm360(moonSid - sunSid);
    final tithiZeroIdx = (diff ~/ 12.0) % 30;
    final tithiNum = tithiZeroIdx + 1;
    final paksha = tithiNum <= 15 ? 'Shukla Paksha' : 'Krishna Paksha';
    final progressPct = ((diff % 12.0) / 12.0) * 100.0;

    // Nakshatra
    final (nakIdx, pada) = _nakshatraAndPada(moonSid);

    // Yoga
    final yogaSpan = 360.0 / 27.0;
    final yogaIdx = (_norm360(sunSid + moonSid) ~/ yogaSpan) % 27;

    // Karana (half-tithi, 6 deg each)
    final karanaHalfIdx = (diff ~/ 6.0) % 60;
    final karanaName = _karanaName(karanaHalfIdx);

    // Sunrise / Sunset
    String sunriseStr = 'Location needed';
    String sunsetStr = 'Location needed';
    String rahukaalStr = 'Location needed';
    bool? isDayBirth;

    if (latitude != null && longitude != null) {
      final (riseMin, setMin) = _computeSunriseSunsetLocalMinutes(
        localDate: localDate,
        latitudeDeg: latitude,
        longitudeDeg: longitude,
        utcOffsetMinutes: utcOffsetMinutes,
      );
      if (riseMin != null && setMin != null) {
        sunriseStr = _formatMinutesAs12Hour(riseMin);
        sunsetStr = _formatMinutesAs12Hour(setMin);

        final dayLen = setMin - riseMin;
        // 0=Sun(8th), 1=Mon(2nd), 2=Tue(7th), 3=Wed(5th), 4=Thu(6th), 5=Fri(4th), 6=Sat(3rd)
        const rahuOctant = [7, 1, 6, 4, 5, 3, 2];
        final octant = rahuOctant[wdIdx];
        final rStart = riseMin + (dayLen * octant / 8.0);
        final rEnd = riseMin + (dayLen * (octant + 1) / 8.0);
        rahukaalStr = '${_formatMinutesAs12Hour(rStart)} – ${_formatMinutesAs12Hour(rEnd)}';

        if (localHourMinute != null) {
          final birthMin = localHourMinute.$1 * 60.0 + localHourMinute.$2;
          isDayBirth = birthMin >= riseMin && birthMin < setMin;
        }
      } else {
        sunriseStr = 'Polar cycle';
        sunsetStr = 'Polar cycle';
        rahukaalStr = 'Polar cycle';
      }
    }

    return PanchangInfo(
      varaName: varaNames[wdIdx],
      varaLord: varaLords[wdIdx],
      tithiNumber: tithiNum,
      tithiName: _tithiNames[tithiZeroIdx],
      paksha: paksha,
      tithiProgressPct: progressPct,
      nakshatraName: AppConstants.nakshatras[nakIdx],
      nakshatraPada: pada,
      yogaName: _nityaYogas[yogaIdx],
      karanaName: karanaName,
      sunriseLocal: sunriseStr,
      sunsetLocal: sunsetStr,
      isDayBirth: isDayBirth,
      rahukaalWindow: rahukaalStr,
    );
  }

  static VimshottariDashaTimeline computeVimshottariDasha({
    required DateTime birthUtc,
    required double moonSiderealDeg,
  }) {
    const nakSpan = 360.0 / 27.0;
    const meanTropicalYearDays = 365.2425;

    final nakIdx = (_norm360(moonSiderealDeg) / nakSpan).floor() % 27;
    final startLordIdx = nakIdx % 9;
    final fractionElapsed = (_norm360(moonSiderealDeg) % nakSpan) / nakSpan;
    final fractionRemaining = 1.0 - fractionElapsed;

    final firstLord = _dashaLords[startLordIdx];
    final firstTotalYears = _dashaYears[firstLord]!;
    final remainingFirstYears = firstTotalYears * fractionRemaining;

    final elapsedBeforeBirthDays =
        (firstTotalYears * fractionElapsed * meanTropicalYearDays).round();
    final theoreticalFirstStart =
        birthUtc.subtract(Duration(days: elapsedBeforeBirthDays));

    final remYearsInt = remainingFirstYears.floor();
    final remMonthsInt = ((remainingFirstYears - remYearsInt) * 12).floor();
    final balanceDesc =
        '$firstLord balance at birth: ${remYearsInt}y ${remMonthsInt}m (${AppConstants.nakshatras[nakIdx]})';

    final mahadashas = <VimshottariMahadasha>[];
    var cursor = theoreticalFirstStart;

    for (var i = 0; i < 9; i++) {
      final lord = _dashaLords[(startLordIdx + i) % 9];
      final years = _dashaYears[lord]!;
      final totalDays = (years * meanTropicalYearDays).round();
      final mahaEnd = cursor.add(Duration(days: totalDays));

      // Antardashas within this Mahadasha
      final lordBaseIdx = _dashaLords.indexOf(lord);
      final antardashas = <VimshottariAntardasha>[];
      var aCursor = cursor;
      for (var j = 0; j < 9; j++) {
        final aLord = _dashaLords[(lordBaseIdx + j) % 9];
        final aYears = _dashaYears[aLord]!;
        final aDays = (years * (aYears / 120.0) * meanTropicalYearDays).round();
        final aEnd = j == 8 ? mahaEnd : aCursor.add(Duration(days: aDays));
        if (aEnd.isAfter(birthUtc)) {
          antardashas.add(
            VimshottariAntardasha(
              mahadashaLord: lord,
              antardashaLord: aLord,
              startDate: aCursor.isBefore(birthUtc) ? birthUtc : aCursor,
              endDate: aEnd,
            ),
          );
        }
        aCursor = aEnd;
      }

      mahadashas.add(
        VimshottariMahadasha(
          lord: lord,
          startDate: i == 0 ? birthUtc : cursor,
          endDate: mahaEnd,
          totalYears: years,
          isBirthBalance: i == 0,
          antardashas: antardashas,
        ),
      );
      cursor = mahaEnd;
    }

    return VimshottariDashaTimeline(
      birthMoonNakshatra: AppConstants.nakshatras[nakIdx],
      startingLord: firstLord,
      birthBalanceDescription: balanceDesc,
      mahadashas: mahadashas,
    );
  }

  static List<KundaliYogaIndicator> evaluateYogasAndDoshas({
    required List<KundaliPlanetPosition> planets,
    required int? lagnaSignIndex,
    required bool hasAccurateHouses,
  }) {
    final indicators = <KundaliYogaIndicator>[];
    final byPlanet = {for (final p in planets) p.planet: p};
    final sun = byPlanet[VedicPlanet.sun]!;
    final moon = byPlanet[VedicPlanet.moon]!;
    final mars = byPlanet[VedicPlanet.mars]!;
    final mercury = byPlanet[VedicPlanet.mercury]!;
    final jupiter = byPlanet[VedicPlanet.jupiter]!;
    final venus = byPlanet[VedicPlanet.venus]!;
    final saturn = byPlanet[VedicPlanet.saturn]!;
    final rahu = byPlanet[VedicPlanet.rahu]!;
    final ketu = byPlanet[VedicPlanet.ketu]!;

    // 1. Gajakesari Yoga (Jupiter in 1, 4, 7, 10 from Moon)
    final jupFromMoon = ((jupiter.rashiIndex - moon.rashiIndex + 12) % 12) + 1;
    final hasGajakesari = const {1, 4, 7, 10}.contains(jupFromMoon);
    indicators.add(
      KundaliYogaIndicator(
        name: 'Gajakesari Yoga',
        category: 'Yoga',
        isPresent: hasGajakesari,
        strengthOrSeverity: hasGajakesari
            ? (jupiter.dignity == PlanetaryDignity.exalted ||
                    jupiter.dignity == PlanetaryDignity.ownSign
                ? 'Strong'
                : 'Active')
            : 'Not formed',
        ruleSummary: hasGajakesari
            ? 'Jupiter sits in house $jupFromMoon from natal Moon, classically supporting wisdom, poise, and enduring goodwill.'
            : 'Jupiter is in house $jupFromMoon from Moon rather than a mutual Kendra (1, 4, 7, 10).',
        involvedPlanets: ['Jupiter', 'Moon'],
      ),
    );

    // 2. Budhaditya Yoga (Sun + Mercury same sign)
    final sameSignSuMe = sun.rashiIndex == mercury.rashiIndex;
    indicators.add(
      KundaliYogaIndicator(
        name: 'Budhaditya Yoga',
        category: 'Yoga',
        isPresent: sameSignSuMe,
        strengthOrSeverity: !sameSignSuMe
            ? 'Not formed'
            : (mercury.isCombust ? 'Mild (Combust)' : 'Strong'),
        ruleSummary: sameSignSuMe
            ? (mercury.isCombust
                ? 'Sun and Mercury share ${sun.rashiSanskrit}, though close solar orb (${(sun.siderealLongitude - mercury.siderealLongitude).abs().toStringAsFixed(1)}°) moderates expression.'
                : 'Sun and Mercury unite cleanly in ${sun.rashiSanskrit}, aiding clarity, analysis, and articulation.')
            : 'Sun (${sun.rashiSanskrit}) and Mercury (${mercury.rashiSanskrit}) occupy separate signs.',
        involvedPlanets: ['Sun', 'Mercury'],
      ),
    );

    // 3. Chandra-Mangala Yoga (Moon + Mars conjunction or 1/7 opposition)
    final marsFromMoon = ((mars.rashiIndex - moon.rashiIndex + 12) % 12) + 1;
    final hasChandraMangala = marsFromMoon == 1 || marsFromMoon == 7;
    indicators.add(
      KundaliYogaIndicator(
        name: 'Chandra-Mangala Yoga',
        category: 'Yoga',
        isPresent: hasChandraMangala,
        strengthOrSeverity: hasChandraMangala ? 'Present' : 'Not formed',
        ruleSummary: hasChandraMangala
            ? 'Moon and Mars stand in a ${marsFromMoon == 1 ? 'conjunction' : '1–7 opposition'}, blending emotional drive with initiative.'
            : 'Moon and Mars are placed without a 1–7 axis link.',
        involvedPlanets: ['Moon', 'Mars'],
      ),
    );

    // 4. Mangal Dosha (House 1, 2, 4, 7, 8, 12 from Lagna — requires exact Lagna!)
    if (hasAccurateHouses && lagnaSignIndex != null) {
      final marsHouse = mars.houseNumber;
      const doshaHouses = {1, 2, 4, 7, 8, 12};
      final rawManglik = doshaHouses.contains(marsHouse);
      final dignityExempt = mars.dignity == PlanetaryDignity.ownSign ||
          mars.dignity == PlanetaryDignity.exalted ||
          mars.dignity == PlanetaryDignity.moolatrikona;
      final manglikActive = rawManglik && !dignityExempt;
      indicators.add(
        KundaliYogaIndicator(
          name: 'Mangal Dosha (Kuja Dosha)',
          category: 'Dosha',
          isPresent: manglikActive,
          strengthOrSeverity: !rawManglik
              ? 'Absent'
              : (dignityExempt ? 'Cancelled (${mars.dignity.label})' : 'Present (House $marsHouse)'),
          ruleSummary: !rawManglik
              ? 'Mars sits in House $marsHouse from Lagna, outside the traditional Mangal Dosha houses (1, 2, 4, 7, 8, 12).'
              : (dignityExempt
                  ? 'Mars occupies House $marsHouse, but ${mars.dignity.label} dignity in ${mars.rashiSanskrit} provides classical cancellation.'
                  : 'Mars in House $marsHouse from Lagna activates Mangal Dosha; interpretive compatibility checks partner Mars placement.'),
          involvedPlanets: ['Mars'],
        ),
      );
    } else {
      indicators.add(
        const KundaliYogaIndicator(
          name: 'Mangal Dosha (Kuja Dosha)',
          category: 'Dosha',
          isPresent: false,
          strengthOrSeverity: 'Needs exact time',
          ruleSummary:
              'House-based Mangal Dosha from Lagna cannot be verified without exact local birth time and resolved birthplace.',
          involvedPlanets: ['Mars'],
        ),
      );
    }

    // 5. Kaal Sarp Check (all 7 physical planets on one hemisphere between Rahu and Ketu)
    final rahuLon = rahu.siderealLongitude;
    final physicals = [sun, moon, mars, mercury, jupiter, venus, saturn];
    final allArc1 = physicals.every((p) => _norm360(p.siderealLongitude - rahuLon) < 180.0);
    final allArc2 = physicals.every((p) => _norm360(p.siderealLongitude - ketu.siderealLongitude) < 180.0);
    final hasKaalSarp = allArc1 || allArc2;
    indicators.add(
      KundaliYogaIndicator(
        name: 'Kaal Sarp Axis Check',
        category: 'Dosha',
        isPresent: hasKaalSarp,
        strengthOrSeverity: hasKaalSarp ? 'Active Hemisphere' : 'Not present',
        ruleSummary: hasKaalSarp
            ? 'All seven physical grahas fall along one half of the Rahu–Ketu nodal axis (${rahu.rashiSanskrit}–${ketu.rashiSanskrit}).'
            : 'Planetary placements span both sides of the Rahu–Ketu nodal axis.',
        involvedPlanets: ['Rahu', 'Ketu'],
      ),
    );

    // 6. Pancha Mahapurusha check (Mars, Mercury, Jupiter, Venus, Saturn in Kendra & own/exalted sign)
    if (hasAccurateHouses) {
      const kendras = {1, 4, 7, 10};
      const names = {
        VedicPlanet.mars: 'Ruchaka Yoga',
        VedicPlanet.mercury: 'Bhadra Yoga',
        VedicPlanet.jupiter: 'Hamsa Yoga',
        VedicPlanet.venus: 'Malavya Yoga',
        VedicPlanet.saturn: 'Shasha Yoga',
      };
      final activeMahapurusha = <String>[];
      for (final entry in names.entries) {
        final pos = byPlanet[entry.key]!;
        final strongDignity = pos.dignity == PlanetaryDignity.exalted ||
            pos.dignity == PlanetaryDignity.ownSign ||
            pos.dignity == PlanetaryDignity.moolatrikona;
        if (kendras.contains(pos.houseNumber) && strongDignity) {
          activeMahapurusha.add('${entry.value} (${pos.planet.englishName} in H${pos.houseNumber})');
        }
      }
      if (activeMahapurusha.isNotEmpty) {
        indicators.add(
          KundaliYogaIndicator(
            name: 'Pancha Mahapurusha Yoga',
            category: 'Yoga',
            isPresent: true,
            strengthOrSeverity: activeMahapurusha.length > 1 ? 'Multiple Strong' : 'Strong',
            ruleSummary:
                '${activeMahapurusha.join(', ')} formed by Kendra placement in own or exalted sign.',
            involvedPlanets: activeMahapurusha,
          ),
        );
      }
    }

    return indicators;
  }

  // ==================== CORE ASTRONOMICAL MATH ====================

  static double julianDayFromUtc(DateTime utc) {
    final dt = utc.toUtc();
    var y = dt.year;
    var m = dt.month;
    final dayFraction =
        (dt.hour + dt.minute / 60.0 + dt.second / 3600.0 + dt.millisecond / 3600000.0) /
            24.0;
    final d = dt.day + dayFraction;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = y ~/ 100;
    final b = 2 - a + (a ~/ 4);
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        d +
        b -
        1524.5;
  }

  static double computeAyanamsaDeg(double jd, AyanamsaSystem system) {
    final t = (jd - 2451545.0) / 36525.0;
    final omega = _norm360(125.04452 - 1934.136261 * t) * _deg2rad;
    final lSun = _norm360(280.4665 + 36000.7698 * t) * _deg2rad;
    final lMoon = _norm360(218.3165 + 481267.8813 * t) * _deg2rad;
    final dpsiArcsec = -17.20 * math.sin(omega) -
        1.32 * math.sin(2.0 * lSun) -
        0.23 * math.sin(2.0 * lMoon) +
        0.21 * math.sin(2.0 * omega);

    // Lahiri Chitrapaksha reference at J2000 = 23°51'17" (23.85472°)
    final lahiri =
        23.85472 + (5028.796195 * t + 1.11113 * t * t) / 3600.0 + dpsiArcsec / 3600.0;
    switch (system) {
      case AyanamsaSystem.lahiri:
        return lahiri;
      case AyanamsaSystem.raman:
        return lahiri - 1.4460;
      case AyanamsaSystem.kp:
        return lahiri - 0.0972;
    }
  }

  static double _nutationLongitudeDeg(double jd) {
    final t = (jd - 2451545.0) / 36525.0;
    final omega = _norm360(125.04452 - 1934.136261 * t) * _deg2rad;
    final lSun = _norm360(280.4665 + 36000.7698 * t) * _deg2rad;
    final lMoon = _norm360(218.3165 + 481267.8813 * t) * _deg2rad;
    return (-17.20 * math.sin(omega) -
            1.32 * math.sin(2.0 * lSun) -
            0.23 * math.sin(2.0 * lMoon) +
            0.21 * math.sin(2.0 * omega)) /
        3600.0;
  }

  static double _trueObliquityDeg(double jd) {
    final t = (jd - 2451545.0) / 36525.0;
    final eps0 = 23.43929111 -
        (46.8150 * t + 0.00059 * t * t - 0.001813 * t * t * t) / 3600.0;
    final omega = _norm360(125.04452 - 1934.136261 * t) * _deg2rad;
    final lSun = _norm360(280.4665 + 36000.7698 * t) * _deg2rad;
    final lMoon = _norm360(218.3165 + 481267.8813 * t) * _deg2rad;
    final depsArcsec = 9.20 * math.cos(omega) +
        0.57 * math.cos(2.0 * lSun) +
        0.10 * math.cos(2.0 * lMoon) -
        0.09 * math.cos(2.0 * omega);
    return eps0 + depsArcsec / 3600.0;
  }

  static double _sunTropicalLonDeg(double jd) {
    final t = (jd - 2451545.0) / 36525.0;
    final l0 = _norm360(280.46646 + 36000.76983 * t + 0.0003032 * t * t);
    final m =
        _norm360(357.52911 + 35999.05029 * t - 0.0001537 * t * t) * _deg2rad;
    final c = (1.914602 - 0.004817 * t - 0.000014 * t * t) * math.sin(m) +
        (0.019993 - 0.000101 * t) * math.sin(2.0 * m) +
        0.000289 * math.sin(3.0 * m);
    final trueLon = l0 + c;
    final omega = _norm360(125.04 - 1934.136 * t) * _deg2rad;
    return _norm360(trueLon - 0.00569 - 0.00478 * math.sin(omega));
  }

  static double _moonTropicalLonDeg(double jd) {
    final t = (jd - 2451545.0) / 36525.0;
    final t2 = t * t;
    final t3 = t2 * t;
    final t4 = t3 * t;

    final lp = _norm360(
      218.3164477 +
          481267.88123421 * t -
          0.0015786 * t2 +
          t3 / 538841.0 -
          t4 / 65194000.0,
    );
    final d = _norm360(
          297.8501921 +
              445267.1114034 * t -
              0.0018819 * t2 +
              t3 / 545868.0 -
              t4 / 113065000.0,
        ) *
        _deg2rad;
    final m = _norm360(
          357.5291092 + 35999.0502909 * t - 0.0001536 * t2 + t3 / 24490000.0,
        ) *
        _deg2rad;
    final mp = _norm360(
          134.9633964 +
              477198.8675055 * t +
              0.0087414 * t2 +
              t3 / 69699.0 -
              t4 / 14712000.0,
        ) *
        _deg2rad;
    final f = _norm360(
          93.2720950 +
              483202.0175233 * t -
              0.0036539 * t2 -
              t3 / 3526000.0 +
              t4 / 863310000.0,
        ) *
        _deg2rad;

    final eFactor = 1.0 - 0.002516 * t - 0.0000074 * t2;
    final a1 = _norm360(119.75 + 131.849 * t) * _deg2rad;
    final a2 = _norm360(53.09 + 479264.290 * t) * _deg2rad;

    const terms = <(int, int, int, int, double)>[
      (0, 0, 1, 0, 6288774),
      (2, 0, -1, 0, 1274027),
      (2, 0, 0, 0, 658314),
      (0, 0, 2, 0, 213618),
      (0, 1, 0, 0, -185116),
      (0, 0, 0, 2, -114332),
      (2, 0, -2, 0, 58793),
      (2, -1, -1, 0, 57066),
      (2, 0, 1, 0, 53322),
      (2, -1, 0, 0, 45758),
      (0, 1, -1, 0, -40923),
      (1, 0, 0, 0, -34720),
      (0, 1, 1, 0, -30383),
      (2, 0, 0, -2, 15327),
      (0, 0, 1, 2, -12528),
      (0, 0, 1, -2, 10980),
      (4, 0, -1, 0, 10675),
      (0, 0, 3, 0, 10034),
      (4, 0, -2, 0, 8548),
      (2, 1, -1, 0, -7888),
      (2, 1, 0, 0, -6766),
      (1, 0, -1, 0, -5163),
      (1, 1, 0, 0, 4987),
      (2, -1, 1, 0, 4036),
      (2, 0, 2, 0, 3994),
      (4, 0, 0, 0, 3861),
      (2, 0, -3, 0, 3665),
      (0, 1, -2, 0, -2689),
      (2, 0, -1, 2, -2602),
      (2, -1, -2, 0, 2390),
      (1, 0, 1, 0, -2348),
      (2, -2, 0, 0, 2236),
      (0, 1, 2, 0, -2120),
      (0, 2, 0, 0, -2069),
      (2, -2, -1, 0, 2048),
      (2, 0, 1, -2, -1773),
      (2, 0, 0, 2, -1595),
      (4, -1, -1, 0, 1215),
      (0, 0, 2, 2, -1110),
      (3, 0, -1, 0, -892),
      (2, 1, 1, 0, -810),
      (4, -1, -2, 0, 759),
      (0, 2, -1, 0, -713),
      (2, 2, -1, 0, -700),
      (2, 1, -2, 0, 691),
      (2, -1, 0, -2, 596),
      (4, 0, 1, 0, 549),
      (0, 0, 4, 0, 537),
      (4, -1, 0, 0, 520),
      (1, 0, -2, 0, -487),
      (2, 1, 0, -2, -399),
      (0, 0, 2, -2, -381),
      (1, 1, 1, 0, 351),
      (3, 0, -2, 0, -340),
      (4, 0, -3, 0, 330),
      (2, -1, 2, 0, 327),
      (0, 2, 1, 0, -323),
      (1, 1, -1, 0, 299),
      (2, 0, 3, 0, 294),
    ];

    var sl = 0.0;
    for (final term in terms) {
      final (cd, cm, cmp, cf, coeff) = term;
      final ePow = cm.abs();
      final factor = ePow == 0 ? 1.0 : (ePow == 1 ? eFactor : eFactor * eFactor);
      sl += coeff * factor * math.sin(cd * d + cm * m + cmp * mp + cf * f);
    }
    sl += 3958.0 * math.sin(a1) +
        1962.0 * math.sin(lp * _deg2rad - f) +
        318.0 * math.sin(a2);

    return _norm360(lp + sl / 1000000.0 + _nutationLongitudeDeg(jd));
  }

  static double _meanRahuTropicalLonDeg(double jd) {
    final t = (jd - 2451545.0) / 36525.0;
    return _norm360(
      125.0445479 -
          1934.1362891 * t +
          0.0020754 * t * t +
          t * t * t / 467441.0 -
          t * t * t * t / 60616000.0 +
          _nutationLongitudeDeg(jd),
    );
  }

  // Standish JPL J2000 elements (1800–2050)
  static const Map<String, List<double>> _jplElements = {
    'Earth': [
      1.00000261,
      0.01671123,
      -0.00004392,
      -0.00001531,
      -0.01294668,
      100.46457166,
      35999.37244981,
      102.93768193,
      0.32327364,
      0.0,
      0.0,
    ],
    'Mercury': [
      0.38709927,
      0.20563593,
      0.00001906,
      7.00497902,
      -0.00594749,
      252.25032350,
      149472.67411175,
      77.45779628,
      0.16047689,
      48.33076593,
      -0.12534081,
    ],
    'Venus': [
      0.72333566,
      0.00677672,
      -0.00004107,
      3.39467605,
      -0.00078890,
      181.97909950,
      58517.81538729,
      131.60246718,
      0.00268329,
      76.67984255,
      -0.27769418,
    ],
    'Mars': [
      1.52371034,
      0.09339410,
      0.00007882,
      1.84969142,
      -0.00813131,
      -4.55343205,
      19140.30268499,
      -23.94362959,
      0.44441088,
      49.55953891,
      -0.29257343,
    ],
    'Jupiter': [
      5.20288700,
      0.04838624,
      -0.00013253,
      1.30439695,
      -0.00183714,
      34.39644051,
      3034.74612775,
      14.72847983,
      0.21252668,
      100.47390909,
      0.20469106,
    ],
    'Saturn': [
      9.53667594,
      0.05386179,
      -0.00050991,
      2.48599187,
      0.00193609,
      49.95424423,
      1222.49362201,
      92.59887831,
      -0.41897216,
      113.66242448,
      -0.28867794,
    ],
  };

  static (double, double, double) _helioXyz(String key, double jd) {
    final t = (jd - 2451545.0) / 36525.0;
    final el = _jplElements[key]!;
    final a = el[0];
    final e = el[1] + el[2] * t;
    final inc = (el[3] + el[4] * t) * _deg2rad;
    final l = el[5] + el[6] * t;
    final wb = el[7] + el[8] * t;
    final omDeg = el[9] + el[10] * t;
    final om = omDeg * _deg2rad;
    final w = (wb - omDeg) * _deg2rad;

    var mDeg = _norm360(l - wb);
    if (key == 'Jupiter') {
      const f = 38.35125000;
      mDeg += -0.00012452 * t * t +
          0.06064060 * math.cos((f * t) * _deg2rad) -
          0.35635438 * math.sin((f * t) * _deg2rad);
    } else if (key == 'Saturn') {
      const f = 38.35125000;
      mDeg += 0.00025899 * t * t -
          0.13434469 * math.cos((f * t) * _deg2rad) +
          0.87320147 * math.sin((f * t) * _deg2rad);
    }

    final m = mDeg * _deg2rad;
    var eccAnom = m + e * math.sin(m);
    for (var i = 0; i < 8; i++) {
      final dE = (m - (eccAnom - e * math.sin(eccAnom))) /
          (1.0 - e * math.cos(eccAnom));
      eccAnom += dE;
      if (dE.abs() < 1e-11) break;
    }

    final xp = a * (math.cos(eccAnom) - e);
    final yp = a * math.sqrt(1.0 - e * e) * math.sin(eccAnom);

    final cw = math.cos(w);
    final sw = math.sin(w);
    final cO = math.cos(om);
    final sO = math.sin(om);
    final cI = math.cos(inc);
    final sI = math.sin(inc);

    final x = (cw * cO - sw * sO * cI) * xp + (-sw * cO - cw * sO * cI) * yp;
    final y = (cw * sO + sw * cO * cI) * xp + (-sw * sO + cw * cO * cI) * yp;
    final z = (sw * sI) * xp + (cw * sI) * yp;
    return (x, y, z);
  }

  static double _geocentricPlanetTropicalLon(String key, double jd) {
    final (xe, ye, ze) = _helioXyz('Earth', jd);
    var (xp, yp, zp) = _helioXyz(key, jd);
    final dx0 = xp - xe;
    final dy0 = yp - ye;
    final dz0 = zp - ze;
    final dist = math.sqrt(dx0 * dx0 + dy0 * dy0 + dz0 * dz0);
    final tau = 0.0057755183 * dist;
    (xp, yp, zp) = _helioXyz(key, jd - tau);
    final dx = xp - xe;
    final dy = yp - ye;

    final t = (jd - 2451545.0) / 36525.0;
    final precess = (5028.796195 * t + 1.11113 * t * t) / 3600.0;
    final lonJ2000 = _norm360(math.atan2(dy, dx) * _rad2deg);
    return _norm360(lonJ2000 + precess + _nutationLongitudeDeg(jd));
  }

  static double _tropicalLongitudeForPlanet(VedicPlanet planet, double jd) {
    switch (planet) {
      case VedicPlanet.sun:
        return _sunTropicalLonDeg(jd);
      case VedicPlanet.moon:
        return _moonTropicalLonDeg(jd);
      case VedicPlanet.mercury:
        return _geocentricPlanetTropicalLon('Mercury', jd);
      case VedicPlanet.venus:
        return _geocentricPlanetTropicalLon('Venus', jd);
      case VedicPlanet.mars:
        return _geocentricPlanetTropicalLon('Mars', jd);
      case VedicPlanet.jupiter:
        return _geocentricPlanetTropicalLon('Jupiter', jd);
      case VedicPlanet.saturn:
        return _geocentricPlanetTropicalLon('Saturn', jd);
      case VedicPlanet.rahu:
        return _meanRahuTropicalLonDeg(jd);
      case VedicPlanet.ketu:
        return _norm360(_meanRahuTropicalLonDeg(jd) + 180.0);
    }
  }

  static (double, double, double) _planetPositionAndSpeed(
    VedicPlanet planet,
    double jd,
    AyanamsaSystem system,
  ) {
    final tropNow = _tropicalLongitudeForPlanet(planet, jd);
    final ayNow = computeAyanamsaDeg(jd, system);
    final sidNow = _norm360(tropNow - ayNow);

    final sidPrev = _norm360(
      _tropicalLongitudeForPlanet(planet, jd - 0.25) -
          computeAyanamsaDeg(jd - 0.25, system),
    );
    final sidNext = _norm360(
      _tropicalLongitudeForPlanet(planet, jd + 0.25) -
          computeAyanamsaDeg(jd + 0.25, system),
    );
    final speed = _norm180(sidNext - sidPrev) * 2.0; // deg/day across +/-0.25d window
    return (tropNow, sidNow, speed);
  }

  static double _ascendantTropicalDeg(
    double jd,
    double latDeg,
    double lonDeg,
  ) {
    final t = (jd - 2451545.0) / 36525.0;
    final gmst = _norm360(
      280.46061837 +
          360.98564736629 * (jd - 2451545.0) +
          0.000387933 * t * t -
          t * t * t / 38710000.0,
    );
    final eps = _trueObliquityDeg(jd) * _deg2rad;
    final dpsi = _nutationLongitudeDeg(jd);
    final gast = gmst + dpsi * math.cos(eps);
    final lst = _norm360(gast + lonDeg) * _deg2rad;
    final lat = latDeg * _deg2rad;

    final y = math.cos(lst);
    final x = -(math.sin(eps) * math.tan(lat) + math.cos(eps) * math.sin(lst));
    return _norm360(math.atan2(y, x) * _rad2deg);
  }

  static (int, int, int) _toDms(double degInSign) {
    final totalSec = (degInSign * 3600.0).round();
    final d = (totalSec ~/ 3600).clamp(0, 29);
    final m = ((totalSec % 3600) ~/ 60).clamp(0, 59);
    final s = (totalSec % 60).clamp(0, 59);
    return (d, m, s);
  }

  static (int, int) _nakshatraAndPada(double siderealLon) {
    final norm = _norm360(siderealLon);
    const nakSpan = 360.0 / 27.0;
    const padaSpan = nakSpan / 4.0;
    final nakIdx = (norm / nakSpan).floor() % 27;
    final pada = (((norm % nakSpan) / padaSpan).floor() + 1).clamp(1, 4);
    return (nakIdx, pada);
  }

  static int _navamsaSignIndex(int rashiIndex, double degreeInSign) {
    final navPart = (degreeInSign / (30.0 / 9.0)).floor().clamp(0, 8);
    return (rashiIndex * 9 + navPart) % 12;
  }

  static int _computeHouseNumber({
    required double planetLon,
    required int planetSignIndex,
    required double lagnaLon,
    required int lagnaSignIndex,
    required HouseSystem houseSystem,
  }) {
    if (houseSystem == HouseSystem.wholeSign) {
      return ((planetSignIndex - lagnaSignIndex + 12) % 12) + 1;
    }
    final offset = _norm360(planetLon - lagnaLon);
    return (offset ~/ 30.0) + 1;
  }

  static DivisionalChartData _buildDivisionalChart({
    required String code,
    required String title,
    required String subtitle,
    required int lagnaSignIndex,
    required double lagnaDegreeInSign,
    required List<KundaliPlanetPosition> planets,
    required bool isD9,
  }) {
    final lagnaMeta = RashiMetadata.all[lagnaSignIndex];
    final houses = List<KundaliHouseInfo>.generate(12, (idx) {
      final houseNum = idx + 1;
      final rashiIdx = (lagnaSignIndex + idx) % 12;
      final meta = RashiMetadata.all[rashiIdx];
      final inmates = planets.where((p) {
        return isD9 ? p.d9HouseNumber == houseNum : p.houseNumber == houseNum;
      }).toList();
      return KundaliHouseInfo(
        houseNumber: houseNum,
        rashiIndex: rashiIdx,
        rashiSanskrit: meta.sanskrit,
        rashiEnglish: meta.english,
        lordName: _rashiLords[rashiIdx],
        significance: _houseSignificances[idx],
        planets: inmates,
      );
    });

    return DivisionalChartData(
      chartCode: code,
      title: title,
      subtitle: subtitle,
      lagnaSignIndex: lagnaSignIndex,
      lagnaSanskrit: lagnaMeta.sanskrit,
      lagnaEnglish: lagnaMeta.english,
      lagnaDegreeInSign: lagnaDegreeInSign,
      houses: houses,
    );
  }

  static bool _isPlanetCombust({
    required VedicPlanet planet,
    required double planetSidereal,
    required double sunSidereal,
    required bool isRetrograde,
  }) {
    if (planet == VedicPlanet.sun ||
        planet == VedicPlanet.rahu ||
        planet == VedicPlanet.ketu) {
      return false;
    }
    final orb = _norm180(planetSidereal - sunSidereal).abs();
    switch (planet) {
      case VedicPlanet.moon:
        return orb <= 12.0;
      case VedicPlanet.mars:
        return orb <= 17.0;
      case VedicPlanet.mercury:
        return orb <= (isRetrograde ? 12.0 : 14.0);
      case VedicPlanet.jupiter:
        return orb <= 11.0;
      case VedicPlanet.venus:
        return orb <= (isRetrograde ? 8.0 : 10.0);
      case VedicPlanet.saturn:
        return orb <= 15.0;
      default:
        return false;
    }
  }

  static PlanetaryDignity _evaluateDignity(
    VedicPlanet planet,
    int signIdx,
    double deg,
  ) {
    if (planet == VedicPlanet.rahu || planet == VedicPlanet.ketu) {
      return PlanetaryDignity.node;
    }
    const exaltSign = {
      VedicPlanet.sun: 0,
      VedicPlanet.moon: 1,
      VedicPlanet.mars: 9,
      VedicPlanet.mercury: 5,
      VedicPlanet.jupiter: 3,
      VedicPlanet.venus: 11,
      VedicPlanet.saturn: 6,
    };
    final ex = exaltSign[planet]!;
    if (signIdx == ex) return PlanetaryDignity.exalted;
    if (signIdx == (ex + 6) % 12) return PlanetaryDignity.debilitated;

    // Moolatrikona ranges
    if (planet == VedicPlanet.sun && signIdx == 4 && deg <= 20.0) {
      return PlanetaryDignity.moolatrikona;
    }
    if (planet == VedicPlanet.moon && signIdx == 1 && deg >= 3.0) {
      return PlanetaryDignity.moolatrikona;
    }
    if (planet == VedicPlanet.mars && signIdx == 0 && deg <= 12.0) {
      return PlanetaryDignity.moolatrikona;
    }
    if (planet == VedicPlanet.mercury && signIdx == 5 && deg >= 15.0 && deg <= 20.0) {
      return PlanetaryDignity.moolatrikona;
    }
    if (planet == VedicPlanet.jupiter && signIdx == 8 && deg <= 10.0) {
      return PlanetaryDignity.moolatrikona;
    }
    if (planet == VedicPlanet.venus && signIdx == 6 && deg <= 15.0) {
      return PlanetaryDignity.moolatrikona;
    }
    if (planet == VedicPlanet.saturn && signIdx == 10 && deg <= 20.0) {
      return PlanetaryDignity.moolatrikona;
    }

    final signLord = _rashiLords[signIdx];
    if (signLord == planet.englishName) return PlanetaryDignity.ownSign;
    if ((_naturalFriends[planet] ?? const []).contains(signLord)) {
      return PlanetaryDignity.friend;
    }
    if ((_naturalEnemies[planet] ?? const []).contains(signLord)) {
      return PlanetaryDignity.enemy;
    }
    return PlanetaryDignity.neutral;
  }

  static String _karanaName(int halfTithiIndex) {
    if (halfTithiIndex == 0) return 'Kimstughna';
    if (halfTithiIndex == 57) return 'Shakuni';
    if (halfTithiIndex == 58) return 'Chatushpada';
    if (halfTithiIndex == 59) return 'Nagava';
    return _movableKaranas[(halfTithiIndex - 1) % 7];
  }

  static (double?, double?) _computeSunriseSunsetLocalMinutes({
    required DateTime localDate,
    required double latitudeDeg,
    required double longitudeDeg,
    required int utcOffsetMinutes,
  }) {
    final noonUtc = DateTime.utc(localDate.year, localDate.month, localDate.day, 12, 0);
    final jdNoon = julianDayFromUtc(noonUtc);
    final t = (jdNoon - 2451545.0) / 36525.0;
    final sunLon = _sunTropicalLonDeg(jdNoon) * _deg2rad;
    final eps = _trueObliquityDeg(jdNoon) * _deg2rad;
    final dec = math.asin(math.sin(eps) * math.sin(sunLon));

    // Equation of time (minutes)
    final y = math.pow(math.tan(eps / 2.0), 2).toDouble();
    final l0 = _norm360(280.46646 + 36000.76983 * t) * _deg2rad;
    final e = 0.016708634 - 0.000042037 * t;
    final m = _norm360(357.52911 + 35999.05029 * t) * _deg2rad;
    final eqTimeMin = 4.0 *
        _rad2deg *
        (y * math.sin(2.0 * l0) -
            2.0 * e * math.sin(m) +
            4.0 * e * y * math.sin(m) * math.cos(2.0 * l0) -
            0.5 * y * y * math.sin(4.0 * l0) -
            1.25 * e * e * math.sin(2.0 * m));

    final latRad = latitudeDeg * _deg2rad;
    final cosHa = (math.sin(-0.8333 * _deg2rad) - math.sin(latRad) * math.sin(dec)) /
        (math.cos(latRad) * math.cos(dec));
    if (cosHa < -1.0 || cosHa > 1.0) return (null, null);

    final haDeg = math.acos(cosHa) * _rad2deg;
    final solarNoonLocalMin = 720.0 - 4.0 * longitudeDeg - eqTimeMin + utcOffsetMinutes;
    final halfDayMin = haDeg * 4.0;
    return (solarNoonLocalMin - halfDayMin, solarNoonLocalMin + halfDayMin);
  }

  static String _formatMinutesAs12Hour(double totalMinutes) {
    final normMin = ((totalMinutes % 1440.0) + 1440.0) % 1440.0;
    final rounded = normMin.round() % 1440;
    final h24 = rounded ~/ 60;
    final m = rounded % 60;
    final suffix = h24 >= 12 ? 'PM' : 'AM';
    final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
    return '$h12:${m.toString().padLeft(2, '0')} $suffix';
  }

  static double _norm360(double deg) {
    final r = deg % 360.0;
    return r < 0 ? r + 360.0 : r;
  }

  static double _norm180(double deg) {
    var r = _norm360(deg);
    if (r >= 180.0) r -= 360.0;
    return r;
  }
}
