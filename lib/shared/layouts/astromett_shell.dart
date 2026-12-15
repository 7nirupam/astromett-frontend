import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/route_paths.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/astromett_colors.dart';
import '../../core/utils/responsive.dart';
import '../widgets/astromett_logo.dart';
import '../widgets/cosmic_avatar.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/cosmic_bottom_sheet.dart';
import '../widgets/editorial_tokens.dart';
import '../widgets/editorial_top_utility_bar.dart';

class _NavDestinationItem {
  const _NavDestinationItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.path,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String path;
}

/// Adaptive application shell matching `astromett_design_system.md` & Stitch HTML:
/// - Desktop: persistent 240px white sidebar (`#FFFFFF`) with 20px icons,
///   rounded-full `#F5F1FC` active pill, unread counters in Red Hat Mono, and Demo User card
/// - Tablet: compact 76px rail
/// - Mobile: sticky white top bar + 64px bottom navigation bar + drawer
class AstromettShell extends StatelessWidget {
  const AstromettShell({
    super.key,
    required this.currentPath,
    required this.child,
    this.isAdmin = false,
    this.unreadNotifications = 0,
    this.unreadChats = 0,
    this.userName = 'Demo User',
    this.userInitials = 'DU',
    this.zodiacSign = 'Libra',
  });

  final String currentPath;
  final Widget child;
  final bool isAdmin;
  final int unreadNotifications;
  final int unreadChats;
  final String userName;
  final String userInitials;
  final String zodiacSign;

