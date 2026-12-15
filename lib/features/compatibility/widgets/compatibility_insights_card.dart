import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../models/compatibility_report.dart';

/// 4-axis Compatibility Insights card matching
/// `astromett_profile_compatibility.html`, paired with an optional expandable
/// 8-Koota Ashtakoot & Mindful Notes drawer driven strictly by [report].
class CompatibilityInsightsCard extends StatefulWidget {
  const CompatibilityInsightsCard({
    super.key,
    required this.tokens,
    required this.report,
    this.initiallyExpandedDetails = false,
    this.onFullReportTap,
  });

  final EditorialTokens tokens;
  final CompatibilityReport? report;
  final bool initiallyExpandedDetails;
  final VoidCallback? onFullReportTap;

  @override
  State<CompatibilityInsightsCard> createState() =>
      _CompatibilityInsightsCardState();
}

class _CompatibilityInsightsCardState extends State<CompatibilityInsightsCard> {
  late bool _expanded = widget.initiallyExpandedDetails;

  Color _barColor(EditorialTokens t, String key) {
    return switch (key) {
      'romantic' => t.romanticAccent,
      'secondary' => t.secondary,
      _ => t.primary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final report = widget.report;
    final hasInsight =
        report != null && report.overallScore > 0 && report.gunaObtained > 0;
    final dimensions = hasInsight ? report.dimensions : const <CompatibilityDimension>[];

    return EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Compatibility insights', style: t.headlineMd()),
                    const SizedBox(height: 2),
                    Text(
                      'Reflective astrological alignment, not a guarantee.',
                      style: t.bodySm(),
                    ),
                  ],
                ),
              ),
              if (hasInsight) ...[
                const SizedBox(width: 12),
                Text(
                  '${report.overallScore}%',
                  style: t.headlineMd(t.primary),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          if (!hasInsight || dimensions.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: t.softSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: t.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome_outlined, size: 20, color: t.secondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Detailed compatibility breakdown will appear once birth & chart metrics are synced.',
                      style: t.bodySm(),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            for (var i = 0; i < dimensions.length; i++) ...[
              if (i > 0) const SizedBox(height: 14),
              _DimensionProgressBar(
                tokens: t,
                label: dimensions[i].label,
                percentage: dimensions[i].percentage,
                fillColor: _barColor(t, dimensions[i].colorKey),
              ),
            ],
            const SizedBox(height: 14),
            Divider(height: 1, thickness: 1, color: t.outlineVariant),
            const SizedBox(height: 10),
            InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Ashtakoot Guna · ${report.gunaObtained.toStringAsFixed(1)} / ${report.gunaMax.toStringAsFixed(0)}',
                        style: t.labelMd(t.primary, true),
                      ),
                    ),
                    Icon(
                      _expanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      size: 20,
                      color: t.secondary,
                    ),
                  ],
                ),
              ),
            ),
            if (_expanded) ...[
              const SizedBox(height: 10),
              Text(report.westernSummary, style: t.bodySm()),
              const SizedBox(height: 12),
              for (final k in report.kootas) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(k.name, style: t.labelMd())),
                          Text(
                            '${k.obtained.toStringAsFixed(1)} / ${k.max.toStringAsFixed(1)}',
                            style: t.monoMd(t.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: k.max <= 0 ? 0 : (k.obtained / k.max).clamp(0, 1),
                          minHeight: 6,
                          backgroundColor: t.softSurface,
                          valueColor: AlwaysStoppedAnimation<Color>(t.secondary),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(k.meaning, style: t.bodySm()),
                    ],
                  ),
                ),
              ],
              if (widget.onFullReportTap != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: widget.onFullReportTap,
                    icon: const Icon(Icons.open_in_new_rounded, size: 15),
                    label: Text(
                      'Open dedicated compatibility view',
                      style: t.labelMd(t.primary),
                    ),
                  ),
                ),
            ],
          ],
        ],
      ),
    );
  }
}

class _DimensionProgressBar extends StatelessWidget {
  const _DimensionProgressBar({
    required this.tokens,
    required this.label,
    required this.percentage,
    required this.fillColor,
  });

  final EditorialTokens tokens;
  final String label;
  final int percentage;
  final Color fillColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: tokens.labelMd(tokens.onSurface)),
            Text(
              '$percentage%',
              style: tokens.labelMd(tokens.primary, true),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: tokens.softSurface,
            borderRadius: BorderRadius.circular(999),
          ),
          clipBehavior: Clip.antiAlias,
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: (percentage / 100.0).clamp(0.0, 1.0),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Astrologer consult prompt card from `astromett_profile_compatibility.html`
/// without hardcoded pricing claims.
class KundaliConsultPromptCard extends StatelessWidget {
  const KundaliConsultPromptCard({
    super.key,
    required this.tokens,
  });

  final EditorialTokens tokens;

  @override
  Widget build(BuildContext context) {
    return EditorialSurfaceCard(
      tokens: tokens,
      radius: 24,
      hasShadow: false,
      backgroundColor: tokens.softSurface,
      padding: const EdgeInsets.all(18),
      onTap: () => context.go(RoutePaths.astrologers),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Want a deeper Kundali Milan?',
                  style: tokens.titleMd(),
                ),
                const SizedBox(height: 2),
                Text(
                  'Consult a verified Vedic astrologer privately.',
                  style: tokens.bodySm(),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(Icons.arrow_forward_rounded, size: 20, color: tokens.primary),
        ],
      ),
    );
  }
}
