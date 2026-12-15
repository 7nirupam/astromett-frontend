class KootaScore {
  const KootaScore({
    required this.name,
    required this.obtained,
    required this.max,
    required this.meaning,
  });

  final String name;
  final double obtained;
  final double max;
  final String meaning;
}

class CompatibilityDimension {
  const CompatibilityDimension({
    required this.label,
    required this.percentage,
    required this.colorKey,
  });

  final String label;
  final int percentage;
  final String colorKey;
}

class CompatibilityReport {
  const CompatibilityReport({
    required this.targetUserId,
    required this.targetName,
    required this.overallScore,
    required this.gunaObtained,
    required this.gunaMax,
    required this.westernSummary,
    required this.manglikNote,
    required this.kootas,
    required this.strengths,
    required this.mindfulNotes,
  });

  final String targetUserId;
  final String targetName;
  final int overallScore;
  final double gunaObtained;
  final double gunaMax;
  final String westernSummary;
  final String manglikNote;
  final List<KootaScore> kootas;
  final List<String> strengths;
  final List<String> mindfulNotes;

  /// Derives the 4 editorial compatibility axes directly from the existing
  /// Ashtakoot [kootas] ratios so zero fake hardcoded scores are invented.
  List<CompatibilityDimension> get dimensions {
    if (kootas.isEmpty || overallScore <= 0) return const [];

    double ratioFor(List<String> names) {
      double sum = 0;
      double totalMax = 0;
      for (final k in kootas) {
        if (names.contains(k.name) && k.max > 0) {
          sum += k.obtained;
          totalMax += k.max;
        }
      }
      if (totalMax <= 0) return overallScore / 100.0;
      return (sum / totalMax).clamp(0.0, 1.0);
    }

    int pct(List<String> names) => (ratioFor(names) * 100).round().clamp(0, 100);

    return [
      CompatibilityDimension(
        label: 'Emotional',
        percentage: pct(const ['Bhakoot', 'Gana']),
        colorKey: 'romantic',
      ),
      CompatibilityDimension(
        label: 'Intellectual',
        percentage: pct(const ['Graha Maitri', 'Varna']),
        colorKey: 'secondary',
      ),
      CompatibilityDimension(
        label: 'Physical',
        percentage: pct(const ['Yoni', 'Vashya']),
        colorKey: 'primary',
      ),
      CompatibilityDimension(
        label: 'Spiritual',
        percentage: pct(const ['Nadi', 'Tara']),
        colorKey: 'secondary',
      ),
    ];
  }
}
