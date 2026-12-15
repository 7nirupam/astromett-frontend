class DailyHoroscope {
  const DailyHoroscope({
    required this.sign,
    required this.element,
    required this.loveInsight,
    required this.weeklyInsight,
    required this.monthlyInsight,
    required this.careerInsight,
    required this.mindfulTip,
    required this.luckyColor,
    required this.luckyNumber,
    this.luckyWindow,
    this.mood,
  });

  final String sign;
  final String element;
  final String loveInsight;
  final String weeklyInsight;
  final String monthlyInsight;
  final String careerInsight;
  final String mindfulTip;
  final String luckyColor;
  final int luckyNumber;
  final String? luckyWindow;
  final String? mood;
}

class PlanetaryPosition {
  const PlanetaryPosition({
    required this.planet,
    required this.sign,
    required this.degree,
    required this.house,
    required this.influence,
  });

  final String planet;
  final String sign;
  final String degree;
  final String house;
  final String influence;
}

class MoonPhaseInfo {
  const MoonPhaseInfo({
    required this.phaseName,
    required this.illuminationPercent,
    required this.tithi,
    required this.nakshatra,
    required this.guidance,
  });

  final String phaseName;
  final int illuminationPercent;
  final String tithi;
  final String nakshatra;
  final String guidance;
}

class CosmicEvent {
  const CosmicEvent({
    required this.title,
    required this.dateLabel,
    required this.category,
    required this.description,
  });

  final String title;
  final String dateLabel;
  final String category;
  final String description;
}
