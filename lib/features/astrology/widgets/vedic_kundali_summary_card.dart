import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../providers/kundali_provider.dart';
import 'north_indian_kundali_chart.dart';

/// Shared summary card embedded in Astrology Hub & Daily Horoscope that links
/// directly to the full interactive North Indian Kundali screen and displays
/// genuinely computed Lagna/Moon/Dasha/Panchang highlights.
class VedicKundaliSummaryCard extends ConsumerWidget {
  final EditorialTokens tokens;
  final bool showHoroscopeExcerpt;

  const VedicKundaliSummaryCard({
    super.key,
    required this.tokens,
    this.showHoroscopeExcerpt = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kState = ref.watch(kundaliProvider);
    final chart = kState.chart;
    final horoscope = kState.horoscope;
    if (chart == null) return const SizedBox.shrink();

    final now = DateTime.now().toUtc();
    final maha = chart.dashaTimeline.mahadashaAt(now);
    final antar = chart.dashaTimeline.antardashaAt(now);
    final daily = horoscope?.periods['daily'];

    return EditorialSurfaceCard(
      tokens: tokens,
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 420;
          final detailsColumn = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                chart.hasAccurateLagnaAndHouses
                    ? '${chart.lagnaSanskrit} Lagna • ${chart.moonSignSanskrit} Moon'
                    : '${chart.moonSignSanskrit} Rashi (Moon)',
                style: tokens.headlineSm(),
              ),
              const SizedBox(height: 4),
              Text(
                '${chart.moonNakshatra} Nakshatra (Pada ${chart.moonPada}) • ${chart.birthPanchang.paksha} ${chart.birthPanchang.tithiName}',
                style: tokens.bodySm(tokens.onSurfaceVariant),
              ),
              const SizedBox(height: 6),
              if (maha != null && antar != null)
                Text(
                  'Active Dasha: ${maha.lord} / ${antar.antardashaLord} (${chart.dashaTimeline.remainingDurationLabel(now)} left)',
                  style: tokens.monoMd(tokens.primary).copyWith(fontSize: 11.5),
                ),
              if (showHoroscopeExcerpt && daily != null) ...[
                const SizedBox(height: 8),
                Text(
                  daily.summary,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.bodySm(tokens.onSurface),
                ),
              ],
              if (chart.limitations.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  chart.limitations.first,
                  style: tokens.bodySm(tokens.onRewardTokenContainer),
                ),
              ],
            ],
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      chart.hasAccurateLagnaAndHouses
                          ? 'Vedic Ephemeris Active'
                          : 'Partial Birth Profile',
                      style: tokens.labelSm(tokens.primary),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => context.push(RoutePaths.kundali),
                    icon: const Icon(Icons.open_in_new_rounded, size: 16),
                    label: const Text('Open Full Kundali'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (chart.d1Chart != null && isCompact) ...[
                Center(
                  child: InkWell(
                    onTap: () => context.push(RoutePaths.kundali),
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      width: 148,
                      height: 148,
                      child: NorthIndianKundaliChart(
                        chart: chart.d1Chart!,
                        showDegrees: false,
                        showRetrogradeAndCombust: true,
                        maxSize: 148,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                detailsColumn,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (chart.d1Chart != null) ...[
                      InkWell(
                        onTap: () => context.push(RoutePaths.kundali),
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          width: 148,
                          height: 148,
                          child: NorthIndianKundaliChart(
                            chart: chart.d1Chart!,
                            showDegrees: false,
                            showRetrogradeAndCombust: true,
                            maxSize: 148,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                    Expanded(child: detailsColumn),
                  ],
                ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => context.push(RoutePaths.kundali),
                    icon: const Icon(Icons.auto_awesome_mosaic_outlined, size: 17),
                    label: const Text('View D1 & D9 Charts'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => context.push('${RoutePaths.kundali}?tab=3'),
                    icon: const Icon(Icons.sunny_snowing, size: 17),
                    label: const Text('Personal Horoscope & Life Areas'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => context.push('${RoutePaths.kundali}?tab=4'),
                    icon: const Icon(Icons.calendar_today_outlined, size: 16),
                    label: const Text('Today\'s Panchang'),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
