import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/responsive.dart';
import '../../../models/user_profile.dart';
import '../../../shared/widgets/editorial_header.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../authentication/providers/auth_provider.dart';
import '../../celestial_pass/widgets/celestial_pass_card.dart';
import '../../celestial_pass/widgets/celestial_pass_sheet.dart';
import '../../profile/widgets/rashi_metadata.dart';
import '../models/astrology_models.dart';
import '../providers/astrology_provider.dart';
import '../widgets/horoscope_overview_card.dart';
import '../widgets/planetary_transits_card.dart';
import '../widgets/rashi_switcher_bar.dart';
import '../widgets/vedic_kundali_summary_card.dart';
import 'astrology_subscreens.dart';

class AstrologyHubScreen extends ConsumerStatefulWidget {
  const AstrologyHubScreen({super.key});

  @override
  ConsumerState<AstrologyHubScreen> createState() => _AstrologyHubScreenState();
}

class _AstrologyHubScreenState extends ConsumerState<AstrologyHubScreen> {
  HoroscopePeriod _period = HoroscopePeriod.daily;
  String? _selectedRashi;

  String _resolveUserRashi(UserProfile? user) {
    final raw = user?.birthDetails.rashi?.trim() ?? '';
    if (raw.isNotEmpty) return RashiMetadata.sanskritFor(raw);
    return RashiMetadata.sanskritFor(user?.moonSign ?? user?.zodiacSign ?? 'Tula');
  }

