class DiscoverFilter {
  const DiscoverFilter({
    this.searchQuery = '',
    this.minAge = 21,
    this.maxAge = 40,
    this.city = '',
    this.education = '',
    this.zodiacSign,
    this.marriageIntent,
    this.verifiedOnly = false,
    this.minCompatibility = 0,
  });

  final String searchQuery;
  final int minAge;
  final int maxAge;
  final String city;
  final String education;
  final String? zodiacSign;
  final String? marriageIntent;
  final bool verifiedOnly;
  final int minCompatibility;

  bool get hasActiveFilters =>
      minAge != 21 ||
      maxAge != 40 ||
      city.isNotEmpty ||
      education.isNotEmpty ||
      zodiacSign != null ||
      marriageIntent != null ||
      verifiedOnly ||
      minCompatibility > 0;

  DiscoverFilter copyWith({
    String? searchQuery,
    int? minAge,
    int? maxAge,
    String? city,
    String? education,
    String? zodiacSign,
    bool clearZodiac = false,
    String? marriageIntent,
    bool clearIntent = false,
    bool? verifiedOnly,
    int? minCompatibility,
  }) {
    return DiscoverFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      minAge: minAge ?? this.minAge,
      maxAge: maxAge ?? this.maxAge,
      city: city ?? this.city,
      education: education ?? this.education,
      zodiacSign: clearZodiac ? null : (zodiacSign ?? this.zodiacSign),
      marriageIntent: clearIntent
          ? null
          : (marriageIntent ?? this.marriageIntent),
      verifiedOnly: verifiedOnly ?? this.verifiedOnly,
      minCompatibility: minCompatibility ?? this.minCompatibility,
    );
  }
}
