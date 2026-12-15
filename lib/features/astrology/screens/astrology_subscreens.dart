import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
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

enum HoroscopePeriod { daily, weekly, monthly }

class DailyHoroscopeScreen extends ConsumerStatefulWidget {
  const DailyHoroscopeScreen({super.key});

  @override
  ConsumerState<DailyHoroscopeScreen> createState() =>
      _DailyHoroscopeScreenState();
}

class _DailyHoroscopeScreenState extends ConsumerState<DailyHoroscopeScreen> {
  String? _selectedRashi;
  HoroscopePeriod _period = HoroscopePeriod.daily;

  String _resolveUserRashi(UserProfile? user) {
    final raw = user?.birthDetails.rashi?.trim() ?? '';
    if (raw.isNotEmpty) return RashiMetadata.sanskritFor(raw);
    return RashiMetadata.sanskritFor(
      user?.moonSign ?? user?.zodiacSign ?? 'Tula',
    );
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
    final activeHoroscope = _matchHoroscope(astro.horoscopes, activeRashi);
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
              Icon(
                Icons.workspace_premium_outlined,
                size: 16,
                color: t.primary,
              ),
              const SizedBox(width: 4),
              Text('Pass', style: t.labelMd(t.primary)),
            ],
          ),
        ),
      ),
    );

    final mainFeed = Column(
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
          horoscope: activeHoroscope,
          onToggleSave: (id) =>
              ref.read(astrologyProvider.notifier).toggleSaveInsight(id),
          onRefresh: () => ref.read(astrologyProvider.notifier).refreshFeed(),
        ),
        const SizedBox(height: 20),
        VedicKundaliSummaryCard(tokens: t, showHoroscopeExcerpt: true),
        const SizedBox(height: 20),
        PlanetaryTransitsCard(
          tokens: t,
          events: astro.events,
          positions: astro.planetaryPositions,
        ),
      ],
    );

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: 'Back to Home',
            onBack: () => context.canPop()
                ? context.pop()
                : context.go(RoutePaths.home),
            title: 'Daily Horoscope',
            horizontalPadding: isMobile ? 16 : 24,
            trailing: passChip,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 16 : 24,
                20,
                isMobile ? 16 : 24,
                32,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isDesktop ? 1080 : 680,
                  ),
                  child: isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 7, child: mainFeed),
                            const SizedBox(width: 24),
                            Expanded(
                              flex: 5,
                              child: CelestialPassCard(tokens: t),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            mainFeed,
                            const SizedBox(height: 20),
                            CelestialPassCard(tokens: t),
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

class _ZodiacMeta {
  const _ZodiacMeta({
    required this.sanskrit,
    required this.modality,
    required this.ruler,
    required this.harmony,
    required this.description,
  });

  final String sanskrit;
  final String modality;
  final String ruler;
  final String harmony;
  final String description;
}

const Map<String, _ZodiacMeta> _zodiacEncyclopedia = {
  'Aries': _ZodiacMeta(
    sanskrit: 'Mesha',
    modality: 'Cardinal',
    ruler: 'Mars (Mangala)',
    harmony: 'Leo, Sagittarius, Aquarius',
    description:
        'Direct, courageous, and initiative-led. Values clarity, loyalty, and decisive partnership.',
  ),
  'Taurus': _ZodiacMeta(
    sanskrit: 'Vrishabha',
    modality: 'Fixed',
    ruler: 'Venus (Shukra)',
    harmony: 'Virgo, Capricorn, Cancer',
    description:
        'Grounded, patient, and devoted. Seeks long-term emotional security and calm consistency.',
  ),
  'Gemini': _ZodiacMeta(
    sanskrit: 'Mithuna',
    modality: 'Mutable',
    ruler: 'Mercury (Budha)',
    harmony: 'Libra, Aquarius, Aries',
    description:
        'Curious, communicative, and adaptable. Connects deeply through dialogue and shared learning.',
  ),
  'Cancer': _ZodiacMeta(
    sanskrit: 'Karka',
    modality: 'Cardinal',
    ruler: 'Moon (Chandra)',
    harmony: 'Scorpio, Pisces, Taurus',
    description:
        'Nurturing, intuitive, and family-centered. Prioritizes trust, warmth, and shared roots.',
  ),
  'Leo': _ZodiacMeta(
    sanskrit: 'Simha',
    modality: 'Fixed',
    ruler: 'Sun (Surya)',
    harmony: 'Aries, Sagittarius, Libra',
    description:
        'Warm-hearted, expressive, and dignified. Thrives in mutual respect and generous commitment.',
  ),
  'Virgo': _ZodiacMeta(
    sanskrit: 'Kanya',
    modality: 'Mutable',
    ruler: 'Mercury (Budha)',
    harmony: 'Taurus, Capricorn, Cancer',
    description:
        'Thoughtful, attentive, and practical. Expresses care through steady service and discernment.',
  ),
  'Libra': _ZodiacMeta(
    sanskrit: 'Tula',
    modality: 'Cardinal',
    ruler: 'Venus (Shukra)',
    harmony: 'Gemini, Aquarius, Leo',
    description:
        'Ruled by Venus, Libra seeks harmony, partnership, and calm emotional balance. In marriage, Librans value mutual respect and thoughtful communication.',
  ),
  'Scorpio': _ZodiacMeta(
    sanskrit: 'Vrishchika',
    modality: 'Fixed',
    ruler: 'Mars (Mangala)',
    harmony: 'Cancer, Pisces, Virgo',
    description:
        'Depth-oriented, loyal, and perceptive. Builds enduring bonds founded on honesty and trust.',
  ),
  'Sagittarius': _ZodiacMeta(
    sanskrit: 'Dhanu',
    modality: 'Mutable',
    ruler: 'Jupiter (Guru)',
    harmony: 'Aries, Leo, Aquarius',
    description:
        'Philosophical, open-minded, and principled. Values shared vision, growth, and candor.',
  ),
  'Capricorn': _ZodiacMeta(
    sanskrit: 'Makara',
    modality: 'Cardinal',
    ruler: 'Saturn (Shani)',
    harmony: 'Taurus, Virgo, Pisces',
    description:
        'Dependable, disciplined, and purposeful. Approaches marriage with patience and integrity.',
  ),
  'Aquarius': _ZodiacMeta(
    sanskrit: 'Kumbha',
    modality: 'Fixed',
    ruler: 'Saturn (Shani)',
    harmony: 'Gemini, Libra, Sagittarius',
    description:
        'Independent, principled, and empathetic. Seeks authentic friendship at the core of love.',
  ),
  'Pisces': _ZodiacMeta(
    sanskrit: 'Meena',
    modality: 'Mutable',
    ruler: 'Jupiter (Guru)',
    harmony: 'Cancer, Scorpio, Capricorn',
    description:
        'Compassionate, gentle, and intuitive. Deeply attuned to emotional harmony and empathy.',
  ),
};

class ZodiacInfoScreen extends ConsumerStatefulWidget {
  const ZodiacInfoScreen({super.key});

  @override
  ConsumerState<ZodiacInfoScreen> createState() => _ZodiacInfoScreenState();
}

class _ZodiacInfoScreenState extends ConsumerState<ZodiacInfoScreen> {
  String? _selectedSign;

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final userSign = ref.watch(authProvider).currentUser?.zodiacSign ?? 'Libra';
    final activeSign = _selectedSign ??
        (AppConstants.zodiacSigns.contains(userSign) ? userSign : 'Libra');
    final meta = _zodiacEncyclopedia[activeSign]!;
    final element = AppConstants.zodiacElements[activeSign] ?? '';
    final symbol = AppConstants.zodiacSymbols[activeSign] ?? '✦';
    final isMobile = Responsive.isMobile(context);

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: 'Back to Cosmic Insights',
            onBack: () => context.canPop()
                ? context.pop()
                : context.go(RoutePaths.astrology),
            title: 'Zodiac Information',
            horizontalPadding: isMobile ? 16 : 24,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 16 : 24,
                20,
                isMobile ? 16 : 24,
                32,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Twelve signs, elements, modalities, and relationship traits (reference encyclopedia)',
                        style: t.bodyMd(),
                      ),
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth >= 780;
                          final cols = constraints.maxWidth >= 560 ? 3 : 2;

                          final grid = GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: cols,
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 10,
                                  childAspectRatio: 2.35,
                                ),
                            itemCount: AppConstants.zodiacSigns.length,
                            itemBuilder: (context, index) {
                              final sign = AppConstants.zodiacSigns[index];
                              final el =
                                  AppConstants.zodiacElements[sign] ?? '';
                              final mod =
                                  _zodiacEncyclopedia[sign]?.modality ?? '';
                              final sym = AppConstants.zodiacSymbols[sign] ?? '';
                              final selected = sign == activeSign;

                              return EditorialSurfaceCard(
                                tokens: t,
                                radius: 18,
                                hasShadow: false,
                                backgroundColor: selected
                                    ? t.primaryContainer
                                    : t.surface,
                                borderColor: selected
                                    ? t.primary
                                    : t.outlineVariant,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                onTap: () =>
                                    setState(() => _selectedSign = sign),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 30,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? t.surface
                                            : t.softSurface,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        sym,
                                        style: TextStyle(
                                          color: t.primary,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            sign,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: t.labelLg(
                                              selected
                                                  ? t.primary
                                                  : t.onSurface,
                                            ),
                                          ),
                                          Text(
                                            '$el · $mod',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: t.bodySm(),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );

                          final detailCard = EditorialSurfaceCard(
                            tokens: t,
                            radius: 24,
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: t.primaryContainer,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        symbol,
                                        style: TextStyle(
                                          color: t.primary,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        '$activeSign (${meta.sanskrit})',
                                        style: t.headlineMd(),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: t.secondaryContainer,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        '$element element',
                                        style: t.labelSm(
                                          t.onSecondaryContainer,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Text(meta.description, style: t.bodyMd()),
                                const SizedBox(height: 14),
                                Divider(color: t.outlineVariant),
                                const SizedBox(height: 10),
                                _DetailRow(
                                  tokens: t,
                                  label: 'Ruling planet',
                                  value: meta.ruler,
                                ),
                                const SizedBox(height: 6),
                                _DetailRow(
                                  tokens: t,
                                  label: 'Modality',
                                  value: meta.modality,
                                ),
                                const SizedBox(height: 6),
                                _DetailRow(
                                  tokens: t,
                                  label: 'Harmony signs',
                                  value: meta.harmony,
                                ),
                              ],
                            ),
                          );

                          if (isWide) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 3, child: grid),
                                const SizedBox(width: 16),
                                Expanded(flex: 2, child: detailCard),
                              ],
                            );
                          }

                          return Column(
                            children: [
                              grid,
                              const SizedBox(height: 16),
                              detailCard,
                            ],
                          );
                        },
                      ),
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.tokens,
    required this.label,
    required this.value,
  });

  final EditorialTokens tokens;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: tokens.bodySm())),
        Text(value, style: tokens.labelLg(tokens.onSurface)),
      ],
    );
  }
}

