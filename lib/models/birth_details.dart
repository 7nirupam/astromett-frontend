enum BirthTimeAccuracy {
  exact('Exact (hospital record)'),
  approximate('Approximate (within 15 mins)'),
  unknown('Unknown');

  const BirthTimeAccuracy(this.label);

  final String label;
}

/// Birth chart metadata required for Vedic Kundali & Western astrology calculations.
class BirthDetails {
  const BirthDetails({
    required this.dateOfBirth,
    required this.timeOfBirth,
    required this.placeOfBirth,
    this.timeAccuracy = BirthTimeAccuracy.exact,
    this.latitude,
    this.longitude,
    this.timezone,
    this.nakshatra,
    this.rashi,
    this.ascendant,
    this.manglikStatus = 'Unverified',
    this.isChartVerified = false,
  });

  final DateTime dateOfBirth;
  final String timeOfBirth;
  final String placeOfBirth;
  final BirthTimeAccuracy timeAccuracy;
  final double? latitude;
  final double? longitude;
  final String? timezone;
  final String? nakshatra;
  final String? rashi;
  final String? ascendant;
  final String manglikStatus;
  final bool isChartVerified;

  bool get hasUnknownBirthTime =>
      timeAccuracy == BirthTimeAccuracy.unknown ||
      timeOfBirth.trim().isEmpty ||
      timeOfBirth.trim().toLowerCase() == 'unknown';

  bool get hasGeoCoordinates => latitude != null && longitude != null;

  BirthDetails copyWith({
    DateTime? dateOfBirth,
    String? timeOfBirth,
    String? placeOfBirth,
    BirthTimeAccuracy? timeAccuracy,
    double? latitude,
    double? longitude,
    String? timezone,
    bool clearCoordinates = false,
    String? nakshatra,
    String? rashi,
    String? ascendant,
    bool clearDerived = false,
    String? manglikStatus,
    bool? isChartVerified,
  }) {
    return BirthDetails(
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      timeOfBirth: timeOfBirth ?? this.timeOfBirth,
      placeOfBirth: placeOfBirth ?? this.placeOfBirth,
      timeAccuracy: timeAccuracy ?? this.timeAccuracy,
      latitude: clearCoordinates ? null : (latitude ?? this.latitude),
      longitude: clearCoordinates ? null : (longitude ?? this.longitude),
      timezone: clearCoordinates ? null : (timezone ?? this.timezone),
      nakshatra: nakshatra ?? this.nakshatra,
      rashi: rashi ?? this.rashi,
      ascendant: clearDerived ? null : (ascendant ?? this.ascendant),
      manglikStatus:
          manglikStatus ??
          (clearDerived ? 'Unverified' : this.manglikStatus),
      isChartVerified: clearDerived
          ? false
          : (isChartVerified ?? this.isChartVerified),
    );
  }
}
