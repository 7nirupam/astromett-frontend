import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/responsive.dart';
import '../../../models/app_enums.dart';
import '../../../models/user_profile.dart';
import '../../../services/demo_profile_fixture.dart';
import '../../../shared/components/profile_summary_card.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../../shared/widgets/editorial_top_utility_bar.dart';
import '../../../shared/widgets/state_views.dart';
import '../../authentication/providers/auth_provider.dart';
import '../../follow/providers/follow_provider.dart';
import '../../notifications/providers/notifications_provider.dart';
import '../../private_chat/providers/chat_provider.dart';
import '../../profile/providers/profile_photos_provider.dart';
import '../../rewards/providers/rewards_provider.dart';
import '../../shop/providers/shop_provider.dart';
import '../../wallet/providers/wallet_provider.dart';
import '../models/discover_filter.dart';
import '../providers/discover_provider.dart';

/// Match Discovery & Cosmic Matches view faithfully reproducing
/// `astromett_match_discovery.html` with the shared Astromett Home visual
/// language (`EditorialTokens`, `EditorialTopUtilityStrip`, `EditorialBrandTopBar`),
/// real filtering, empty/loading/error states, and zero fabricated data.
class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  int _selectedTab = 0;
  bool _filtersExpanded = false;
  String _cosmicSort = 'Highest compatibility';
  final Set<String> _sentInterestIds = {};
  final Set<String> _passedProfileIds = {};
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(discoverFilterProvider).searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<UserProfile> _sortedCosmic(List<UserProfile> input) {
    final list = input.where((p) => p.compatibilityScore >= 75).toList();
    switch (_cosmicSort) {
      case 'Nearby':
        final myCity =
            (ref.read(authProvider).currentUser ?? DemoProfileFixture.demoUser)
                .city
                .toLowerCase();
        list.sort((a, b) {
          final aSame = a.city.toLowerCase() == myCity ? 0 : 1;
          final bSame = b.city.toLowerCase() == myCity ? 0 : 1;
          if (aSame != bSame) return aSame.compareTo(bSame);
          return b.compatibilityScore.compareTo(a.compatibilityScore);
        });
      case 'Newest':
        list.sort((a, b) => a.age.compareTo(b.age));
      default:
        list.sort(
          (a, b) => b.compatibilityScore.compareTo(a.compatibilityScore),
        );
    }
    return list;
  }

  void _handlePassProfile(UserProfile profile) {
    setState(() => _passedProfileIds.add(profile.id));
    final firstName = profile.fullName.trim().split(RegExp(r'\s+')).first;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Skipped $firstName for this session.'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (mounted) {
                setState(() => _passedProfileIds.remove(profile.id));
              }
            },
          ),
        ),
      );
  }

  Future<void> _showMutualMatchModal({
    required UserProfile peer,
    required String conversationId,
    required UserProfile currentUser,
    Uint8List? selfAvatarBytes,
  }) async {
    final t = EditorialTokens.of(context);
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: EditorialSurfaceCard(
            tokens: t,
            radius: 24,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: t.romanticContainer,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.favorite_rounded,
                    size: 24,
                    color: t.onRomanticContainer,
                  ),
                ),
                const SizedBox(height: 14),
                Text('Mutual Resonance', style: t.labelMd(t.secondary)),
                const SizedBox(height: 4),
                Text(
                  "It's a Match!",
                  textAlign: TextAlign.center,
                  style: t.headlineLg(t.onSurface),
                ),
                const SizedBox(height: 6),
                Text(
                  'You and ${peer.fullName} are connected and ready to chat.',
                  textAlign: TextAlign.center,
                  style: t.bodyMd(t.onSurfaceVariant),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _ModalCircleAvatar(
                      tokens: t,
                      initials: currentUser.initials,
                      imageBytes: selfAvatarBytes,
                      imageUrl: currentUser.photoUrl,
                      borderColor: t.romanticAccent,
                    ),
                    const SizedBox(width: 12),
                    _ModalCircleAvatar(
                      tokens: t,
                      initials: peer.initials,
                      imageUrl: peer.photoUrl,
                      borderColor: t.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      context.go(RoutePaths.chatThreadPath(conversationId));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: t.primary,
                      foregroundColor: t.onPrimary,
                      minimumSize: const Size.fromHeight(48),
                      shape: const StadiumBorder(),
                      elevation: 0,
                    ),
                    child: Text('Start Chat', style: t.labelLg(t.onPrimary)),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: t.softSurface,
                      foregroundColor: t.onSurface,
                      side: BorderSide(color: t.outlineVariant),
                      minimumSize: const Size.fromHeight(44),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      'Keep Discovering',
                      style: t.labelMd(t.onSurface),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleLikeOrExpressInterest(UserProfile profile) async {
    final t = EditorialTokens.of(context);
    final chat = ref.read(chatProvider.notifier);
    final decision = chat.checkPermissionFor(profile);

    if (decision == MessagePermissionDecision.allowed) {
      final convId = chat.openOrCreateConversation(profile);
      final currentUser =
          ref.read(authProvider).currentUser ?? DemoProfileFixture.demoUser;
      final primaryPhoto = ref.read(profilePhotosProvider.notifier).primaryPhoto;
      await _showMutualMatchModal(
        peer: profile,
        conversationId: convId,
        currentUser: currentUser,
        selfAvatarBytes: primaryPhoto?.bytes,
      );
      return;
    }

    if (decision == MessagePermissionDecision.requiresRequest) {
      final firstName = profile.fullName.trim().split(RegExp(r'\s+')).first;
      final noteCtrl = TextEditingController();
      var shareCompatibility = true;

      final sent = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialogState) {
            final dt = EditorialTokens.of(ctx);
            return AlertDialog(
              backgroundColor: dt.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: dt.outlineVariant),
              ),
              titlePadding: const EdgeInsets.fromLTRB(24, 22, 16, 8),
              contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
              actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Express interest in $firstName?',
                      style: dt.headlineSm(dt.onSurface),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    icon: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: dt.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Optional introduction note',
                          style: dt.bodyMd(dt.onSurface),
                        ),
                        Text(
                          '${noteCtrl.text.length} / 140',
                          style: dt.monoMd(dt.onSurfaceVariant),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: noteCtrl,
                      maxLength: 140,
                      maxLines: 3,
                      buildCounter: (
                        _, {
                        required currentLength,
                        required isFocused,
                        maxLength,
                      }) => null,
                      onChanged: (_) => setDialogState(() {}),
                      decoration: InputDecoration(
                        hintText:
                            'Share a respectful note about what resonated...',
                        filled: true,
                        fillColor: dt.softSurface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: dt.outlineVariant),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: dt.outlineVariant),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: shareCompatibility,
                      activeColor: dt.primary,
                      onChanged: (v) =>
                          setDialogState(() => shareCompatibility = v ?? true),
                      title: Text(
                        'Share my compatibility summary',
                        style: dt.bodyMd(dt.onSurface),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                OutlinedButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: dt.onSurface,
                    backgroundColor: dt.softSurface,
                    side: BorderSide(color: dt.outlineVariant),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: dt.primary,
                    foregroundColor: dt.onPrimary,
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: const Text('Send interest'),
                ),
              ],
            );
          },
        ),
      );

      final customNote = noteCtrl.text.trim();
      noteCtrl.dispose();
      if (sent == true && mounted) {
        chat.sendMessageRequest(
          profile,
          customNote.isNotEmpty
              ? customNote
              : 'Hi $firstName, I appreciated your profile and would love to connect.',
        );
        setState(() => _sentInterestIds.add(profile.id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: t.primary,
            content: Text(
              'Interest sent to $firstName.',
              style: TextStyle(color: t.onPrimary),
            ),
          ),
        );
      }
      return;
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            decision == MessagePermissionDecision.blocked
                ? 'This member is blocked.'
                : 'This member restricts direct messages.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final screen = Responsive.of(context);
    final isMobile = screen == ScreenSize.mobile;
    final isTablet = screen == ScreenSize.tablet;
    final isDesktop = screen == ScreenSize.desktop;

    final auth = ref.watch(authProvider);
    final user = auth.currentUser ?? DemoProfileFixture.demoUser;
    final isDemo = user.id == DemoProfileFixture.demoUser.id;
    ref.watch(profilePhotosProvider);
    final primaryPhoto = ref.read(profilePhotosProvider.notifier).primaryPhoto;
    final wallet = ref.watch(walletProvider);
    final shop = ref.watch(shopProvider);
    final rewards = ref.watch(rewardsProvider);
    final notifications = ref.watch(notificationsProvider);

    final filter = ref.watch(discoverFilterProvider);
    final sourceProfiles = ref.watch(discoverProfilesSourceProvider);
    final filteredProfiles = ref.watch(discoverProfilesProvider);
    final isLoading = ref.watch(discoverLoadingProvider);
    final errorMessage = ref.watch(discoverErrorProvider);
    final follow = ref.watch(followProvider);
    final chatNotifier = ref.read(chatProvider.notifier);

    final nonPassedProfiles = filteredProfiles
        .where((p) => !_passedProfileIds.contains(p.id))
        .toList();

    final visibleProfiles = _selectedTab == 1
        ? _sortedCosmic(nonPassedProfiles)
        : nonPassedProfiles;

    final activeChips = <({String label, VoidCallback onRemove})>[
      if (filter.minAge != 21 || filter.maxAge != 40)
        (
          label: 'Age ${filter.minAge}-${filter.maxAge}',
          onRemove: () => ref
              .read(discoverFilterProvider.notifier)
              .applyFilter(filter.copyWith(minAge: 21, maxAge: 40)),
        ),
      if (filter.zodiacSign != null)
        (
          label: 'Sign: ${filter.zodiacSign}',
          onRemove: () => ref
              .read(discoverFilterProvider.notifier)
              .applyFilter(filter.copyWith(clearZodiac: true)),
        ),
      if (filter.marriageIntent != null)
        (
          label: 'Intent: ${filter.marriageIntent}',
          onRemove: () => ref
              .read(discoverFilterProvider.notifier)
              .applyFilter(filter.copyWith(clearIntent: true)),
        ),
      if (filter.city.isNotEmpty)
        (
          label: filter.city,
          onRemove: () => ref
              .read(discoverFilterProvider.notifier)
              .applyFilter(filter.copyWith(city: '')),
        ),
      if (filter.verifiedOnly)
        (
          label: 'Verified only',
          onRemove: () => ref
              .read(discoverFilterProvider.notifier)
              .applyFilter(filter.copyWith(verifiedOnly: false)),
        ),
      if (filter.minCompatibility > 0)
        (
          label: 'Min ${filter.minCompatibility}%',
          onRemove: () => ref
              .read(discoverFilterProvider.notifier)
              .applyFilter(filter.copyWith(minCompatibility: 0)),
        ),
    ];

    final pageTitle = _selectedTab == 1 ? 'Cosmic matches' : 'Matches';
    final pageSubtitle = _selectedTab == 1
        ? 'Profiles ranked by astrological compatibility insights.'
        : 'Compatibility scores are thoughtful insights, not guarantees.';
    final countLabel = sourceProfiles.isEmpty
        ? 'Showing 0 verified profiles'
        : 'Showing ${visibleProfiles.length} of ${sourceProfiles.length} verified profiles';

    final horizontalPad = isMobile ? 16.0 : (isDesktop ? 32.0 : 24.0);
    final verticalPad = isMobile ? 20.0 : 24.0;

    final filterTogglePill = Material(
      color: _filtersExpanded ? t.primaryContainer : t.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: _filtersExpanded || filter.hasActiveFilters
              ? t.primary
              : t.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _filtersExpanded = !_filtersExpanded),
        hoverColor: t.softSurface,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.tune_rounded,
                size: 18,
                color: _filtersExpanded ? t.primary : t.onSurface,
              ),
              const SizedBox(width: 6),
              Text(
                'Filters',
                style: t.labelMd(_filtersExpanded ? t.primary : t.onSurface),
              ),
              if (filter.hasActiveFilters) ...[
                const SizedBox(width: 6),
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: t.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    final bodyScroll = SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        horizontalPad,
        verticalPad,
        horizontalPad,
        isMobile ? 28.0 : 40.0,
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isDesktop ? 1120 : 880),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Page Header matching Home screenshot on Desktop/Tablet and Stitch Match Discovery on Mobile
              if (isMobile)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                pageTitle,
                                style: t.headlineLg(t.onSurface),
                              ),
                              if (isDemo) _DemoBadgePill(tokens: t),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            pageSubtitle,
                            style: t.bodySm(t.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    filterTogglePill,
                  ],
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                countLabel,
                                style: t.bodySm(t.onSurfaceVariant),
                              ),
                              if (isDemo) _DemoBadgePill(tokens: t),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(pageTitle, style: t.headlineLg(t.onSurface)),
                          const SizedBox(height: 2),
                          Text(
                            pageSubtitle,
                            style: t.bodyMd(t.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    EditorialTopUtilityStrip(
                      tokens: t,
                      rewardPointsOverride: rewards.points,
                      cashBalanceOverride: wallet.cashBalance,
                      cartCountOverride: shop.cartCount,
                      unreadNotificationsOverride: notifications.unreadCount,
                      userInitialsOverride: user.initials,
                      avatarBytesOverride: primaryPhoto?.bytes,
                      userNameOverride: user.fullName,
                    ),
                  ],
                ),

              const SizedBox(height: 18),

              // Search & Tab Toolbar
              if (_selectedTab == 0) ...[
                _EditorialSearchInput(
                  tokens: t,
                  controller: _searchController,
                  hint: 'Search by name, city, profession, or zodiac...',
                  onChanged: (v) =>
                      ref.read(discoverFilterProvider.notifier).updateSearch(v),
                  onClear: () {
                    _searchController.clear();
                    ref.read(discoverFilterProvider.notifier).updateSearch('');
                  },
                ),
                const SizedBox(height: 14),
              ],

              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _SegmentedDiscoverTabs(
                    tokens: t,
                    selectedTab: _selectedTab,
                    onTabChanged: (idx) => setState(() => _selectedTab = idx),
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (_passedProfileIds.isNotEmpty)
                        TextButton.icon(
                          onPressed: () =>
                              setState(() => _passedProfileIds.clear()),
                          icon: Icon(
                            Icons.refresh_rounded,
                            size: 16,
                            color: t.secondary,
                          ),
                          label: Text(
                            'Reset skipped (${_passedProfileIds.length})',
                            style: t.labelMd(t.secondary),
                          ),
                        ),
                      if (_selectedTab == 1 && visibleProfiles.isNotEmpty)
                        _CosmicSortPill(
                          tokens: t,
                          value: _cosmicSort,
                          onChanged: (v) {
                            if (v != null) setState(() => _cosmicSort = v);
                          },
                        ),
                      if (!isMobile) filterTogglePill,
                    ],
                  ),
                ],
              ),

              // Collapsible Discovery Preferences Panel (exact Stitch collapsible card + full functional controls)
              if (_filtersExpanded) ...[
                const SizedBox(height: 16),
                _DiscoveryPreferencesPanel(
                  tokens: t,
                  sourceProfiles: sourceProfiles,
                  isDesktopOrTablet: !isMobile,
                  onDone: () => setState(() => _filtersExpanded = false),
                  onOpenFullPage: () {
                    setState(() => _filtersExpanded = false);
                    context.go(RoutePaths.discoverFilters);
                  },
                ),
              ],

              // Active Filter Chips
              if (activeChips.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final chip in activeChips)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: t.primaryContainer,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: t.outlineVariant),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              chip.label,
                              style: t.labelMd(t.primary),
                            ),
                            const SizedBox(width: 6),
                            InkWell(
                              onTap: chip.onRemove,
                              borderRadius: BorderRadius.circular(10),
                              child: Icon(
                                Icons.close_rounded,
                                size: 15,
                                color: t.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    TextButton(
                      onPressed: () {
                        _searchController.clear();
                        ref.read(discoverFilterProvider.notifier).reset();
                      },
                      child: Text(
                        'Clear all',
                        style: t.labelMd(t.secondary),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 20),

              // Loading / Error / Empty / Populated Feed
              if (isLoading)
                _DiscoverLoadingGrid(
                  tokens: t,
                  cols: isDesktop ? 3 : (isTablet ? 2 : 1),
                )
              else if (errorMessage != null)
                EditorialSurfaceCard(
                  tokens: t,
                  radius: 24,
                  backgroundColor: t.softSurface,
                  padding: const EdgeInsets.all(24),
                  child: ErrorStateView(message: errorMessage),
                )
              else if (visibleProfiles.isEmpty)
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: EditorialSurfaceCard(
                      tokens: t,
                      radius: 24,
                      backgroundColor: t.softSurface,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 32,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: t.primaryContainer,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              _selectedTab == 1
                                  ? Icons.auto_awesome_outlined
                                  : Icons.explore_outlined,
                              size: 24,
                              color: t.secondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _selectedTab == 1
                                ? 'No calculated matches yet.'
                                : 'No matches available yet.',
                            textAlign: TextAlign.center,
                            style: t.headlineSm(t.onSurface),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _selectedTab == 1
                                ? 'Add your birth details to see compatibility.'
                                : (filter.hasActiveFilters ||
                                        filter.searchQuery.isNotEmpty)
                                ? 'No verified profiles matched your current filters. Try widening your search.'
                                : 'Verified profiles aligned with your preferences will appear here once connected.',
                            textAlign: TextAlign.center,
                            style: t.bodyMd(t.onSurfaceVariant),
                          ),
                          const SizedBox(height: 18),
                          ElevatedButton(
                            onPressed: _selectedTab == 1
                                ? () => context.go(RoutePaths.editProfile)
                                : () {
                                    if (filter.hasActiveFilters ||
                                        filter.searchQuery.isNotEmpty) {
                                      _searchController.clear();
                                      ref
                                          .read(discoverFilterProvider.notifier)
                                          .reset();
                                    } else {
                                      setState(() => _filtersExpanded = true);
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: t.primary,
                              foregroundColor: t.onPrimary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 13,
                              ),
                              shape: const StadiumBorder(),
                              elevation: 0,
                            ),
                            child: Text(
                              _selectedTab == 1
                                  ? 'Add birth details'
                                  : (filter.hasActiveFilters ||
                                          filter.searchQuery.isNotEmpty)
                                  ? 'Reset filters'
                                  : 'Adjust filters',
                              style: t.labelLg(t.onPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else ...[
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = isDesktop
                        ? (_selectedTab == 1 ? 2 : 3)
                        : (isTablet ? 2 : 1);
                    final gap = isDesktop ? 18.0 : 16.0;
                    final cardWidth =
                        (constraints.maxWidth - (cols - 1) * gap) / cols;
                    final variant = _selectedTab == 1
                        ? ProfileCardVariant.cosmicMatch
                        : (isDesktop
                              ? ProfileCardVariant.discover
                              : ProfileCardVariant.tabletOrMobile);

                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final profile in visibleProfiles)
                          SizedBox(
                            width: cardWidth,
                            child: ProfileSummaryCard(
                              profile: profile,
                              variant: variant,
                              isMobileDensity: isMobile,
                              isFollowing: follow.isFollowing(profile.id),
                              hasExpressedInterest:
                                  _sentInterestIds.contains(profile.id),
                              isDirectMatchAllowed:
                                  chatNotifier.checkPermissionFor(profile) ==
                                  MessagePermissionDecision.allowed,
                              onPassTap: () => _handlePassProfile(profile),
                              onTap: () => context.go(
                                RoutePaths.profileDetailPath(profile.id),
                              ),
                              onViewCompatibility: () => context.go(
                                RoutePaths.compatibilityPath(profile.id),
                              ),
                              onFollowToggle: () => ref
                                  .read(followProvider.notifier)
                                  .toggleFollow(profile),
                              onMessageTap: () =>
                                  _handleLikeOrExpressInterest(profile),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                EditorialSurfaceCard(
                  tokens: t,
                  radius: 16,
                  backgroundColor: t.softSurface,
                  hasShadow: false,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: t.onSurfaceVariant,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _selectedTab == 1
                              ? 'Interpretive guidance, not a guarantee.'
                              : 'Astrology compatibility is presented as interpretive guidance, never as a guarantee. Private birth times stay hidden by default.',
                          style: t.bodySm(t.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    return ColoredBox(
      color: t.background,
      child: isMobile
          ? Column(
              children: [
                EditorialBrandTopBar(
                  tokens: t,
                  cashBalance: wallet.cashBalance,
                  cartCount: shop.cartCount,
                  userInitials: user.initials,
                  avatarBytes: primaryPhoto?.bytes,
                ),
                Expanded(child: bodyScroll),
              ],
            )
          : bodyScroll,
    );
  }
}

class _DemoBadgePill extends StatelessWidget {
  const _DemoBadgePill({required this.tokens});

  final EditorialTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: tokens.rewardTokenContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'Demo data',
        style: tokens.labelSm(tokens.onRewardTokenContainer),
      ),
    );
  }
}

class _EditorialSearchInput extends StatelessWidget {
  const _EditorialSearchInput({
    required this.tokens,
    required this.controller,
    required this.hint,
    required this.onChanged,
    required this.onClear,
  });

  final EditorialTokens tokens;
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: tokens.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 14, right: 8),
            child: Icon(
              Icons.search_rounded,
              size: 20,
              color: tokens.onSurfaceVariant,
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: tokens.bodyMd(tokens.onSurface),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: tokens.bodyMd(tokens.onSurfaceVariant),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            IconButton(
              tooltip: 'Clear search',
              onPressed: onClear,
              icon: Icon(
                Icons.close_rounded,
                size: 18,
                color: tokens.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class _SegmentedDiscoverTabs extends StatelessWidget {
  const _SegmentedDiscoverTabs({
    required this.tokens,
    required this.selectedTab,
    required this.onTabChanged,
  });

  final EditorialTokens tokens;
  final int selectedTab;
  final ValueChanged<int> onTabChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: tokens.softSurface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tokens.outlineVariant),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _TabPill(
              tokens: tokens,
              label: 'All Profiles',
              selected: selectedTab == 0,
              onTap: () => onTabChanged(0),
            ),
            const SizedBox(width: 4),
            _TabPill(
              tokens: tokens,
              label: 'Cosmic Matches',
              selected: selectedTab == 1,
              onTap: () => onTabChanged(1),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: tokens.labelMd(
              selected ? tokens.onPrimary : tokens.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _CosmicSortPill extends StatelessWidget {
  const _CosmicSortPill({
    required this.tokens,
    required this.value,
    required this.onChanged,
  });

  final EditorialTokens tokens;
  final String value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tokens.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          onChanged: onChanged,
          dropdownColor: tokens.surface,
          style: tokens.labelMd(tokens.onSurface),
          items: const [
            DropdownMenuItem(
              value: 'Highest compatibility',
              child: Text('Highest compatibility'),
            ),
            DropdownMenuItem(value: 'Newest', child: Text('Newest')),
            DropdownMenuItem(value: 'Nearby', child: Text('Nearby')),
          ],
        ),
      ),
    );
  }
}

/// Stitch Collapsible "Discovery preferences" Panel (`astromett_match_discovery.html`)
/// combined cleanly with live age, city, education, zodiac, timeline & verification filters.
class _DiscoveryPreferencesPanel extends ConsumerStatefulWidget {
  const _DiscoveryPreferencesPanel({
    required this.tokens,
    required this.sourceProfiles,
    required this.isDesktopOrTablet,
    required this.onDone,
    required this.onOpenFullPage,
  });

  final EditorialTokens tokens;
  final List<UserProfile> sourceProfiles;
  final bool isDesktopOrTablet;
  final VoidCallback onDone;
  final VoidCallback onOpenFullPage;

  @override
  ConsumerState<_DiscoveryPreferencesPanel> createState() =>
      _DiscoveryPreferencesPanelState();
}

class _DiscoveryPreferencesPanelState
    extends ConsumerState<_DiscoveryPreferencesPanel> {
  late RangeValues _ageRange;
  late TextEditingController _cityController;
  late TextEditingController _educationController;
  String? _zodiacSign;
  String? _marriageIntent;
  bool _verifiedOnly = false;
  bool _minSynergy70 = false;

  @override
  void initState() {
    super.initState();
    _syncFromProvider(ref.read(discoverFilterProvider));
  }

  void _syncFromProvider(DiscoverFilter f) {
    _ageRange = RangeValues(f.minAge.toDouble(), f.maxAge.toDouble());
    _cityController = TextEditingController(text: f.city);
    _educationController = TextEditingController(text: f.education);
    _zodiacSign = f.zodiacSign;
    _marriageIntent = f.marriageIntent;
    _verifiedOnly = f.verifiedOnly;
    _minSynergy70 = f.minCompatibility >= 70;
  }

  @override
  void dispose() {
    _cityController.dispose();
    _educationController.dispose();
    super.dispose();
  }

  DiscoverFilter _draftFilter() => DiscoverFilter(
    searchQuery: ref.read(discoverFilterProvider).searchQuery,
    minAge: _ageRange.start.round(),
    maxAge: _ageRange.end.round(),
    city: _cityController.text.trim(),
    education: _educationController.text.trim(),
    zodiacSign: _zodiacSign,
    marriageIntent: _marriageIntent,
    verifiedOnly: _verifiedOnly,
    minCompatibility: _minSynergy70 ? 70 : 0,
  );

  int _previewCount(List<UserProfile> source) {
    final draft = _draftFilter();
    return source.where((p) {
      if (p.age < draft.minAge || p.age > draft.maxAge) return false;
      if (draft.verifiedOnly && !p.isVerified) return false;
      if (p.compatibilityScore < draft.minCompatibility) return false;
      if (draft.zodiacSign != null && p.zodiacSign != draft.zodiacSign) {
        return false;
      }
      if (draft.marriageIntent != null &&
          p.marriageIntent != draft.marriageIntent) {
        return false;
      }
      if (draft.city.isNotEmpty &&
          !p.city.toLowerCase().contains(draft.city.toLowerCase())) {
        return false;
      }
      if (draft.education.isNotEmpty &&
          !p.education.toLowerCase().contains(draft.education.toLowerCase())) {
        return false;
      }
      return true;
    }).length;
  }

  List<String> _cityOptions() {
    final fromProfiles = <String>{
      for (final p in widget.sourceProfiles)
        if (p.city.trim().isNotEmpty) p.city.trim(),
    };
    if (fromProfiles.isNotEmpty) {
      return fromProfiles.take(6).toList();
    }
    return const ['Bengaluru', 'Pune', 'Mumbai'];
  }

  void _selectCityChip(String city) {
    setState(() {
      _cityController.text = city;
    });
    ref.read(discoverFilterProvider.notifier).applyFilter(_draftFilter());
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final matchCount = _previewCount(widget.sourceProfiles);
    final cities = _cityOptions();
    final selectedCity = _cityController.text.trim();

    return EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Discovery preferences',
                  style: t.titleMd(t.onSurface),
                ),
              ),
              TextButton(
                onPressed: widget.onOpenFullPage,
                child: Text('Full page', style: t.labelMd(t.onSurfaceVariant)),
              ),
              TextButton(
                onPressed: widget.onDone,
                child: Text('Done', style: t.labelMd(t.secondary)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _CityChoicePill(
                tokens: t,
                label: 'All Cities',
                selected: selectedCity.isEmpty,
                onTap: () => _selectCityChip(''),
              ),
              for (final city in cities)
                _CityChoicePill(
                  tokens: t,
                  label: city,
                  selected: selectedCity.toLowerCase() == city.toLowerCase(),
                  onTap: () => _selectCityChip(city),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: t.outlineVariant),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Age range', style: t.labelLg(t.onSurface)),
              Text(
                '${_ageRange.start.round()} – ${_ageRange.end.round()} yrs',
                style: t.monoMd(t.primary),
              ),
            ],
          ),
          RangeSlider(
            values: _ageRange,
            min: 21,
            max: 45,
            divisions: 24,
            activeColor: t.primary,
            onChanged: (v) => setState(() => _ageRange = v),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final twoCol = constraints.maxWidth >= 560;
              final colWidth = twoCol
                  ? (constraints.maxWidth - 12) / 2
                  : constraints.maxWidth;

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: colWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('City', style: t.labelMd(t.onSurfaceVariant)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _cityController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Bengaluru, Pune, Mumbai...',
                            filled: true,
                            fillColor: t.softSurface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: t.outlineVariant),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: t.outlineVariant),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: colWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Education', style: t.labelMd(t.onSurfaceVariant)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _educationController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Postgraduate or Professional',
                            filled: true,
                            fillColor: t.softSurface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: t.outlineVariant),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: t.outlineVariant),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          Text('Zodiac signs', style: t.labelMd(t.onSurfaceVariant)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final z in AppConstants.zodiacSigns.take(8))
                _CityChoicePill(
                  tokens: t,
                  label: z,
                  selected: _zodiacSign == z,
                  onTap: () =>
                      setState(() => _zodiacSign = _zodiacSign == z ? null : z),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text('Marriage timeline', style: t.labelMd(t.onSurfaceVariant)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String?>(
            initialValue: _marriageIntent,
            isExpanded: true,
            dropdownColor: t.surface,
            decoration: InputDecoration(
              filled: true,
              fillColor: t.softSurface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: t.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: t.outlineVariant),
              ),
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('Any timeline')),
              ...AppConstants.marriageIntents.map(
                (i) => DropdownMenuItem(
                  value: i,
                  child: Text(i, overflow: TextOverflow.ellipsis),
                ),
              ),
            ],
            onChanged: (v) => setState(() => _marriageIntent = v),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Checkbox(
                    value: _verifiedOnly,
                    activeColor: t.primary,
                    onChanged: (v) =>
                        setState(() => _verifiedOnly = v ?? false),
                  ),
                  Text('Verified profiles only', style: t.bodyMd(t.onSurface)),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Checkbox(
                    value: _minSynergy70,
                    activeColor: t.primary,
                    onChanged: (v) =>
                        setState(() => _minSynergy70 = v ?? false),
                  ),
                  Text('Compatibility 70%+', style: t.bodyMd(t.onSurface)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    ref.read(discoverFilterProvider.notifier).reset();
                    setState(() {
                      _ageRange = const RangeValues(21, 40);
                      _cityController.clear();
                      _educationController.clear();
                      _zodiacSign = null;
                      _marriageIntent = null;
                      _verifiedOnly = false;
                      _minSynergy70 = false;
                    });
                    widget.onDone();
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    backgroundColor: t.softSurface,
                    foregroundColor: t.onSurface,
                    side: BorderSide(color: t.outlineVariant),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () {
                    ref
                        .read(discoverFilterProvider.notifier)
                        .applyFilter(_draftFilter());
                    widget.onDone();
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    backgroundColor: t.primary,
                    foregroundColor: t.onPrimary,
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: Text(
                    'Show $matchCount profiles',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CityChoicePill extends StatelessWidget {
  const _CityChoicePill({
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
      color: selected ? tokens.primary : tokens.softSurface,
      shape: StadiumBorder(
        side: selected
            ? BorderSide.none
            : BorderSide(color: tokens.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Text(
            label,
            style: tokens.labelMd(
              selected ? tokens.onPrimary : tokens.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _ModalCircleAvatar extends StatelessWidget {
  const _ModalCircleAvatar({
    required this.tokens,
    required this.initials,
    required this.borderColor,
    this.imageBytes,
    this.imageUrl,
  });

  final EditorialTokens tokens;
  final String initials;
  final Color borderColor;
  final Uint8List? imageBytes;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: tokens.primaryContainer,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: imageBytes != null
          ? Image.memory(
              imageBytes!,
              fit: BoxFit.cover,
              width: 64,
              height: 64,
            )
          : (imageUrl != null && imageUrl!.trim().isNotEmpty)
          ? Image.network(
              imageUrl!,
              fit: BoxFit.cover,
              width: 64,
              height: 64,
              errorBuilder: (_, _, _) =>
                  Text(initials, style: tokens.headlineSm(tokens.primary)),
            )
          : Text(initials, style: tokens.headlineSm(tokens.primary)),
    );
  }
}

class _DiscoverLoadingGrid extends StatelessWidget {
  const _DiscoverLoadingGrid({required this.tokens, required this.cols});

  final EditorialTokens tokens;
  final int cols;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 16.0;
        final w = (constraints.maxWidth - (cols - 1) * gap) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < cols; i++)
              SizedBox(
                width: w,
                child: EditorialSurfaceCard(
                  tokens: tokens,
                  radius: 24,
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(height: 220, color: tokens.softSurface),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 18,
                              width: 140,
                              decoration: BoxDecoration(
                                color: tokens.surfaceContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              height: 14,
                              width: 200,
                              decoration: BoxDecoration(
                                color: tokens.softSurface,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