  static const List<_NavDestinationItem> _primaryDestinations = [
    _NavDestinationItem(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      path: RoutePaths.home,
    ),
    _NavDestinationItem(
      label: 'Matches',
      icon: Icons.explore_outlined,
      selectedIcon: Icons.explore_rounded,
      path: RoutePaths.discover,
    ),
    _NavDestinationItem(
      label: 'Chats',
      icon: Icons.chat_bubble_outline_rounded,
      selectedIcon: Icons.chat_bubble_rounded,
      path: RoutePaths.chats,
    ),
    _NavDestinationItem(
      label: 'Astrology',
      icon: Icons.auto_awesome_outlined,
      selectedIcon: Icons.auto_awesome_rounded,
      path: RoutePaths.astrology,
    ),
    _NavDestinationItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      path: RoutePaths.profile,
    ),
  ];

  static const List<_NavDestinationItem> _secondaryDestinations = [
    _NavDestinationItem(
      label: 'AI Assistant',
      icon: Icons.psychology_outlined,
      selectedIcon: Icons.psychology_rounded,
      path: RoutePaths.aiAssistant,
    ),
    _NavDestinationItem(
      label: 'Astrologers',
      icon: Icons.stars_outlined,
      selectedIcon: Icons.stars_rounded,
      path: RoutePaths.astrologers,
    ),
    _NavDestinationItem(
      label: 'Astro Shop',
      icon: Icons.storefront_outlined,
      selectedIcon: Icons.storefront_rounded,
      path: RoutePaths.shop,
    ),
    _NavDestinationItem(
      label: 'Wallet',
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet_rounded,
      path: RoutePaths.wallet,
    ),
    _NavDestinationItem(
      label: 'Rewards',
      icon: Icons.card_giftcard_outlined,
      selectedIcon: Icons.card_giftcard_rounded,
      path: RoutePaths.rewards,
    ),
    _NavDestinationItem(
      label: 'Notifications',
      icon: Icons.notifications_outlined,
      selectedIcon: Icons.notifications_rounded,
      path: RoutePaths.notifications,
    ),
  ];

  int _selectedPrimaryIndex() {
    for (var i = 0; i < _primaryDestinations.length; i++) {
      if (currentPath == _primaryDestinations[i].path ||
          currentPath.startsWith('${_primaryDestinations[i].path}/')) {
        return i;
      }
    }
    return 0;
  }

  bool _isSelected(String itemPath) {
    if (itemPath == RoutePaths.profile &&
        currentPath.startsWith(RoutePaths.rewards)) {
      return false;
    }
    return currentPath == itemPath || currentPath.startsWith('$itemPath/');
  }

  String _mobileTitleForPath() {
    if (currentPath.startsWith(RoutePaths.discover)) return 'Matches';
    if (currentPath.startsWith(RoutePaths.chats)) return 'Chats';
    if (currentPath.startsWith(RoutePaths.astrology)) return 'Astrology';
    if (currentPath.startsWith(RoutePaths.rewards)) return 'Rewards';
    if (currentPath.startsWith(RoutePaths.profile)) return 'Profile';
    if (currentPath.startsWith(RoutePaths.aiAssistant)) return 'AI Assistant';
    if (currentPath.startsWith(RoutePaths.astrologers)) return 'Astrologers';
    if (currentPath.startsWith(RoutePaths.shop)) return 'Astro Shop';
    if (currentPath.startsWith(RoutePaths.wallet)) return 'Wallet';
    if (currentPath.startsWith(RoutePaths.notifications)) {
      return 'Notifications';
    }
    if (currentPath.startsWith(RoutePaths.admin)) return 'Admin Console';
    return 'Home';
  }

  bool _usesCustomMobileTopBar() {
    if (currentPath == RoutePaths.home ||
        currentPath == RoutePaths.notifications ||
        currentPath == RoutePaths.notificationPreferences ||
        currentPath == RoutePaths.discover ||
        currentPath == RoutePaths.discoverFilters ||
        currentPath == RoutePaths.profile ||
        currentPath == RoutePaths.chats ||
        currentPath.startsWith('${RoutePaths.chats}/') ||
        currentPath == RoutePaths.astrologers ||
        currentPath == RoutePaths.shop ||
        currentPath.startsWith('${RoutePaths.shop}/') ||
        currentPath == RoutePaths.wallet ||
        currentPath.startsWith('${RoutePaths.wallet}/') ||
        currentPath == RoutePaths.rewards ||
        currentPath.startsWith('${RoutePaths.rewards}/') ||
        currentPath == RoutePaths.astrology ||
        currentPath.startsWith('${RoutePaths.astrology}/') ||
        currentPath == RoutePaths.admin ||
        currentPath.startsWith('${RoutePaths.admin}/')) {
      return true;
    }
    if (currentPath.startsWith('${RoutePaths.discover}/profile/') ||
        currentPath.startsWith('${RoutePaths.discover}/compatibility/')) {
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.astroColors;
    final t = EditorialTokens.of(context);
    final screen = Responsive.of(context);
    final isMobile = screen == ScreenSize.mobile;
    final isDesktop = screen == ScreenSize.desktop;
    final activePrimaryIdx = _selectedPrimaryIndex();

    return CosmicBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        drawer: isMobile ? _buildDrawer(context) : null,
        appBar: (isMobile && !_usesCustomMobileTopBar())
            ? PreferredSize(
                preferredSize: const Size.fromHeight(64),
                child: Builder(
                  builder: (innerCtx) => Container(
                    decoration: BoxDecoration(
                      color: t.surface,
                      border: Border(
                        bottom: BorderSide(color: t.outlineVariant),
                      ),
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => Scaffold.of(innerCtx).openDrawer(),
                              child: const Padding(
                                padding: EdgeInsets.all(2),
                                child: AstromettLogo(size: 32),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _mobileTitleForPath(),
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall,
                              ),
                            ),
                            EditorialNotificationBellButton(
                              tokens: t,
                              unreadCountOverride: unreadNotifications,
                              size: 36,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : null,
        body: Row(
          children: [
            if (!isMobile) _buildSidebar(context, extended: isDesktop),
            Expanded(
              child: SafeArea(top: !isMobile, bottom: false, child: child),
            ),
          ],
        ),
        bottomNavigationBar: isMobile
            ? Container(
                height: 64 + MediaQuery.paddingOf(context).bottom,
                decoration: BoxDecoration(
                  color: c.surface.withValues(alpha: 0.96),
                  border: Border(top: BorderSide(color: c.borderSubtle)),
                ),
                padding: EdgeInsets.only(
                  left: 4,
                  right: 4,
                  bottom: MediaQuery.paddingOf(context).bottom,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    for (var i = 0; i < _primaryDestinations.length; i++)
                      Expanded(
                        child: Center(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                            onTap: () =>
                                context.go(_primaryDestinations[i].path),
                            child: Container(
                              constraints: const BoxConstraints(
                                minWidth: 44,
                                minHeight: 44,
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: activePrimaryIdx == i ? 8 : 4,
                                vertical: 4,
                              ),
                              decoration: activePrimaryIdx == i
                                  ? BoxDecoration(
                                      color: c.cardElevated,
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusPill,
                                      ),
                                    )
                                  : null,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Icon(
                                        activePrimaryIdx == i
                                            ? _primaryDestinations[i]
                                                  .selectedIcon
                                            : _primaryDestinations[i].icon,
                                        size: 20,
                                        color: activePrimaryIdx == i
                                            ? c.brandPrimary
                                            : c.textSecondary,
                                      ),
                                      if (_primaryDestinations[i].path ==
                                              RoutePaths.chats &&
                                          unreadChats > 0)
                                        Positioned(
                                          top: -2,
                                          right: -4,
                                          child: Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: c.brandPrimary,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _primaryDestinations[i].label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: activePrimaryIdx == i
                                          ? c.brandPrimary
                                          : c.textSecondary,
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
              )
            : null,
      ),
    );
  }

  Widget _buildSidebar(BuildContext context, {required bool extended}) {
    final c = context.astroColors;

    return Material(
      color: c.surface,
      child: Container(
        width: extended ? 240 : 72,
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: c.borderSubtle)),
        ),
        padding: EdgeInsets.all(extended ? AppSpacing.md : 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                extended ? 8 : 0,
                4,
                extended ? 8 : 0,
                AppSpacing.md,
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                onTap: () => context.go(RoutePaths.home),
                child: Row(
                  mainAxisAlignment: extended
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.center,
                  children: [
                    const AstromettLogo(size: 36),
                    if (extended) ...[
                      const SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          AppConstants.appName,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final item in _primaryDestinations)
                    _buildSidebarItem(
                      context,
                      item,
                      extended: extended,
                      badgeCount: item.path == RoutePaths.chats
                          ? unreadChats
                          : 0,
                    ),
                  if (extended)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 16, 14, 6),
                      child: Text(
                        'Services',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Divider(color: c.borderSubtle),
                    ),
                  for (final item in _secondaryDestinations)
                    _buildSidebarItem(
                      context,
                      item,
                      extended: extended,
                      badgeCount: item.path == RoutePaths.notifications
                          ? unreadNotifications
                          : 0,
                    ),
                  if (isAdmin) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Divider(color: c.borderSubtle),
                    ),
                    _buildSidebarItem(
                      context,
                      const _NavDestinationItem(
                        label: 'Admin Console',
                        icon: Icons.admin_panel_settings_outlined,
                        selectedIcon: Icons.admin_panel_settings_rounded,
                        path: RoutePaths.admin,
                      ),
                      extended: extended,
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: c.borderSubtle)),
              ),
              child: extended
                  ? _buildSidebarUserCard(context)
                  : Column(
                      children: [
                        IconButton(
                          tooltip: 'Appearance & Theme',
                          onPressed: () => showThemeSelectorSheet(context),
                          icon: Icon(
                            context.isDarkMode
                                ? Icons.light_mode_outlined
                                : Icons.dark_mode_outlined,
                            size: 19,
                            color: c.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => context.go(RoutePaths.profile),
                          child: CosmicAvatar(
                            initials: userInitials,
                            radius: 18,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebarItem(
    BuildContext context,
    _NavDestinationItem item, {
    required bool extended,
    int badgeCount = 0,
  }) {
    final c = context.astroColors;
    final t = EditorialTokens.of(context);
    final active = _isSelected(item.path);

    final tile = Material(
      color: active ? t.primaryContainer : Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        onTap: () => context.go(item.path),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: extended ? 14 : 8,
            vertical: 9,
          ),
          child: Row(
            mainAxisAlignment: extended
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              Badge(
                isLabelVisible: !extended && badgeCount > 0,
                backgroundColor: t.primary,
                textColor: t.onPrimary,
                label: Text('$badgeCount'),
                child: Icon(
                  active ? item.selectedIcon : item.icon,
                  size: 20,
                  color: active ? t.primary : c.textSecondary,
                ),
              ),
              if (extended) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      color: active ? t.primary : c.textSecondary,
                    ),
                  ),
                ),
                if (badgeCount > 0)
                  Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    height: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: t.primary,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: t.labelSm(t.onPrimary, true),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: extended ? tile : Tooltip(message: item.label, child: tile),
    );
  }

  Widget _buildSidebarUserCard(BuildContext context) {
    final c = context.astroColors;
    final shortName = userName.length > 16 ? 'Demo User' : userName;

    return Container(
      decoration: BoxDecoration(
        color: c.scaffoldBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              onTap: () => context.go(RoutePaths.profile),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 9,
                ),
                child: Row(
                  children: [
                    CosmicAvatar(initials: userInitials, radius: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            shortName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: c.cardElevated,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusTag,
                              ),
                            ),
                            child: Text(
                              zodiacSign,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: c.brandPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Appearance & Theme',
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.all(6),
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            onPressed: () => showThemeSelectorSheet(context),
            icon: Icon(
              context.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              size: 16,
              color: c.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final c = context.astroColors;
    final drawerItems = [
      ..._secondaryDestinations,
      if (isAdmin)
        const _NavDestinationItem(
          label: 'Admin Console',
          icon: Icons.admin_panel_settings_outlined,
          selectedIcon: Icons.admin_panel_settings_rounded,
          path: RoutePaths.admin,
        ),
    ];

    return Drawer(
      backgroundColor: c.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  const AstromettLogo(size: 28),
                  const SizedBox(width: 10),
                  Text(
                    AppConstants.appName,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                'Services',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
            Expanded(
              child: ListView(
                children: drawerItems.map((item) {
                  final active = _isSelected(item.path);
                  return ListTile(
                    selected: active,
                    selectedTileColor: c.cardElevated,
                    leading: Icon(
                      active ? item.selectedIcon : item.icon,
                      color: active ? c.brandPrimary : c.textSecondary,
                    ),
                    title: Text(
                      item.label,
                      style: TextStyle(
                        color: active ? c.brandPrimary : c.textPrimary,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      context.go(item.path);
                    },
                  );
                }).toList(),
              ),
            ),
            const Divider(),
            ListTile(
              leading: Icon(
                context.isDarkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                color: c.brandPrimary,
              ),
              title: const Text('Appearance & Theme'),
              onTap: () {
                Navigator.of(context).pop();
                showThemeSelectorSheet(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
