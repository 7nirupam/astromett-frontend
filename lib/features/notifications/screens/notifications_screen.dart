import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/widgets/editorial_header.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../../shared/widgets/editorial_top_utility_bar.dart';
import '../../authentication/providers/auth_provider.dart';
import '../../profile/providers/profile_photos_provider.dart';
import '../../rewards/providers/rewards_provider.dart';
import '../../shop/providers/shop_provider.dart';
import '../../wallet/providers/wallet_provider.dart';
import '../../../services/demo_profile_fixture.dart';
import '../models/app_notification.dart';
import '../providers/notifications_provider.dart';

enum _NotifCategoryFilter {
  all('All'),
  matches('Matches'),
  chats('Chats'),
  bookings('Bookings'),
  walletRewards('Wallet and Rewards'),
  orders('Orders'),
  astrology('Astrology');

  const _NotifCategoryFilter(this.label);
  final String label;
}

/// Notifications center harmonized strictly with the Home screenshot
/// design language (`EditorialTokens`, `#FAF8FD` / `#14111D`, `#FFFFFF` cards,
/// `#33095D` primary purple accents & hairline `#E2DAE9` borders).
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _unreadOnly = false;
  _NotifCategoryFilter _categoryFilter = _NotifCategoryFilter.all;

  IconData _iconFor(NotificationCategory c) {
    return switch (c) {
      NotificationCategory.newFollower ||
      NotificationCategory.followRequest => Icons.person_add_alt_1_outlined,
      NotificationCategory.privateMessage => Icons.forum_outlined,
      NotificationCategory.matchAlert => Icons.auto_awesome_outlined,
      NotificationCategory.appointmentReminder => Icons.stars_outlined,
      NotificationCategory.paymentUpdate =>
        Icons.account_balance_wallet_outlined,
      NotificationCategory.orderUpdate => Icons.local_shipping_outlined,
      NotificationCategory.rewardUpdate => Icons.workspace_premium_outlined,
      NotificationCategory.announcement => Icons.campaign_outlined,
    };
  }

  bool _matchesCategory(AppNotification n) {
    return switch (_categoryFilter) {
      _NotifCategoryFilter.all => true,
      _NotifCategoryFilter.matches =>
        n.category == NotificationCategory.matchAlert ||
            n.category == NotificationCategory.newFollower ||
            n.category == NotificationCategory.followRequest,
      _NotifCategoryFilter.chats =>
        n.category == NotificationCategory.privateMessage,
      _NotifCategoryFilter.bookings =>
        n.category == NotificationCategory.appointmentReminder,
      _NotifCategoryFilter.walletRewards =>
        n.category == NotificationCategory.paymentUpdate ||
            n.category == NotificationCategory.rewardUpdate,
      _NotifCategoryFilter.orders =>
        n.category == NotificationCategory.orderUpdate,
      _NotifCategoryFilter.astrology =>
        n.category == NotificationCategory.announcement,
    };
  }

  String _sectionLabel(DateTime createdAt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(createdAt.year, createdAt.month, createdAt.day);
    final diff = today.difference(target).inDays;
    if (diff <= 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return 'Earlier';
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final screen = Responsive.of(context);
    final isMobile = screen == ScreenSize.mobile;
    final isDesktop = screen == ScreenSize.desktop;

    final notifState = ref.watch(notificationsProvider);
    final items = notifState.items;
    final filtered = items
        .where((n) => (!_unreadOnly || !n.isRead) && _matchesCategory(n))
        .toList();

    final auth = ref.watch(authProvider);
    final user = auth.currentUser ?? DemoProfileFixture.demoUser;
    ref.watch(profilePhotosProvider);
    final primaryPhoto = ref.read(profilePhotosProvider.notifier).primaryPhoto;
    final wallet = ref.watch(walletProvider);
    final shop = ref.watch(shopProvider);
    final rewards = ref.watch(rewardsProvider);

    final horizontalPad = isMobile ? 16.0 : (isDesktop ? 32.0 : 24.0);
    final verticalPad = isMobile ? 20.0 : 24.0;

    final actionControls = Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (items.isNotEmpty)
          OutlinedButton.icon(
            onPressed: notifState.unreadCount > 0
                ? () => ref.read(notificationsProvider.notifier).markAllRead()
                : null,
            style: OutlinedButton.styleFrom(
              backgroundColor: t.surface,
              foregroundColor: t.primary,
              side: BorderSide(color: t.outlineVariant),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            icon: const Icon(Icons.done_all_rounded, size: 16),
            label: const Text('Mark all as read'),
          ),
        OutlinedButton.icon(
          onPressed: () => context.push(RoutePaths.notificationPreferences),
          style: OutlinedButton.styleFrom(
            backgroundColor: t.surface,
            foregroundColor: t.onSurface,
            side: BorderSide(color: t.outlineVariant),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
          icon: const Icon(Icons.tune_rounded, size: 16),
          label: const Text('Preferences'),
        ),
      ],
    );

    final bodyContent = SingleChildScrollView(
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
              if (isMobile) ...[
                Text('Notifications', style: t.headlineLg(t.onSurface)),
                const SizedBox(height: 4),
                Text(
                  'Matches, chats, bookings, wallet and rewards',
                  style: t.bodySm(t.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                actionControls,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            notifState.unreadCount > 0
                                ? '${notifState.unreadCount} unread update${notifState.unreadCount == 1 ? '' : 's'}'
                                : 'Activity inbox',
                            style: t.bodySm(t.onSurfaceVariant),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Notifications',
                            style: t.headlineLg(t.onSurface),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Matches, chats, bookings, wallet and rewards',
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
                      unreadNotificationsOverride: notifState.unreadCount,
                      userInitialsOverride: user.initials,
                      avatarBytesOverride: primaryPhoto?.bytes,
                      userNameOverride: user.fullName,
                    ),
                  ],
                ),
              if (!isMobile) ...[
                const SizedBox(height: 14),
                actionControls,
              ],
              const SizedBox(height: 20),
              if (items.isEmpty)
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 540),
                    child: EditorialSurfaceCard(
                      tokens: t,
                      radius: 24,
                      backgroundColor: t.softSurface,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 34,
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
                              Icons.notifications_none_rounded,
                              size: 24,
                              color: t.secondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            "You're all caught up.",
                            textAlign: TextAlign.center,
                            style: t.headlineSm(t.onSurface),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'New matches, messages and updates will appear here.',
                            textAlign: TextAlign.center,
                            style: t.bodyMd(t.onSurfaceVariant),
                          ),
                          const SizedBox(height: 18),
                          ElevatedButton(
                            onPressed: () => context.go(RoutePaths.discover),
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
                              'Explore matches',
                              style: t.labelLg(t.onPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _FilterPill(
                      tokens: t,
                      label: 'All',
                      selected: !_unreadOnly,
                      onTap: () => setState(() => _unreadOnly = false),
                    ),
                    _FilterPill(
                      tokens: t,
                      label: 'Unread',
                      selected: _unreadOnly,
                      onTap: () => setState(() => _unreadOnly = true),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _NotifCategoryFilter.values.map((f) {
                      final selected = _categoryFilter == f;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _FilterPill(
                          tokens: t,
                          label: f.label,
                          selected: selected,
                          subtle: true,
                          onTap: () => setState(() => _categoryFilter = f),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 18),
                if (filtered.isEmpty)
                  EditorialSurfaceCard(
                    tokens: t,
                    radius: 24,
                    backgroundColor: t.softSurface,
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.notifications_none_rounded,
                          size: 28,
                          color: t.secondary,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No matching notifications',
                          style: t.headlineSm(t.onSurface),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Try clearing or switching your active filter.',
                          style: t.bodyMd(t.onSurfaceVariant),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => setState(() {
                            _unreadOnly = false;
                            _categoryFilter = _NotifCategoryFilter.all;
                          }),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: t.primary,
                            foregroundColor: t.onPrimary,
                            shape: const StadiumBorder(),
                            elevation: 0,
                          ),
                          child: const Text('Show all'),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var index = 0; index < filtered.length; index++) ...[
                        if (index == 0 ||
                            _sectionLabel(filtered[index].createdAt) !=
                                _sectionLabel(filtered[index - 1].createdAt))
                          Padding(
                            padding: EdgeInsets.only(
                              top: index == 0 ? 0 : 12,
                              bottom: 8,
                            ),
                            child: Text(
                              _sectionLabel(filtered[index].createdAt),
                              style: t.labelLg(t.onSurfaceVariant),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: EditorialSurfaceCard(
                            tokens: t,
                            radius: 20,
                            backgroundColor: !filtered[index].isRead
                                ? t.primaryContainer.withValues(alpha: 0.42)
                                : t.surface,
                            borderColor: !filtered[index].isRead
                                ? t.secondary.withValues(alpha: 0.45)
                                : t.outlineVariant,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            onTap: () {
                              final n = filtered[index];
                              ref
                                  .read(notificationsProvider.notifier)
                                  .markAsRead(n.id);
                              if (n.targetRoute.isNotEmpty) {
                                context.go(n.targetRoute);
                              }
                            },
                            child: Row(
                              children: [
                                if (!filtered[index].isRead) ...[
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: t.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                ],
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: !filtered[index].isRead
                                        ? t.primaryContainer
                                        : t.softSurface,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: t.outlineVariant,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    _iconFor(filtered[index].category),
                                    size: 18,
                                    color: !filtered[index].isRead
                                        ? t.primary
                                        : t.secondary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        filtered[index].title,
                                        style: t.titleMd(t.onSurface),
                                      ),
                                      if (filtered[index].body.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          filtered[index].body,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: t.bodySm(t.onSurfaceVariant),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  Formatters.relativeTime(
                                    filtered[index].createdAt,
                                  ),
                                  style: t.labelSm(t.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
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
                Expanded(child: bodyContent),
              ],
            )
          : bodyContent,
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.tokens,
    required this.label,
    required this.selected,
    required this.onTap,
    this.subtle = false,
  });

  final EditorialTokens tokens;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? (subtle ? tokens.primaryContainer : tokens.primary)
        : tokens.surface;
    final fg = selected
        ? (subtle ? tokens.primary : tokens.onPrimary)
        : tokens.onSurfaceVariant;

    return Material(
      color: bg,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? tokens.primary : tokens.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        hoverColor: tokens.softSurface,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Text(label, style: tokens.labelMd(fg)),
        ),
      ),
    );
  }
}

class NotificationPreferencesScreen extends ConsumerWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = EditorialTokens.of(context);
    final prefs = ref.watch(notificationsProvider).preferences;
    final notifier = ref.read(notificationsProvider.notifier);

    void goBack() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(RoutePaths.notifications);
      }
    }

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: 'Back to Notifications',
            onBack: goBack,
            title: 'Notification Preferences',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Manage match alerts, private messages, consultations, and rewards',
                        style: t.bodyMd(t.onSurfaceVariant),
                      ),
                      const SizedBox(height: 16),
                      EditorialSurfaceCard(
                        tokens: t,
                        radius: 24,
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            SwitchListTile(
                              value: prefs.followers,
                              activeThumbColor: t.primary,
                              title: Text(
                                'New followers & follow requests',
                                style: t.bodyLg(t.onSurface),
                              ),
                              onChanged: (v) => notifier.updatePreferences(
                                prefs.copyWith(followers: v),
                              ),
                            ),
                            Divider(height: 1, color: t.outlineVariant),
                            SwitchListTile(
                              value: prefs.privateMessages,
                              activeThumbColor: t.primary,
                              title: Text(
                                'Private messages & requests',
                                style: t.bodyLg(t.onSurface),
                              ),
                              onChanged: (v) => notifier.updatePreferences(
                                prefs.copyWith(privateMessages: v),
                              ),
                            ),
                            Divider(height: 1, color: t.outlineVariant),
                            SwitchListTile(
                              value: prefs.matchesAndAstrology,
                              activeThumbColor: t.primary,
                              title: Text(
                                'Matches & cosmic insights',
                                style: t.bodyLg(t.onSurface),
                              ),
                              onChanged: (v) => notifier.updatePreferences(
                                prefs.copyWith(matchesAndAstrology: v),
                              ),
                            ),
                            Divider(height: 1, color: t.outlineVariant),
                            SwitchListTile(
                              value: prefs.appointments,
                              activeThumbColor: t.primary,
                              title: Text(
                                'Astrologer appointment reminders',
                                style: t.bodyLg(t.onSurface),
                              ),
                              onChanged: (v) => notifier.updatePreferences(
                                prefs.copyWith(appointments: v),
                              ),
                            ),
                            Divider(height: 1, color: t.outlineVariant),
                            SwitchListTile(
                              value: prefs.paymentsAndOrders,
                              activeThumbColor: t.primary,
                              title: Text(
                                'Wallet payments, refunds & orders',
                                style: t.bodyLg(t.onSurface),
                              ),
                              onChanged: (v) => notifier.updatePreferences(
                                prefs.copyWith(paymentsAndOrders: v),
                              ),
                            ),
                            Divider(height: 1, color: t.outlineVariant),
                            SwitchListTile(
                              value: prefs.rewardsAndAnnouncements,
                              activeThumbColor: t.primary,
                              title: Text(
                                'Rewards & app announcements',
                                style: t.bodyLg(t.onSurface),
                              ),
                              onChanged: (v) => notifier.updatePreferences(
                                prefs.copyWith(rewardsAndAnnouncements: v),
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
          ),
        ],
      ),
    );
  }
}
