import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../profile/widgets/rashi_metadata.dart';
import '../models/astrology_models.dart';
import '../providers/astrology_provider.dart';
import '../screens/astrology_subscreens.dart';

/// Daily/Weekly/Monthly Horoscope Overview Card matching
/// `astromett_horoscope_celestial_pass.html:145-171` while preserving
/// honest empty, loading, error, bookmark, and AI explain states.
class HoroscopeOverviewCard extends StatelessWidget {
  const HoroscopeOverviewCard({
    super.key,
    required this.tokens,
    required this.rashiSanskrit,
    required this.period,
    required this.onPeriodChanged,
    required this.astroState,
    required this.horoscope,
    required this.onToggleSave,
    required this.onRefresh,
  });

  final EditorialTokens tokens;
  final String rashiSanskrit;
  final HoroscopePeriod period;
  final ValueChanged<HoroscopePeriod> onPeriodChanged;
  final AstrologyState astroState;
  final DailyHoroscope? horoscope;
  final ValueChanged<String> onToggleSave;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final meta = RashiMetadata.findByAny(rashiSanskrit);
    final insightKey = horoscope != null
        ? '${period.name}_${horoscope!.sign}'
        : null;
    final isSaved =
        insightKey != null && astroState.savedInsightIds.contains(insightKey);
    final dateText = Formatters.shortDate(DateTime.now());

    return EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final p in HoroscopePeriod.values) ...[
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Material(
                        color: period == p ? t.primaryContainer : t.softSurface,
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: period == p ? t.primary : t.outlineVariant,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => onPeriodChanged(p),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            child: Text(
                              '${p.name[0].toUpperCase()}${p.name.substring(1)}',
                              style: t.labelMd(
                                period == p ? t.primary : t.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: t.softSurface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: t.outlineVariant),
                ),
                child: Text(
                  astroState.isPersonalized
                      ? 'Personal chart'
                      : 'Sign reading',
                  style: t.labelSm(t.onSurfaceVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today · $dateText',
                      style: t.labelMd(t.secondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${meta.sanskrit} Rashi Overview',
                      style: t.headlineMd(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: t.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.auto_awesome_outlined,
                  size: 22,
                  color: t.onSecondaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (astroState.isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: t.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('Syncing horoscope readings...', style: t.bodyMd()),
                ],
              ),
            )
          else if (astroState.errorMessage != null)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: t.errorContainer,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: t.error),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      astroState.errorMessage!,
                      style: t.bodySm(t.onErrorContainer),
                    ),
                  ),
                  TextButton(onPressed: onRefresh, child: const Text('Retry')),
                ],
              ),
            )
          else if (horoscope == null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: t.softSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: t.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No ${meta.sanskrit} ${period.name} horoscope yet.',
                    style: t.titleMd(),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Readings load automatically once connected to the live ephemeris and astrology service.',
                    style: t.bodySm(),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: onRefresh,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      foregroundColor: t.primary,
                      side: BorderSide(color: t.outlineVariant),
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Check sync'),
                  ),
                ],
              ),
            )
          else ...[
            Text(
              switch (period) {
                HoroscopePeriod.daily => horoscope!.loveInsight,
                HoroscopePeriod.weekly => horoscope!.weeklyInsight,
                HoroscopePeriod.monthly => horoscope!.monthlyInsight,
              },
              style: t.bodyMd(t.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            Divider(height: 1, thickness: 1, color: t.outlineVariant),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    tokens: t,
                    label: 'Mood',
                    value: horoscope!.mood ?? horoscope!.luckyColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MetricTile(
                    tokens: t,
                    label: 'Lucky Hours',
                    value:
                        horoscope!.luckyWindow ??
                        'No. ${horoscope!.luckyNumber}',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MetricTile(
                    tokens: t,
                    label: 'Element',
                    value: horoscope!.element,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text('Career & Purpose', style: t.titleMd()),
            const SizedBox(height: 4),
            Text(horoscope!.careerInsight, style: t.bodySm()),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (insightKey != null) ...[
                    OutlinedButton.icon(
                      onPressed: () => onToggleSave(insightKey),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        foregroundColor: t.primary,
                        backgroundColor:
                            isSaved ? t.primaryContainer : t.surface,
                        side: BorderSide(color: t.outlineVariant),
                        shape: const StadiumBorder(),
                      ),
                      icon: Icon(
                        isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 16,
                      ),
                      label: Text(isSaved ? 'Saved' : 'Save insight'),
                    ),
                    const SizedBox(width: 8),
                  ],
                  ElevatedButton(
                    onPressed: () {
                      final prompt =
                          'Explain the ${meta.sanskrit} (${meta.english}) ${period.name} horoscope overview in simple interpretive terms.';
                      context.go(
                        Uri(
                          path: RoutePaths.aiAssistant,
                          queryParameters: {'prompt': prompt},
                        ).toString(),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      backgroundColor: t.primary,
                      foregroundColor: t.onPrimary,
                      shape: const StadiumBorder(),
                    ),
                    child: const Text('Ask AI to explain'),
                  ),
                ],
              ),
              Text(
                'Guidance for reflection, not a guarantee',
                style: t.bodySm(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.tokens,
    required this.label,
    required this.value,
  });

  final EditorialTokens tokens;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.softSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tokens.bodySm(),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tokens.labelLg(tokens.primary, true),
          ),
        ],
      ),
    );
  }
}
