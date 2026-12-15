import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../../models/birth_details.dart';
import '../../../shared/widgets/editorial_header.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../authentication/providers/auth_provider.dart';
import '../engine/birthplace_resolver.dart';
import '../models/kundali_models.dart';
import '../providers/kundali_provider.dart';
import '../widgets/birthplace_picker_field.dart';
import '../widgets/north_indian_kundali_chart.dart';

/// Complete Vedic Kundali (Janma Patrika) & Chart-Based Horoscope screen.
class KundaliScreen extends ConsumerStatefulWidget {
  final int initialTabIndex;

  const KundaliScreen({super.key, this.initialTabIndex = 0});

  @override
  ConsumerState<KundaliScreen> createState() => _KundaliScreenState();
}

class _KundaliScreenState extends ConsumerState<KundaliScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _showD9Chart = false;
  int _selectedHouse = 1;
  String _selectedHoroscopePeriod = 'daily';
  bool _showTodayPanchang = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 5,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 4),
    );
    Future.microtask(
      () => ref.read(kundaliProvider.notifier).loadSavedSettings(),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final auth = ref.watch(authProvider);
    final kState = ref.watch(kundaliProvider);
    final chart = kState.chart;
    final horoscope = kState.horoscope;
    final isMobile = Responsive.isMobile(context);

    return Scaffold(
      backgroundColor: t.background,
      body: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            titleWidget: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Vedic Kundali & Horoscope',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.headlineSm(),
                ),
                Text(
                  chart != null
                      ? '${chart.ownerName} • ${chart.resolvedPlaceLabel ?? chart.birthDetails.placeOfBirth}'
                      : 'Authentic Jyotish Birth Chart & Panchang',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodySm(t.onSurfaceVariant),
                ),
              ],
            ),
            onBack: () => context.canPop()
                ? context.pop()
                : context.go(RoutePaths.astrology),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Edit Birth Details',
                  icon: const Icon(Icons.edit_calendar_outlined, size: 20),
                  color: t.primary,
                  onPressed: () => _openEditBirthSheet(context, kState.chart),
                ),
                IconButton(
                  tooltip: 'Kundali Settings',
                  icon: const Icon(Icons.tune_rounded, size: 20),
                  color: t.onSurface,
                  onPressed: () => _openSettingsSheet(context, kState.settings),
                ),
              ],
            ),
          ),
          if (chart != null) ...[
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: t.surface,
                border: Border(bottom: BorderSide(color: t.outlineVariant)),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: isMobile,
                    tabAlignment: isMobile ? TabAlignment.start : TabAlignment.fill,
                    labelColor: t.primary,
                    unselectedLabelColor: t.onSurfaceVariant,
                    indicatorColor: t.primary,
                    labelStyle: t.labelMd(t.primary),
                    tabs: const [
                      Tab(text: 'My Kundali'),
                      Tab(text: 'Planetary Positions'),
                      Tab(text: 'Dasha & Predictions'),
                      Tab(text: 'Horoscope'),
                      Tab(text: 'Daily Panchang'),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildMyKundaliTab(context, t, chart),
                  _buildPlanetaryPositionsTab(context, t, chart),
                  _buildDashaTab(context, t, chart),
                  _buildHoroscopeTab(context, t, chart, horoscope),
                  _buildPanchangTab(context, t, chart, horoscope),
                ],
              ),
            ),
          ] else
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: EditorialSurfaceCard(
                    tokens: t,
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome_outlined, size: 36, color: t.primary),
                        const SizedBox(height: 12),
                        Text(
                          auth.currentUser == null
                              ? 'Sign in to view your Vedic Kundali'
                              : 'Add your birth details to generate your Kundali',
                          style: t.headlineMd(),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Your planetary chart, Vimshottari Dasha, and Panchang are computed locally from your verified birth date, time, and birthplace.',
                          style: t.bodyMd(),
                          textAlign: TextAlign.center,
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

  Widget _buildScrollWrap(BuildContext context, List<Widget> children) {
    final pad = Responsive.isMobile(context) ? 16.0 : 24.0;
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: pad, vertical: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }

  // ==================== TAB 1: MY KUNDALI ====================

  Widget _buildMyKundaliTab(
    BuildContext context,
    EditorialTokens t,
    KundaliChartData chart,
  ) {
    final isWide = !Responsive.isMobile(context);
    final activeDivChart = (_showD9Chart && chart.settings.showD9Navamsa)
        ? chart.d9Chart
        : chart.d1Chart;

    return _buildScrollWrap(context, [
      _buildProvenanceStrip(t, chart),
      if (chart.limitations.isNotEmpty) ...[
        const SizedBox(height: 14),
        _buildValidationBanner(context, t, chart),
      ],
      const SizedBox(height: 16),
      if (activeDivChart != null) ...[
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: _buildChartCard(t, chart, activeDivChart),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 5,
                child: _buildChartSidebarInspector(t, chart, activeDivChart),
              ),
            ],
          )
        else ...[
          _buildChartCard(t, chart, activeDivChart),
          const SizedBox(height: 16),
          _buildChartSidebarInspector(t, chart, activeDivChart),
        ],
      ] else
        _buildIncompleteChartSummaryCard(context, t, chart),
      const SizedBox(height: 20),
      _buildYogasSection(t, chart),
    ]);
  }

  Widget _buildProvenanceStrip(EditorialTokens t, KundaliChartData chart) {
    final bd = chart.birthDetails;
    final offsetLabel = chart.utcOffsetMinutes != null
        ? 'UTC${chart.utcOffsetMinutes! >= 0 ? '+' : '-'}${(chart.utcOffsetMinutes!.abs() ~/ 60).toString().padLeft(2, '0')}:${(chart.utcOffsetMinutes!.abs() % 60).toString().padLeft(2, '0')}'
        : 'Timezone unresolved';

    return EditorialSurfaceCard(
      tokens: t,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Wrap(
        spacing: 16,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _provenanceChip(
            t,
            Icons.cake_outlined,
            'DOB',
            Formatters.shortDate(bd.dateOfBirth),
          ),
          _provenanceChip(
            t,
            Icons.schedule_outlined,
            'Local Time',
            bd.hasUnknownBirthTime ? 'Unknown' : bd.timeOfBirth,
          ),
          _provenanceChip(
            t,
            Icons.location_on_outlined,
            'Birthplace',
            chart.resolvedPlaceLabel ?? bd.placeOfBirth,
          ),
          _provenanceChip(
            t,
            Icons.public_rounded,
            'Historical TZ',
            chart.resolvedTimezone != null
                ? '${chart.resolvedTimezone} ($offsetLabel${chart.isDstActive ? ' • DST' : ''})'
                : 'Needs confirmation',
          ),
          _provenanceChip(
            t,
            Icons.explore_outlined,
            'Ayanamsa',
            '${chart.settings.ayanamsa.label.split(' ').first} ${chart.ayanamsaValueDeg.toStringAsFixed(2)}°',
          ),
          if (chart.birthMomentUtc != null)
            _provenanceChip(
              t,
              Icons.sync_alt_rounded,
              'UTC Moment',
              '${chart.birthMomentUtc!.year}-${chart.birthMomentUtc!.month.toString().padLeft(2, '0')}-${chart.birthMomentUtc!.day.toString().padLeft(2, '0')} ${chart.birthMomentUtc!.hour.toString().padLeft(2, '0')}:${chart.birthMomentUtc!.minute.toString().padLeft(2, '0')}Z',
            ),
        ],
      ),
    );
  }

  Widget _provenanceChip(
    EditorialTokens t,
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: t.primary),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: t.labelSm(t.onSurfaceVariant)),
            Text(value, style: t.bodySm(t.onSurface).copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }

  Widget _buildValidationBanner(
    BuildContext context,
    EditorialTokens t,
    KundaliChartData chart,
  ) {
    final isAmbiguous =
        chart.validationStatus == BirthDataValidationStatus.ambiguousBirthplace;
    final placeRes = BirthplaceResolver.resolve(chart.birthDetails);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.rewardTokenContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: t.onRewardTokenContainer.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: t.onRewardTokenContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  chart.limitations.first,
                  style: t.bodySm(t.onSurface).copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              TextButton(
                onPressed: () => _openEditBirthSheet(context, chart),
                child: const Text('Update Birth Data'),
              ),
            ],
          ),
          if (isAmbiguous && placeRes.candidates.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Confirm your birthplace to unlock exact Lagna & houses:',
              style: t.labelSm(t.onSurfaceVariant),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: placeRes.candidates.map((c) {
                return ActionChip(
                  avatar: Icon(Icons.check_circle_outline, size: 15, color: t.primary),
                  label: Text('${c.displayLabel} (${c.ianaTimezone})'),
                  onPressed: () {
                    ref.read(kundaliProvider.notifier).saveVerifiedBirthDetails(
                          dateOfBirth: chart.birthDetails.dateOfBirth,
                          timeOfBirth: chart.birthDetails.timeOfBirth,
                          placeOfBirth: c.displayLabel,
                          timeAccuracy: chart.birthDetails.timeAccuracy,
                          confirmedPlace: c,
                        );
                  },
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChartCard(
    EditorialTokens t,
    KundaliChartData chart,
    DivisionalChartData divChart,
  ) {
    return EditorialSurfaceCard(
      tokens: t,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(divChart.title, style: t.headlineMd()),
                  const SizedBox(height: 2),
                  Text(divChart.subtitle, style: t.bodySm(t.onSurfaceVariant)),
                ],
              ),
              if (chart.settings.showD9Navamsa && chart.d9Chart != null)
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('D1 Rashi')),
                    ButtonSegment(value: true, label: Text('D9 Navamsa')),
                  ],
                  selected: {_showD9Chart},
                  onSelectionChanged: (s) {
                    setState(() {
                      _showD9Chart = s.first;
                      _selectedHouse = 1;
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          NorthIndianKundaliChart(
            chart: divChart,
            showDegrees: chart.settings.showDegrees,
            showRetrogradeAndCombust: chart.settings.showRetrogradeAndCombust,
            selectedHouseNumber: _selectedHouse,
            onHouseTap: (h) => setState(() => _selectedHouse = h),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              Text(
                'Tap any house to inspect planets & lordship',
                style: t.bodySm(t.onSurfaceVariant),
              ),
              Text(
                '•  ® Retrograde  •  * Combust',
                style: t.monoMd(t.primary).copyWith(fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartSidebarInspector(
    EditorialTokens t,
    KundaliChartData chart,
    DivisionalChartData divChart,
  ) {
    final house = divChart.houses[(_selectedHouse - 1).clamp(0, 11)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EditorialSurfaceCard(
          tokens: t,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Core Birth Identifiers', style: t.headlineMd()),
              const SizedBox(height: 12),
              _kvRow(
                t,
                'Lagna (Ascendant)',
                chart.hasAccurateLagnaAndHouses
                    ? '${chart.lagnaSanskrit} (${chart.lagnaEnglish}) • ${chart.lagnaNakshatra} P${chart.lagnaPada}'
                    : 'Requires exact birth time & place',
              ),
              const SizedBox(height: 8),
              _kvRow(
                t,
                'Janma Rashi (Moon)',
                '${chart.moonSignSanskrit} (${chart.moonSignEnglish})',
              ),
              const SizedBox(height: 8),
              _kvRow(
                t,
                'Janma Nakshatra',
                '${chart.moonNakshatra} (Pada ${chart.moonPada})',
              ),
              const SizedBox(height: 8),
              _kvRow(
                t,
                'Sidereal Sun Sign',
                '${chart.sunSignSanskrit} (${chart.sunSignEnglish})',
              ),
              const SizedBox(height: 8),
              _kvRow(
                t,
                'Active Dasha',
                _currentDashaHeadline(chart),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        EditorialSurfaceCard(
          tokens: t,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: t.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'House ${house.houseNumber} • Rashi ${house.rashiNumber}',
                      style: t.labelSm(t.primary),
                    ),
                  ),
                  Text(
                    'Lord: ${house.lordName}',
                    style: t.bodySm(t.onSurfaceVariant).copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${house.rashiSanskrit} (${house.rashiEnglish})',
                style: t.headlineSm(),
              ),
              const SizedBox(height: 4),
              Text(house.significance, style: t.bodySm(t.onSurfaceVariant)),
              const SizedBox(height: 12),
              if (house.planets.isEmpty)
                Text(
                  'No planets currently posited in House ${house.houseNumber}. Influenced by sign lord ${house.lordName}.',
                  style: t.bodySm(t.onSurfaceVariant),
                )
              else
                ...house.planets.map((p) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: t.softSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Text(
                          '${p.planet.symbol} ${p.planet.englishName}',
                          style: t.bodyMd(t.onSurface).copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${p.shortDegreeLabel} • ${p.nakshatraName} P${p.pada}',
                            style: t.monoMd(t.onSurfaceVariant).copyWith(fontSize: 11.5),
                          ),
                        ),
                        _dignityPill(t, p),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIncompleteChartSummaryCard(
    BuildContext context,
    EditorialTokens t,
    KundaliChartData chart,
  ) {
    return EditorialSurfaceCard(
      tokens: t,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lock_clock_outlined, color: t.primary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Lagna & House Diagram Paused — Partial Ephemeris Available',
                  style: t.headlineMd(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Astromett will never invent an Ascendant or house cusp from a guessed birth time or unresolved city. Below are the accurate sidereal planetary signs computed for your birth date (${chart.moonSignSanskrit} Moon reference).',
            style: t.bodyMd(),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _openEditBirthSheet(context, chart),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Complete Birth Time & Location'),
          ),
        ],
      ),
    );
  }

  Widget _buildYogasSection(EditorialTokens t, KundaliChartData chart) {
    return EditorialSurfaceCard(
      tokens: t,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Yogas & Dosha Evaluation', style: t.headlineMd()),
          const SizedBox(height: 4),
          Text(
            'Rule-based classical Vedic checks derived from your computed planetary positions (interpretive guidance).',
            style: t.bodySm(t.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth > 720 ? 2 : 1;
              final itemWidth = (constraints.maxWidth - (cols - 1) * 12) / cols;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: chart.yogasAndDoshas.map((y) {
                  final badgeColor = y.category == 'Dosha'
                      ? (y.isPresent
                            ? t.onRewardTokenContainer
                            : const Color(0xFF1E7A4C))
                      : (y.isPresent ? t.primary : t.onSurfaceVariant);
                  return SizedBox(
                    width: itemWidth,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: t.softSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: t.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  y.name,
                                  style: t.bodyMd(t.onSurface).copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: badgeColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  y.strengthOrSeverity,
                                  style: t.labelSm(badgeColor),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(y.ruleSummary, style: t.bodySm(t.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  // ==================== TAB 2: PLANETARY POSITIONS ====================

  Widget _buildPlanetaryPositionsTab(
    BuildContext context,
    EditorialTokens t,
    KundaliChartData chart,
  ) {
    final isWide = !Responsive.isMobile(context);

    return _buildScrollWrap(context, [
      EditorialSurfaceCard(
        tokens: t,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sidereal Planetary Ephemeris', style: t.headlineMd()),
                      const SizedBox(height: 2),
                      Text(
                        '${chart.settings.ayanamsa.label} • Ayanamsa ${chart.ayanamsaValueDeg.toStringAsFixed(4)}°',
                        style: t.bodySm(t.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (chart.hasAccurateLagnaAndHouses && chart.lagnaSanskrit != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: t.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Ascendant: ${chart.lagnaSanskrit} ${(chart.lagnaLongitudeDeg! % 30.0).toStringAsFixed(2)}°',
                      style: t.labelMd(t.primary),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (isWide)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStatePropertyAll(t.softSurface),
                  columns: const [
                    DataColumn(label: Text('Graha')),
                    DataColumn(label: Text('Rashi')),
                    DataColumn(label: Text('Degree')),
                    DataColumn(label: Text('Nakshatra')),
                    DataColumn(label: Text('Pada')),
                    DataColumn(label: Text('House')),
                    DataColumn(label: Text('Motion')),
                    DataColumn(label: Text('Combust')),
                    DataColumn(label: Text('Dignity')),
                    DataColumn(label: Text('D9 Sign')),
                  ],
                  rows: chart.planets.map((p) {
                    return DataRow(
                      cells: [
                        DataCell(
                          Text(
                            '${p.planet.symbol} ${p.planet.englishName}',
                            style: t.bodySm(t.onSurface).copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        DataCell(Text('${p.rashiSanskrit} (${p.rashiEnglish})')),
                        DataCell(
                          Text(
                            p.fullDmsLabel,
                            style: t.monoMd(t.onSurface).copyWith(fontSize: 12),
                          ),
                        ),
                        DataCell(Text(p.nakshatraName)),
                        DataCell(Text('P${p.pada}')),
                        DataCell(
                          Text(
                            p.houseNumber > 0 ? 'House ${p.houseNumber}' : 'Needs time',
                          ),
                        ),
                        DataCell(
                          Text(
                            p.isRetrograde ? 'Retrograde ®' : 'Direct',
                            style: t.bodySm(
                              p.isRetrograde
                                  ? t.onRewardTokenContainer
                                  : t.onSurfaceVariant,
                            ),
                          ),
                        ),
                        DataCell(Text(p.isCombust ? 'Combust *' : 'No')),
                        DataCell(_dignityPill(t, p)),
                        DataCell(Text(p.d9SignSanskrit)),
                      ],
                    );
                  }).toList(),
                ),
              )
            else
              Column(
                children: chart.planets.map((p) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: t.softSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: t.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '${p.planet.symbol} ${p.planet.englishName} (${p.planet.sanskritName})',
                              style: t.bodyMd(t.onSurface).copyWith(fontWeight: FontWeight.w600),
                            ),
                            const Spacer(),
                            _dignityPill(t, p),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${p.rashiSanskrit} ${p.fullDmsLabel} • D9: ${p.d9SignSanskrit}',
                          style: t.monoMd(t.onSurface).copyWith(fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${p.nakshatraName} (Pada ${p.pada}) • ${p.houseNumber > 0 ? 'House ${p.houseNumber}' : 'House unresolved'}${p.isRetrograde ? ' • Retrograde ®' : ''}${p.isCombust ? ' • Combust *' : ''}',
                          style: t.bodySm(t.onSurfaceVariant),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    ]);
  }

  // ==================== TAB 3: VIMSHOTTARI DASHA ====================

  Widget _buildDashaTab(
    BuildContext context,
    EditorialTokens t,
    KundaliChartData chart,
  ) {
    final nowUtc = DateTime.now().toUtc();
    final timeline = chart.dashaTimeline;
    final currentMaha = timeline.mahadashaAt(nowUtc);
    final currentAntar = timeline.antardashaAt(nowUtc);
    final remaining = timeline.remainingDurationLabel(nowUtc);

    return _buildScrollWrap(context, [
      EditorialSurfaceCard(
        tokens: t,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Active Vimshottari Dasha Period', style: t.headlineMd()),
            const SizedBox(height: 6),
            Text(timeline.birthBalanceDescription, style: t.bodySm(t.onSurfaceVariant)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _metricBox(
                  t,
                  'Current Mahadasha',
                  currentMaha?.lord ?? '—',
                  currentMaha != null
                      ? '${Formatters.shortDate(currentMaha.startDate)} → ${Formatters.shortDate(currentMaha.endDate)}'
                      : '',
                ),
                _metricBox(
                  t,
                  'Current Antardasha',
                  currentAntar != null
                      ? '${currentAntar.mahadashaLord} / ${currentAntar.antardashaLord}'
                      : '—',
                  currentAntar != null
                      ? '${Formatters.shortDate(currentAntar.startDate)} → ${Formatters.shortDate(currentAntar.endDate)}'
                      : '',
                ),
                _metricBox(
                  t,
                  'Remaining in Antardasha',
                  remaining,
                  '120-year Parashari Vimshottari cycle',
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      EditorialSurfaceCard(
        tokens: t,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Complete 120-Year Mahadasha & Antardasha Timeline', style: t.headlineMd()),
            const SizedBox(height: 12),
            ...timeline.mahadashas.map((m) {
              final isCurrent = currentMaha == m;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: isCurrent ? t.primaryContainer : t.softSurface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: isCurrent ? t.primary : t.outlineVariant,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent,
                    ),
                    child: ExpansionTile(
                      initiallyExpanded: isCurrent,
                      title: Row(
                        children: [
                          Text(
                            '${m.lord} Mahadasha',
                            style: t.bodyMd(t.onSurface).copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (isCurrent)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: t.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text('Active', style: t.labelSm(t.onPrimary)),
                            ),
                        ],
                      ),
                      subtitle: Text(
                        '${Formatters.shortDate(m.startDate)} – ${Formatters.shortDate(m.endDate)} (${m.totalYears.toStringAsFixed(0)} yrs)',
                        style: t.monoMd(t.onSurfaceVariant).copyWith(fontSize: 12),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: m.antardashas.map((a) {
                              final activeAntar = currentAntar == a;
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: activeAntar ? t.primary : t.surface,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: activeAntar ? t.primary : t.outlineVariant,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${a.mahadashaLord}–${a.antardashaLord}',
                                      style: t.labelMd(
                                        activeAntar ? t.onPrimary : t.onSurface,
                                      ),
                                    ),
                                    Text(
                                      '${Formatters.shortDate(a.startDate)} → ${Formatters.shortDate(a.endDate)}',
                                      style: t
                                          .monoMd(
                                            activeAntar
                                                ? t.onPrimary
                                                : t.onSurfaceVariant,
                                          )
                                          .copyWith(fontSize: 11),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    ]);
  }

  // ==================== TAB 4: CHART-BASED HOROSCOPE ====================

  Widget _buildHoroscopeTab(
    BuildContext context,
    EditorialTokens t,
    KundaliChartData chart,
    PersonalizedHoroscopeBundle? bundle,
  ) {
    if (bundle == null) return const SizedBox.shrink();
    final activePeriod =
        bundle.periods[_selectedHoroscopePeriod] ?? bundle.periods.values.first;

    return _buildScrollWrap(context, [
      EditorialSurfaceCard(
        tokens: t,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text('Daily'),
                  selected: _selectedHoroscopePeriod == 'daily',
                  onSelected: (_) => setState(() => _selectedHoroscopePeriod = 'daily'),
                ),
                ChoiceChip(
                  label: const Text('Weekly'),
                  selected: _selectedHoroscopePeriod == 'weekly',
                  onSelected: (_) => setState(() => _selectedHoroscopePeriod = 'weekly'),
                ),
                ChoiceChip(
                  label: const Text('Monthly'),
                  selected: _selectedHoroscopePeriod == 'monthly',
                  onSelected: (_) => setState(() => _selectedHoroscopePeriod = 'monthly'),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: t.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Calculated from ${bundle.moonRashiLabel}${bundle.lagnaLabel != null ? ' • ${bundle.lagnaLabel} Lagna' : ''}',
                    style: t.labelSm(t.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(activePeriod.headline, style: t.headlineMd()),
            const SizedBox(height: 8),
            Text(activePeriod.summary, style: t.bodyLg()),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _metricBox(t, 'Focus Domain', activePeriod.focusArea, activePeriod.dashaContext),
                _metricBox(t, 'Transit Basis', activePeriod.transitBasis, 'Live Sidereal Gochara'),
                _metricBox(t, 'Auspicious Tone', activePeriod.luckyColor, activePeriod.favorableTimeWindow),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Text('Personalized Life Areas', style: t.headlineMd()),
      const SizedBox(height: 10),
      LayoutBuilder(
        builder: (context, constraints) {
          final cols = constraints.maxWidth > 760 ? 2 : 1;
          final w = (constraints.maxWidth - (cols - 1) * 14) / cols;
          return Wrap(
            spacing: 14,
            runSpacing: 14,
            children: bundle.lifeAreas.map((area) {
              return SizedBox(
                width: w,
                child: EditorialSurfaceCard(
                  tokens: t,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              area.title,
                              style: t.bodyMd(t.onSurface).copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: t.primaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(area.alignmentLabel, style: t.labelSm(t.primary)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(area.guidance, style: t.bodyMd()),
                      const SizedBox(height: 8),
                      Text(
                        area.natalBasis,
                        style: t.monoMd(t.onSurfaceVariant).copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    ]);
  }

  // ==================== TAB 5: PANCHANG ====================

  Widget _buildPanchangTab(
    BuildContext context,
    EditorialTokens t,
    KundaliChartData chart,
    PersonalizedHoroscopeBundle? bundle,
  ) {
    final panchang = (_showTodayPanchang && bundle != null)
        ? bundle.todayPanchang
        : chart.birthPanchang;

    return _buildScrollWrap(context, [
      EditorialSurfaceCard(
        tokens: t,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _showTodayPanchang ? 'Daily Panchang (Today)' : 'Janma Panchang (Birth Moment)',
                        style: t.headlineMd(),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        chart.resolvedPlaceLabel ?? chart.birthDetails.placeOfBirth,
                        style: t.bodySm(t.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('Today')),
                    ButtonSegment(value: false, label: Text('At Birth')),
                  ],
                  selected: {_showTodayPanchang},
                  onSelectionChanged: (s) => setState(() => _showTodayPanchang = s.first),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _metricBox(t, 'Vara (Weekday)', panchang.varaName, 'Ruler: ${panchang.varaLord}'),
                _metricBox(
                  t,
                  'Tithi',
                  '${panchang.tithiName} (#${panchang.tithiNumber})',
                  '${panchang.paksha} • ${panchang.tithiProgressPct.toStringAsFixed(0)}% elapsed',
                ),
                _metricBox(
                  t,
                  'Nakshatra',
                  '${panchang.nakshatraName} (Pada ${panchang.nakshatraPada})',
                  'Lunar Mansion',
                ),
                _metricBox(t, 'Nitya Yoga', panchang.yogaName, 'Solar–Lunar combined arc'),
                _metricBox(t, 'Karana', panchang.karanaName, 'Half-Tithi phase'),
                _metricBox(t, 'Sunrise / Sunset', '${panchang.sunriseLocal} / ${panchang.sunsetLocal}', 'Local solar horizon'),
                _metricBox(t, 'Rahukaal Window', panchang.rahukaalWindow, 'Daily inauspicious octant'),
                if (!_showTodayPanchang && panchang.isDayBirth != null)
                  _metricBox(
                    t,
                    'Diurnal Phase',
                    panchang.isDayBirth! ? 'Daytime Birth' : 'Nighttime Birth',
                    'Compared with birth-date sunrise & sunset',
                  ),
              ],
            ),
          ],
        ),
      ),
    ]);
  }

  // ==================== SHARED UI HELPERS & SHEETS ====================

  String _currentDashaHeadline(KundaliChartData chart) {
    final now = DateTime.now().toUtc();
    final maha = chart.dashaTimeline.mahadashaAt(now);
    final antar = chart.dashaTimeline.antardashaAt(now);
    if (maha == null || antar == null) return chart.dashaTimeline.startingLord;
    return '${maha.lord} / ${antar.antardashaLord} (${chart.dashaTimeline.remainingDurationLabel(now)} left)';
  }

  Widget _kvRow(EditorialTokens t, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 140,
          child: Text(label, style: t.bodySm(t.onSurfaceVariant)),
        ),
        Expanded(
          child: Text(
            value,
            style: t.bodySm(t.onSurface).copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _metricBox(
    EditorialTokens t,
    String title,
    String mainValue,
    String subtitle,
  ) {
    return Container(
      constraints: const BoxConstraints(minWidth: 210, maxWidth: 340),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.softSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: t.labelSm(t.onSurfaceVariant)),
          const SizedBox(height: 4),
          Text(mainValue, style: t.bodyMd(t.onSurface).copyWith(fontWeight: FontWeight.w700)),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(subtitle, style: t.bodySm(t.onSurfaceVariant)),
          ],
        ],
      ),
    );
  }

  Widget _dignityPill(EditorialTokens t, KundaliPlanetPosition p) {
    final color = switch (p.dignity) {
      PlanetaryDignity.exalted ||
      PlanetaryDignity.moolatrikona ||
      PlanetaryDignity.ownSign =>
        const Color(0xFF1E7A4C),
      PlanetaryDignity.debilitated || PlanetaryDignity.enemy =>
        t.onRewardTokenContainer,
      _ => t.onSurfaceVariant,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(p.dignity.label, style: t.labelSm(color)),
    );
  }

  void _openSettingsSheet(BuildContext context, KundaliSettings current) {
    final t = EditorialTokens.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: t.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        var draft = current;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Kundali Calculation Settings', style: t.headlineMd()),
                  const SizedBox(height: 14),
                  Text('Ayanamsa System', style: t.labelMd()),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<AyanamsaSystem>(
                    initialValue: draft.ayanamsa,
                    items: AyanamsaSystem.values
                        .map((a) => DropdownMenuItem(value: a, child: Text(a.label)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => draft = draft.copyWith(ayanamsa: v));
                    },
                  ),
                  const SizedBox(height: 12),
                  Text('House System', style: t.labelMd()),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<HouseSystem>(
                    initialValue: draft.houseSystem,
                    items: HouseSystem.values
                        .map((h) => DropdownMenuItem(value: h, child: Text(h.label)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => draft = draft.copyWith(houseSystem: v));
                    },
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Show planet degrees inside chart'),
                    value: draft.showDegrees,
                    onChanged: (v) => setModalState(() => draft = draft.copyWith(showDegrees: v)),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Show Retrograde (®) & Combust (*) indicators'),
                    value: draft.showRetrogradeAndCombust,
                    onChanged: (v) => setModalState(
                      () => draft = draft.copyWith(showRetrogradeAndCombust: v),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Enable D9 Navamsa divisional toggle'),
                    value: draft.showD9Navamsa,
                    onChanged: (v) => setModalState(() => draft = draft.copyWith(showD9Navamsa: v)),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () {
                      ref.read(kundaliProvider.notifier).updateSettings(draft);
                      Navigator.of(ctx).pop();
                    },
                    child: const Text('Apply Settings'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openEditBirthSheet(BuildContext context, KundaliChartData? existing) {
    final t = EditorialTokens.of(context);
    final bd = existing?.birthDetails ??
        BirthDetails(
          dateOfBirth: DateTime(1998, 10, 14),
          timeOfBirth: '06:45 AM',
          placeOfBirth: 'Pune, Maharashtra, India',
        );
    var date = bd.dateOfBirth;
    var accuracy = bd.timeAccuracy;
    final timeCtrl = TextEditingController(
      text: bd.hasUnknownBirthTime ? '' : bd.timeOfBirth,
    );
    final placeCtrl = TextEditingController(text: bd.placeOfBirth);
    BirthplaceCandidate? pickedPlace;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: t.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                20,
                24,
                24 + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Edit Birth Details for Kundali', style: t.headlineMd()),
                    const SizedBox(height: 14),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: date,
                          firstDate: DateTime(1930),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) setModalState(() => date = picked);
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date of birth',
                          prefixIcon: Icon(Icons.cake_outlined, size: 18),
                        ),
                        child: Text(Formatters.shortDate(date), style: t.monoMd()),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<BirthTimeAccuracy>(
                      initialValue: accuracy,
                      decoration: const InputDecoration(labelText: 'Birth time accuracy'),
                      items: BirthTimeAccuracy.values
                          .map((a) => DropdownMenuItem(value: a, child: Text(a.label)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => accuracy = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    if (accuracy != BirthTimeAccuracy.unknown)
                      TextFormField(
                        controller: timeCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Local Birth Time (e.g. 06:45 AM or 14:30)',
                          prefixIcon: Icon(Icons.schedule_outlined, size: 18),
                        ),
                      ),
                    const SizedBox(height: 12),
                    BirthplacePickerField(
                      controller: placeCtrl,
                      selectedCandidate: pickedPlace,
                      onCandidateSelected: (c) => setModalState(() => pickedPlace = c),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        ref.read(kundaliProvider.notifier).saveVerifiedBirthDetails(
                              dateOfBirth: date,
                              timeOfBirth: timeCtrl.text.trim(),
                              placeOfBirth: placeCtrl.text.trim(),
                              timeAccuracy: accuracy,
                              confirmedPlace: pickedPlace,
                            );
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Save & Recalculate Kundali'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