  DailyHoroscope? _matchHoroscope(
    List<DailyHoroscope> list,
    String rashiSanskrit,
  ) {
    if (list.isEmpty) return null;
    final en = RashiMetadata.englishFor(rashiSanskrit).toLowerCase();
    final sk = rashiSanskrit.toLowerCase();
    for (final h in list) {
      final s = h.sign.trim().toLowerCase();
      if (s == sk || s == en) return h;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final user = ref.watch(authProvider).currentUser;
    final userRashi = _resolveUserRashi(user);
    final activeRashi = _selectedRashi ?? userRashi;
    final astro = ref.watch(astrologyProvider);
    final myHoroscope = _matchHoroscope(astro.horoscopes, activeRashi);
    final isMobile = Responsive.isMobile(context);
    final isDesktop = Responsive.isDesktop(context);

    final passChip = Material(
      color: t.primaryContainer,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showCelestialPassSheet(context),
        hoverColor: t.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.workspace_premium_outlined, size: 16, color: t.primary),
              const SizedBox(width: 4),
              Text('Pass', style: t.labelMd(t.primary)),
            ],
          ),
        ),
      ),
    );

    final moduleCards = [
      _AstroModuleTile(
        tokens: t,
        icon: Icons.auto_awesome_mosaic_outlined,
        title: 'Vedic Kundali & D9',
        subtitle: 'North Indian D1/D9, Dasha & Yogas',
        onTap: () => context.push(RoutePaths.kundali),
      ),
      _AstroModuleTile(
        tokens: t,
        icon: Icons.wb_sunny_outlined,
        title: 'Horoscopes',
        subtitle: 'Daily, Weekly & Monthly',
        onTap: () => context.push(RoutePaths.dailyHoroscope),
      ),
      _AstroModuleTile(
        tokens: t,
        icon: Icons.auto_awesome_outlined,
        title: 'Zodiac Information',
        subtitle: 'Elements and traits',
        onTap: () => context.push(RoutePaths.zodiacInfo),
      ),
      _AstroModuleTile(
        tokens: t,
        icon: Icons.calendar_month_outlined,
        title: 'Cosmic Calendar',
        subtitle: 'Transits & muhurats',
        onTap: () => context.push(RoutePaths.cosmicCalendar),
      ),
    ];

    final moonPhaseCard = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Moon phase', style: t.headlineSm()),
        const SizedBox(height: 10),
        EditorialSurfaceCard(
          tokens: t,
          radius: 24,
          padding: const EdgeInsets.all(16),
          child: astro.moonPhase == null
              ? Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: t.secondaryContainer,
                      child: Icon(
                        Icons.nights_stay_outlined,
                        color: t.onSecondaryContainer,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Lunar phase, tithi, and nakshatra guidance will appear here once synced.',
                        style: t.bodySm(),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: t.secondaryContainer,
                          child: Icon(
                            Icons.nights_stay_outlined,
                            color: t.onSecondaryContainer,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                astro.moonPhase!.phaseName,
                                style: t.titleMd(),
                              ),
                              Text(
                                '${astro.moonPhase!.illuminationPercent}% illuminated · ${astro.moonPhase!.tithi}',
                                style: t.bodySm(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(astro.moonPhase!.guidance, style: t.bodyMd()),
                  ],
                ),
        ),
      ],
    );

    final mainColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RashiSwitcherBar(
          tokens: t,
          userRashiSanskrit: userRashi,
          selectedRashiSanskrit: activeRashi,
          onSelect: (r) => setState(() => _selectedRashi = r),
        ),
        const SizedBox(height: 16),
        HoroscopeOverviewCard(
          tokens: t,
          rashiSanskrit: activeRashi,
          period: _period,
          onPeriodChanged: (p) => setState(() => _period = p),
          astroState: astro,
          horoscope: myHoroscope,
          onToggleSave: (id) =>
              ref.read(astrologyProvider.notifier).toggleSaveInsight(id),
          onRefresh: () => ref.read(astrologyProvider.notifier).refreshFeed(),
        ),
        const SizedBox(height: 20),
        VedicKundaliSummaryCard(tokens: t),
        const SizedBox(height: 20),
        PlanetaryTransitsCard(
          tokens: t,
          events: astro.events,
          positions: astro.planetaryPositions,
        ),
        const SizedBox(height: 20),
        moonPhaseCard,
      ],
    );

    final sideColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CelestialPassCard(tokens: t),
        const SizedBox(height: 16),
        Text('Explore Astrology', style: t.headlineSm()),
        const SizedBox(height: 10),
        for (var i = 0; i < moduleCards.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          moduleCards[i],
        ],
      ],
    );

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          if (isMobile)
            EditorialContextualHeader(
              tokens: t,
              backTooltip: 'Back to Home',
              onBack: () => context.go(RoutePaths.home),
              title: 'Cosmic Insights',
              trailing: passChip,
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 16 : 28,
                isMobile ? 18 : 24,
                isMobile ? 16 : 28,
                32,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isDesktop ? 1120 : 760,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!isMobile) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Cosmic Insights and Astrology',
                                    style: t.headlineLg(),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Horoscopes, planetary transits, moon phases, and zodiac profiles',
                                    style: t.bodyMd(),
                                  ),
                                ],
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => ref
                                  .read(astrologyProvider.notifier)
                                  .setAstrologyNotifications(
                                    !astro.astrologyNotificationsEnabled,
                                  ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: t.primary,
                                backgroundColor: t.surface,
                                side: BorderSide(color: t.outlineVariant),
                                shape: const StadiumBorder(),
                              ),
                              icon: Icon(
                                astro.astrologyNotificationsEnabled
                                    ? Icons.notifications_active_outlined
                                    : Icons.notifications_off_outlined,
                                size: 16,
                              ),
                              label: Text(
                                astro.astrologyNotificationsEnabled
                                    ? 'Alerts On'
                                    : 'Alerts Off',
                              ),
                            ),
                            const SizedBox(width: 8),
                            passChip,
                          ],
                        ),
                        const SizedBox(height: 22),
                      ],
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 7, child: mainColumn),
                            const SizedBox(width: 24),
                            Expanded(flex: 5, child: sideColumn),
                          ],
                        )
                      else ...[
                        mainColumn,
                        const SizedBox(height: 20),
                        sideColumn,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AstroModuleTile extends StatelessWidget {
  const _AstroModuleTile({
    required this.tokens,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final EditorialTokens tokens;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EditorialSurfaceCard(
      tokens: tokens,
      radius: 20,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: tokens.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: tokens.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: tokens.titleMd()),
                Text(subtitle, style: tokens.bodySm()),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: tokens.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
