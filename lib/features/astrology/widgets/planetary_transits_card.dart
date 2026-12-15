import 'package:flutter/material.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../models/astrology_models.dart';

/// Planetary transits card matching `astromett_horoscope_celestial_pass.html`
/// without hardcoded sample transit entries when the live ephemeris list is empty.
class PlanetaryTransitsCard extends StatelessWidget {
  const PlanetaryTransitsCard({
    super.key,
    required this.tokens,
    required this.events,
    required this.positions,
  });

  final EditorialTokens tokens;
  final List<CosmicEvent> events;
  final List<PlanetaryPosition> positions;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final hasAny = events.isNotEmpty || positions.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Planetary transits', style: t.headlineSm()),
        const SizedBox(height: 10),
        EditorialSurfaceCard(
          tokens: t,
          radius: 24,
          padding: const EdgeInsets.all(16),
          child: !hasAny
              ? Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: t.softSurface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.public_outlined,
                        size: 20,
                        color: t.secondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Planetary transits and ephemeris alignments will appear here once synced.',
                          style: t.bodySm(),
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < events.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 24,
                          thickness: 1,
                          color: t.outlineVariant,
                        ),
                      _TransitRow(
                        tokens: t,
                        icon: i.isEven
                            ? Icons.favorite_outline_rounded
                            : Icons.schedule_rounded,
                        iconBg: i.isEven
                            ? t.romanticContainer
                            : t.secondaryContainer,
                        iconColor: i.isEven
                            ? t.onRomanticContainer
                            : t.onSecondaryContainer,
                        title: events[i].title,
                        subtitle: events[i].description,
                      ),
                    ],
                    if (events.isNotEmpty && positions.isNotEmpty)
                      Divider(
                        height: 24,
                        thickness: 1,
                        color: t.outlineVariant,
                      ),
                    for (var i = 0; i < positions.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 20,
                          thickness: 1,
                          color: t.outlineVariant,
                        ),
                      _TransitRow(
                        tokens: t,
                        icon: Icons.brightness_4_outlined,
                        iconBg: t.primaryContainer,
                        iconColor: t.onPrimaryContainer,
                        title:
                            '${positions[i].planet} in ${positions[i].sign} (${positions[i].degree})',
                        subtitle:
                            '${positions[i].house} · ${positions[i].influence}',
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _TransitRow extends StatelessWidget {
  const _TransitRow({
    required this.tokens,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final EditorialTokens tokens;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: tokens.titleMd()),
              const SizedBox(height: 2),
              Text(subtitle, style: tokens.bodySm()),
            ],
          ),
        ),
      ],
    );
  }
}
