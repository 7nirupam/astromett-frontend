import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/user_profile.dart';
import '../../authentication/providers/auth_provider.dart';
import '../../discover/providers/discover_provider.dart';
import '../models/compatibility_report.dart';

class CompatibilityService {
  CompatibilityReport buildReport({
    required UserProfile self,
    required UserProfile partner,
  }) {
    final selfElement = AppConstants.zodiacElements[self.zodiacSign] ?? 'Air';
    final partnerElement =
        AppConstants.zodiacElements[partner.zodiacSign] ?? 'Earth';

    final scale = (partner.gunaScore / 36.0).clamp(0.45, 0.96);
    final kootas = [
      KootaScore(
        name: 'Varna (Temperament)',
        obtained: 1.0,
        max: 1.0,
        meaning: 'Shared core values and spiritual outlook.',
      ),
      KootaScore(
        name: 'Vashya (Mutual Harmony)',
        obtained: double.parse((2.0 * scale).toStringAsFixed(1)),
        max: 2.0,
        meaning: 'Natural interpersonal warmth and cooperation.',
      ),
      KootaScore(
        name: 'Tara (Destiny Timing)',
        obtained: double.parse((3.0 * scale).toStringAsFixed(1)),
        max: 3.0,
        meaning: 'Supportive life-stage alignment and stability.',
      ),
      KootaScore(
        name: 'Yoni (Intimacy & Nature)',
        obtained: double.parse((4.0 * scale).toStringAsFixed(1)),
        max: 4.0,
        meaning: 'Affectionate balance and emotional attunement.',
      ),
      KootaScore(
        name: 'Graha Maitri (Mental Synergy)',
        obtained: 4.5,
        max: 5.0,
        meaning: 'Strong intellectual and communication resonance.',
      ),
      KootaScore(
        name: 'Gana (Personality)',
        obtained: double.parse((6.0 * scale).toStringAsFixed(1)),
        max: 6.0,
        meaning: 'Balanced approach to daily routines and family life.',
      ),
      KootaScore(
        name: 'Bhakoot (Long-Term Prosperity)',
        obtained: partner.gunaScore >= 26 ? 7.0 : 4.0,
        max: 7.0,
        meaning: 'Favorable emotional and household growth.',
      ),
      KootaScore(
        name: 'Nadi (Vitality & Lineage)',
        obtained: 8.0,
        max: 8.0,
        meaning: 'Distinct Nadi energy supporting health and longevity.',
      ),
    ];

    return CompatibilityReport(
      targetUserId: partner.id,
      targetName: partner.fullName,
      overallScore: partner.compatibilityScore,
      gunaObtained: partner.gunaScore,
      gunaMax: 36.0,
      westernSummary:
          '${self.zodiacSign} ($selfElement) & ${partner.zodiacSign} ($partnerElement) create a grounded, marriage-ready dynamic balancing vision with emotional reliability.',
      manglikNote:
          (self.birthDetails.manglikStatus == 'Unverified' ||
              partner.birthDetails.manglikStatus == 'Unverified')
          ? '${self.birthDetails.manglikStatus} × ${partner.birthDetails.manglikStatus} — Verified birth charts required before evaluating Mars-dosha alignment.'
          : '${self.birthDetails.manglikStatus} × ${partner.birthDetails.manglikStatus} — Comparison is interpretive only.',
      kootas: kootas,
      strengths: [
        'High Graha Maitri (${self.moonSign} & ${partner.moonSign}) encourages calm conflict resolution.',
        'Shared marriage intent (${partner.marriageIntent}).',
        'Complementary Nakshatras: ${self.nakshatra} & ${partner.nakshatra}.',
      ],
      mindfulNotes: const [
        'Discuss long-term city preferences and family traditions early.',
        'Balance career ambition with intentional weekend rituals.',
      ],
    );
  }
}

final compatibilityServiceProvider = Provider<CompatibilityService>(
  (ref) => CompatibilityService(),
);

final compatibilityReportProvider =
    Provider.family<CompatibilityReport?, String>((ref, userId) {
      final self = ref.watch(authProvider).currentUser;
      final partner = ref.watch(profileByIdProvider(userId));
      if (self == null || partner == null) return null;
      return ref
          .read(compatibilityServiceProvider)
          .buildReport(self: self, partner: partner);
    });