class CosmicCalendarScreen extends ConsumerStatefulWidget {
  const CosmicCalendarScreen({super.key});

  @override
  ConsumerState<CosmicCalendarScreen> createState() =>
      _CosmicCalendarScreenState();
}

class _CosmicCalendarScreenState extends ConsumerState<CosmicCalendarScreen> {
  late int _selectedDay = DateTime.now().day;

  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final events = ref.watch(cosmicCalendarProvider);
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final monthTitle = '${_months[now.month - 1]} ${now.year}';
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final isMobile = Responsive.isMobile(context);

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: 'Back to Cosmic Insights',
            onBack: () => context.canPop()
                ? context.pop()
                : context.go(RoutePaths.astrology),
            title: 'Cosmic Calendar',
            horizontalPadding: isMobile ? 16 : 24,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 16 : 24,
                20,
                isMobile ? 16 : 24,
                32,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '$monthTitle · Planetary transits and auspicious muhurats',
                        style: t.bodyMd(),
                      ),
                      const SizedBox(height: 14),
                      EditorialSurfaceCard(
                        tokens: t,
                        radius: 24,
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(monthTitle, style: t.headlineMd()),
                                ),
                                Row(
                                  children: [
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: t.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text('Transit', style: t.bodySm()),
                                    const SizedBox(width: 12),
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: t.onRewardTokenContainer,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text('Muhurat', style: t.bodySm()),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: weekdays
                                  .map(
                                    (d) => Expanded(
                                      child: Center(
                                        child: Text(d, style: t.bodySm()),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 8),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 7,
                                    crossAxisSpacing: 6,
                                    mainAxisSpacing: 6,
                                    childAspectRatio: 1.5,
                                  ),
                              itemCount: daysInMonth,
                              itemBuilder: (context, index) {
                                final day = index + 1;
                                final selected = day == _selectedDay;
                                return EditorialSurfaceCard(
                                  tokens: t,
                                  hasShadow: false,
                                  backgroundColor: selected
                                      ? t.primaryContainer
                                      : t.softSurface,
                                  borderColor: selected
                                      ? t.primary
                                      : t.outlineVariant,
                                  padding: EdgeInsets.zero,
                                  radius: 10,
                                  onTap: () =>
                                      setState(() => _selectedDay = day),
                                  child: Center(
                                    child: Text(
                                      '$day',
                                      style: t.labelMd(
                                        selected ? t.primary : t.onSurface,
                                        true,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      EditorialSurfaceCard(
                        tokens: t,
                        radius: 24,
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Upcoming Transits & Muhurats',
                              style: t.titleMd(),
                            ),
                            const SizedBox(height: 10),
                            if (events.isEmpty)
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: t.softSurface,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  'Cosmic calendar events for day $_selectedDay will appear here once synced with the astrology backend.',
                                  style: t.bodyMd(),
                                ),
                              )
                            else
                              for (var i = 0; i < events.length; i++) ...[
                                if (i > 0) Divider(color: t.outlineVariant),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              events[i].title,
                                              style: t.titleMd(),
                                            ),
                                            Text(
                                              events[i].description,
                                              style: t.bodySm(),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: t.primaryContainer,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          events[i].category,
                                          style: t.labelSm(t.primary),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                          ],
                        ),
                      ),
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
