import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/theme/astromett_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/widgets/editorial_header.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../celestial_pass/providers/celestial_pass_provider.dart';
import '../../wallet/providers/wallet_provider.dart';
import '../models/astrologer_models.dart';
import '../providers/astrologer_provider.dart';

/// Astrologers Directory & Session History aligned with `astromett_astrologers.html`
/// while preserving responsive Desktop/Tablet/Mobile grids and honest empty states.
class AstrologerListScreen extends ConsumerStatefulWidget {
  const AstrologerListScreen({super.key});

  @override
  ConsumerState<AstrologerListScreen> createState() =>
      _AstrologerListScreenState();
}

class _AstrologerListScreenState extends ConsumerState<AstrologerListScreen> {
  static const _specialties = [
    'All',
    'Kundali Milan',
    'Vedic',
    'Tarot',
  ];

  int _tabIndex = 0; // 0 = Directory, 1 = My Sessions
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesSpecialty(AstrologerProfile a, String selected) {
    if (selected == 'All') return true;
    final spec = a.specialty.toLowerCase();
    if (selected == 'Kundali Milan') {
      return spec.contains('kundali');
    }
    if (selected == 'Vedic') {
      return spec.contains('vedic') ||
          spec.contains('kundali') ||
          spec.contains('muhurat');
    }
    return spec.contains(selected.toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final astroColors = context.astroColors;
    final state = ref.watch(astrologerProvider);
    final wallet = ref.watch(walletProvider);
    final pass = ref.watch(celestialPassProvider);
    final hasPassDiscount = pass.isActive && pass.isBillingAvailable;
    final isMobile = Responsive.isMobile(context);
    final isDesktop = Responsive.isDesktop(context);

    final q = _searchQuery.trim().toLowerCase();
    final visible = state.astrologers.where((a) {
      final matchesSpec = _matchesSpecialty(a, state.selectedSpecialty);
      final matchesQuery =
          q.isEmpty ||
          a.name.toLowerCase().contains(q) ||
          a.specialty.toLowerCase().contains(q) ||
          a.languages.any((l) => l.toLowerCase().contains(q));
      return matchesSpec && matchesQuery;
    }).toList();

    final walletPill = Material(
      color: t.surface,
      shape: StadiumBorder(side: BorderSide(color: t.outlineVariant)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(RoutePaths.wallet),
        hoverColor: t.softSurface,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 16,
                color: t.primary,
              ),
              const SizedBox(width: 6),
              Text(
                Formatters.currencyInr(wallet.cashBalance),
                style: t.labelMd(t.primary, true),
              ),
            ],
          ),
        ),
      ),
    );

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          if (isMobile)
            EditorialContextualHeader(
              tokens: t,
              backTooltip: 'Back to Home',
              onBack: () => context.canPop()
                  ? context.pop()
                  : context.go(RoutePaths.home),
              title: 'Astrologers',
              horizontalPadding: 16,
              trailing: walletPill,
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 16 : 24,
                isMobile ? 20 : 24,
                isMobile ? 16 : 24,
                32,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isDesktop ? 1120 : 720,
                  ),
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
                                Text(
                                  'Consult an astrologer',
                                  style: t.headlineLg(),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Transparent session pricing · Pay via Wallet or UPI.',
                                  style: t.bodySm(),
                                ),
                              ],
                            ),
                          ),
                          if (!isMobile) ...[
                            const SizedBox(width: 12),
                            walletPill,
                          ],
                        ],
                      ),
                      const SizedBox(height: 18),
                      // Pill Segmented Tabs: Directory | My Sessions
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: t.softSurface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: t.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _SegmentTab(
                                tokens: t,
                                label: 'Directory',
                                selected: _tabIndex == 0,
                                onTap: () => setState(() => _tabIndex = 0),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _SegmentTab(
                                tokens: t,
                                label: 'My Sessions (${state.bookings.length})',
                                selected: _tabIndex == 1,
                                onTap: () => setState(() => _tabIndex = 1),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (_tabIndex == 0)
                        _buildDirectory(
                          context: context,
                          t: t,
                          astroColors: astroColors,
                          state: state,
                          visible: visible,
                          hasPassDiscount: hasPassDiscount,
                        )
                      else
                        _buildMySessions(
                          context: context,
                          t: t,
                          astroColors: astroColors,
                          state: state,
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

  Widget _buildDirectory({
    required BuildContext context,
    required EditorialTokens t,
    required AstromettColors astroColors,
    required AstrologerState state,
    required List<AstrologerProfile> visible,
    required bool hasPassDiscount,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _searchQuery = v),
          style: t.bodyMd(t.onSurface),
          decoration: InputDecoration(
            hintText: 'Search by name, specialization or language...',
            prefixIcon: Icon(
              Icons.search_rounded,
              size: 20,
              color: t.onSurfaceVariant,
            ),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                    icon: const Icon(Icons.close_rounded, size: 18),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final s in _specialties) ...[
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Material(
                    color: state.selectedSpecialty == s
                        ? t.primaryContainer
                        : t.surface,
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: state.selectedSpecialty == s
                            ? t.primary
                            : t.outlineVariant,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => ref
                          .read(astrologerProvider.notifier)
                          .filterSpecialty(s),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: Text(
                          s,
                          style: t.labelMd(
                            state.selectedSpecialty == s
                                ? t.primary
                                : t.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              if (state.selectedSpecialty != 'All' || _searchQuery.isNotEmpty)
                TextButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                    ref.read(astrologerProvider.notifier).filterSpecialty('All');
                  },
                  child: const Text('Clear'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (visible.isEmpty)
          EditorialSurfaceCard(
            tokens: t,
            radius: 24,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: t.secondaryContainer,
                  child: Icon(
                    Icons.auto_awesome_outlined,
                    size: 24,
                    color: t.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Astrologer profiles will appear here.',
                  textAlign: TextAlign.center,
                  style: t.headlineSm(),
                ),
                const SizedBox(height: 6),
                Text(
                  'Verified astrologers, availability, and consultation pricing will load from the backend.',
                  textAlign: TextAlign.center,
                  style: t.bodySm(),
                ),
              ],
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 900
                  ? 3
                  : (constraints.maxWidth >= 600 ? 2 : 1);
              if (cols == 1) {
                return Column(
                  children: [
                    for (final a in visible) ...[
                      _AstrologerDirectoryCard(
                        tokens: t,
                        astroColors: astroColors,
                        astrologer: a,
                        hasPassDiscount: hasPassDiscount,
                      ),
                      const SizedBox(height: 14),
                    ],
                  ],
                );
              }
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: 204,
                ),
                itemCount: visible.length,
                itemBuilder: (context, index) => _AstrologerDirectoryCard(
                  tokens: t,
                  astroColors: astroColors,
                  astrologer: visible[index],
                  hasPassDiscount: hasPassDiscount,
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildMySessions({
    required BuildContext context,
    required EditorialTokens t,
    required AstromettColors astroColors,
    required AstrologerState state,
  }) {
    if (state.bookings.isEmpty) {
      return EditorialSurfaceCard(
        tokens: t,
        radius: 24,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: Column(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: t.secondaryContainer,
              child: Icon(
                Icons.chat_bubble_outline_rounded,
                size: 22,
                color: t.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'No consultations yet.',
              textAlign: TextAlign.center,
              style: t.headlineSm(),
            ),
            const SizedBox(height: 6),
            Text(
              'Book your first consultation with a verified astrologer.',
              textAlign: TextAlign.center,
              style: t.bodySm(),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => setState(() => _tabIndex = 0),
              style: ElevatedButton.styleFrom(
                backgroundColor: t.primary,
                foregroundColor: t.onPrimary,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              child: const Text('Browse astrologers'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (final b in state.bookings) ...[
          EditorialSurfaceCard(
            tokens: t,
            radius: 20,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      b.id.toUpperCase(),
                      style: t.monoMd(t.onSurfaceVariant),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: astroColors.success.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        b.status,
                        style: t.labelSm(astroColors.success),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(b.astrologerName, style: t.titleMd()),
                const SizedBox(height: 4),
                Text(
                  '${b.slotLabel} · ${b.mode.name.toUpperCase()} · ${Formatters.currencyInr(b.feePaid)} (${b.paymentMethod})',
                  style: t.bodySm(),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => context.push(
                    RoutePaths.astrologerConsultationPath(b.astrologerId),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: t.softSurface,
                    foregroundColor: t.primary,
                    side: BorderSide(color: t.outlineVariant),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: const Text('Open Session'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.tokens,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final EditorialTokens tokens;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? tokens.primary : Colors.transparent,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.labelMd(
                selected ? tokens.onPrimary : tokens.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AstrologerDirectoryCard extends StatelessWidget {
  const _AstrologerDirectoryCard({
    required this.tokens,
    required this.astroColors,
    required this.astrologer,
    required this.hasPassDiscount,
  });

  final EditorialTokens tokens;
  final AstromettColors astroColors;
  final AstrologerProfile astrologer;
  final bool hasPassDiscount;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final a = astrologer;
    final effectiveFee = hasPassDiscount
        ? (a.feePerSession * 0.85).round()
        : a.feePerSession;

    return EditorialSurfaceCard(
      tokens: t,
      radius: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: t.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: t.outlineVariant),
                ),
                child: Text(
                  a.initials,
                  style: t.headlineSm(t.primary),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            a.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.headlineSm(),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: astroColors.success.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${a.rating} ★ (${a.consultationsCount})',
                            style: t.labelSm(astroColors.success, true),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${a.specialty} · ${a.experienceYears} yrs',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodySm(),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      a.languages.join(', '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodySm(t.secondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: t.outlineVariant)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            Formatters.currencyInr(effectiveFee),
                            style: t.labelLg(t.primary, true),
                          ),
                          Text(
                            '/ 20-min session',
                            style: t.bodySm(),
                          ),
                        ],
                      ),
                      if (hasPassDiscount)
                        Text(
                          '15% Celestial Pass savings applied',
                          style: t.labelSm(t.secondary),
                        ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      context.push(RoutePaths.astrologerProfilePath(a.id)),
                  style: TextButton.styleFrom(
                    foregroundColor: t.secondary,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text('Profile'),
                ),
                const SizedBox(width: 4),
                ElevatedButton(
                  onPressed: () =>
                      context.push(RoutePaths.astrologerBookingPath(a.id)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: t.primary,
                    foregroundColor: t.onPrimary,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  child: const Text('Book Session'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
