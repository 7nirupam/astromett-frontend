import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/route_paths.dart';
import '../../core/utils/formatters.dart';
import 'cosmic_bottom_sheet.dart';
import '../../core/utils/responsive.dart';
import '../../features/authentication/providers/auth_provider.dart';
import '../../features/notifications/models/app_notification.dart';
import '../../features/notifications/providers/notifications_provider.dart';
import '../../features/profile/providers/profile_photos_provider.dart';
import '../../features/rewards/providers/rewards_provider.dart';
import '../../features/shop/providers/shop_provider.dart';
import '../../features/wallet/providers/wallet_provider.dart';
import '../../services/demo_profile_fixture.dart';
import 'astromett_logo.dart';
import 'editorial_tokens.dart';

/// Shared Stitch utility action strip (Tokens pill, Wallet INR pill, Shopping
/// Bag + count badge, User Avatar Account menu, and interactive Notification Bell
/// popover) styled cleanly from the Astromett Home visual language.
class EditorialTopUtilityStrip extends ConsumerWidget {
  const EditorialTopUtilityStrip({
    super.key,
    required this.tokens,
    this.showTokens = true,
    this.showWallet = true,
    this.showCart = true,
    this.showAvatar = true,
    this.showNotifications = true,
    this.rewardPointsOverride,
    this.cashBalanceOverride,
    this.cartCountOverride,
    this.unreadNotificationsOverride,
    this.userInitialsOverride,
    this.avatarBytesOverride,
    this.userNameOverride,
    this.userSignOverride,
    this.trailingActions = const [],
  });

  final EditorialTokens tokens;
  final bool showTokens;
  final bool showWallet;
  final bool showCart;
  final bool showAvatar;
  final bool showNotifications;
  final int? rewardPointsOverride;
  final double? cashBalanceOverride;
  final int? cartCountOverride;
  final int? unreadNotificationsOverride;
  final String? userInitialsOverride;
  final Uint8List? avatarBytesOverride;
  final String? userNameOverride;
  final String? userSignOverride;
  final List<Widget> trailingActions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final user = auth.currentUser ?? DemoProfileFixture.demoUser;
    ref.watch(profilePhotosProvider);
    final primaryPhoto = ref.read(profilePhotosProvider.notifier).primaryPhoto;
    final wallet = ref.watch(walletProvider);
    final shop = ref.watch(shopProvider);
    final rewards = ref.watch(rewardsProvider);
    final notifications = ref.watch(notificationsProvider);

    final rewardPoints = rewardPointsOverride ?? rewards.points;
    final cashBalance = cashBalanceOverride ?? wallet.cashBalance;
    final cartCount = cartCountOverride ?? shop.cartCount;
    final unreadNotifications =
        unreadNotificationsOverride ?? notifications.unreadCount;
    final userInitials = userInitialsOverride ?? user.initials;
    final avatarBytes = avatarBytesOverride ?? primaryPhoto?.bytes;
    final userName = userNameOverride ?? user.fullName;
    final userSign = userSignOverride ??
        ((user.birthDetails.rashi?.trim().isNotEmpty ?? false)
            ? user.birthDetails.rashi!.trim()
            : user.zodiacSign);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.end,
      children: [
        if (showTokens)
          _RewardTokenPill(tokens: tokens, rewardPoints: rewardPoints),
        if (showWallet)
          _WalletBalancePill(tokens: tokens, cashBalance: cashBalance),
        if (showCart)
          _ShoppingCartButton(tokens: tokens, cartCount: cartCount),
        if (showAvatar)
          _AccountAvatarMenuButton(
            tokens: tokens,
            userInitials: userInitials,
            avatarBytes: avatarBytes,
            userName: userName,
            userSign: userSign,
            onLogout: () {
              ref.read(authProvider.notifier).logout();
              context.go(RoutePaths.login);
            },
          ),
        if (showNotifications)
          EditorialNotificationBellButton(
            tokens: tokens,
            unreadCountOverride: unreadNotifications,
          ),
        ...trailingActions,
      ],
    );
  }
}

class _RewardTokenPill extends StatelessWidget {
  const _RewardTokenPill({required this.tokens, required this.rewardPoints});

  final EditorialTokens tokens;
  final int rewardPoints;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tokens.rewardTokenContainer,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(RoutePaths.rewards),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.stars_rounded,
                size: 16,
                color: tokens.onRewardTokenContainer,
              ),
              const SizedBox(width: 6),
              Text(
                '$rewardPoints Tokens',
                style: tokens.labelMd(tokens.onRewardTokenContainer, true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WalletBalancePill extends StatelessWidget {
  const _WalletBalancePill({required this.tokens, required this.cashBalance});

  final EditorialTokens tokens;
  final double cashBalance;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tokens.surface,
      shape: StadiumBorder(side: BorderSide(color: tokens.outlineVariant)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(RoutePaths.wallet),
        hoverColor: tokens.softSurface,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 16,
                color: tokens.primary,
              ),
              const SizedBox(width: 4),
              Text(
                Formatters.currencyInr(cashBalance),
                style: tokens.labelMd(tokens.primary, true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShoppingCartButton extends StatelessWidget {
  const _ShoppingCartButton({required this.tokens, required this.cartCount});

  final EditorialTokens tokens;
  final int cartCount;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: tokens.surface,
          shape: CircleBorder(side: BorderSide(color: tokens.outlineVariant)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.go(RoutePaths.cart),
            hoverColor: tokens.softSurface,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 34,
              height: 34,
              child: Tooltip(
                message: 'Shopping cart',
                child: Icon(
                  Icons.shopping_bag_outlined,
                  size: 18,
                  color: tokens.onSurface,
                ),
              ),
            ),
          ),
        ),
        if (cartCount > 0)
          Positioned(
            top: -3,
            right: -3,
            child: IgnorePointer(
              child: Container(
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: tokens.primary,
                  shape: cartCount < 10 ? BoxShape.circle : BoxShape.rectangle,
                  borderRadius: cartCount < 10
                      ? null
                      : BorderRadius.circular(999),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$cartCount',
                  style: tokens.labelSm(tokens.onPrimary, true),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AccountAvatarMenuButton extends StatelessWidget {
  const _AccountAvatarMenuButton({
    required this.tokens,
    required this.userInitials,
    required this.userName,
    required this.userSign,
    required this.onLogout,
    this.avatarBytes,
  });

  final EditorialTokens tokens;
  final String userInitials;
  final Uint8List? avatarBytes;
  final String userName;
  final String userSign;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Profile and account menu',
      offset: const Offset(0, 42),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: tokens.outlineVariant),
      ),
      color: tokens.surface,
      elevation: 4,
      onSelected: (value) {
        switch (value) {
          case 'profile':
            context.go(RoutePaths.profile);
          case 'birth':
            context.go(RoutePaths.editProfile);
          case 'privacy':
            context.go(RoutePaths.privacySettings);
          case 'notifications':
            context.go(RoutePaths.notificationPreferences);
          case 'theme':
            showThemeSelectorSheet(context);
          case 'security':
            context.go(RoutePaths.accountSettings);
          case 'logout':
            onLogout();
        }
      },
      itemBuilder: (ctx) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                userName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tokens.titleMd(tokens.onSurface),
              ),
              const SizedBox(height: 2),
              Text(
                userSign,
                style: tokens.bodySm(tokens.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'profile',
          child: Text('My Profile', style: tokens.bodyMd(tokens.onSurface)),
        ),
        PopupMenuItem(
          value: 'birth',
          child: Text('Birth Details', style: tokens.bodyMd(tokens.onSurface)),
        ),
        PopupMenuItem(
          value: 'privacy',
          child: Text('Privacy Settings', style: tokens.bodyMd(tokens.onSurface)),
        ),
        PopupMenuItem(
          value: 'notifications',
          child: Text(
            'Notification Preferences',
            style: tokens.bodyMd(tokens.onSurface),
          ),
        ),
        PopupMenuItem(
          value: 'theme',
          child: Text(
            'Appearance & Theme',
            style: tokens.bodyMd(tokens.onSurface),
          ),
        ),
        PopupMenuItem(
          value: 'security',
          child: Text(
            'Account & Security',
            style: tokens.bodyMd(tokens.onSurface),
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'logout',
          child: Text('Log out', style: tokens.bodyMd(tokens.error)),
        ),
      ],
      child: Material(
        color: tokens.surfaceContainer,
        shape: CircleBorder(side: BorderSide(color: tokens.outlineVariant)),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: 34,
          height: 34,
          child: avatarBytes != null
              ? Image.memory(
                  avatarBytes!,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                )
              : Center(
                  child: Text(
                    userInitials,
                    style: tokens.labelMd(tokens.primary),
                  ),
                ),
        ),
      ),
    );
  }
}

/// Interactive Notification Bell button with unread badge dot and clean
/// Editorial dropdown/sheet panel connected to `notificationsProvider`.
class EditorialNotificationBellButton extends ConsumerWidget {
  const EditorialNotificationBellButton({
    super.key,
    required this.tokens,
    this.unreadCountOverride,
    this.size = 36,
  });

  final EditorialTokens tokens;
  final int? unreadCountOverride;
  final double size;

  void _openNotificationsPanel(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    if (isMobile) {
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (sheetCtx) => SafeArea(
          child: Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.72,
            ),
            child: _NotificationPanelCard(
              tokens: EditorialTokens.of(sheetCtx),
              onClose: () => Navigator.of(sheetCtx).pop(),
              onNavigate: (route) {
                Navigator.of(sheetCtx).pop();
                context.go(route);
              },
            ),
          ),
        ),
      );
      return;
    }

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close notifications',
      barrierColor: Colors.black.withValues(alpha: 0.16),
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (dialogCtx, _, _) {
        return SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 72, 24, 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 420,
                  maxHeight: 460,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: _NotificationPanelCard(
                    tokens: EditorialTokens.of(dialogCtx),
                    onClose: () => Navigator.of(dialogCtx).pop(),
                    onNavigate: (route) {
                      Navigator.of(dialogCtx).pop();
                      context.go(route);
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, anim, _, child) {
        final fade = CurvedAnimation(parent: anim, curve: Curves.easeOut);
        return FadeTransition(opacity: fade, child: child);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifState = ref.watch(notificationsProvider);
    final unread = unreadCountOverride ?? notifState.unreadCount;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: tokens.surface,
          shape: CircleBorder(side: BorderSide(color: tokens.outlineVariant)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _openNotificationsPanel(context),
            hoverColor: tokens.softSurface,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: size,
              height: size,
              child: Tooltip(
                message: 'Notifications',
                child: Icon(
                  Icons.notifications_none_rounded,
                  size: 18,
                  color: tokens.onSurface,
                ),
              ),
            ),
          ),
        ),
        if (unread > 0)
          Positioned(
            top: 6,
            right: 6,
            child: IgnorePointer(
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: tokens.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _NotificationPanelCard extends ConsumerWidget {
  const _NotificationPanelCard({
    required this.tokens,
    required this.onClose,
    required this.onNavigate,
  });

  final EditorialTokens tokens;
  final VoidCallback onClose;
  final ValueChanged<String> onNavigate;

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationsProvider);
    final recent = state.items.take(6).toList();

    return EditorialSurfaceCard(
      tokens: tokens,
      radius: 20,
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 10, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Notifications',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.headlineSm(),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close notifications',
                      onPressed: onClose,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: tokens.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (state.unreadCount > 0) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.primaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${state.unreadCount} new',
                          style: tokens.labelSm(tokens.primary, true),
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => ref
                            .read(notificationsProvider.notifier)
                            .markAllRead(),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Mark all read',
                          style: tokens.labelMd(tokens.secondary),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Divider(height: 1, color: tokens.outlineVariant),
          if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 20,
                ),
                decoration: BoxDecoration(
                  color: tokens.softSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: tokens.outlineVariant),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.notifications_none_rounded,
                      size: 26,
                      color: tokens.secondary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "You're all caught up.",
                      style: tokens.titleMd(tokens.onSurface),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Match updates, messages, and consultation alerts will appear here.',
                      textAlign: TextAlign.center,
                      style: tokens.bodySm(tokens.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 6),
                itemCount: recent.length,
                separatorBuilder: (_, _) =>
                    Divider(height: 1, color: tokens.outlineVariant),
                itemBuilder: (ctx, i) {
                  final n = recent[i];
                  return InkWell(
                    onTap: () {
                      ref.read(notificationsProvider.notifier).markAsRead(n.id);
                      onNavigate(
                        n.targetRoute.isNotEmpty
                            ? n.targetRoute
                            : RoutePaths.notifications,
                      );
                    },
                    child: Container(
                      color: n.isRead
                          ? Colors.transparent
                          : tokens.primaryContainer.withValues(alpha: 0.28),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 11,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: tokens.softSurface,
                              shape: BoxShape.circle,
                              border: Border.all(color: tokens.outlineVariant),
                            ),
                            child: Icon(
                              _iconFor(n.category),
                              size: 17,
                              color: tokens.secondary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        n.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: tokens.labelLg(tokens.onSurface),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      Formatters.relativeTime(n.createdAt),
                                      style: tokens.labelSm(
                                        tokens.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  n.body,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: tokens.bodySm(tokens.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          if (!n.isRead) ...[
                            const SizedBox(width: 8),
                            Container(
                              width: 7,
                              height: 7,
                              margin: const EdgeInsets.only(top: 5),
                              decoration: BoxDecoration(
                                color: tokens.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          Divider(height: 1, color: tokens.outlineVariant),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: TextButton(
              onPressed: () => onNavigate(RoutePaths.notifications),
              style: TextButton.styleFrom(
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              child: Text(
                'View all notifications',
                style: tokens.labelMd(tokens.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sticky Stitch Top App Bar for mobile viewports (`< 600px`).
/// Frames the black-background Astromett brand mark cleanly in a 32x32 circle
/// (`rounded-full overflow-hidden`) paired with shared Wallet/Cart/Avatar/Bell
/// utilities.
class EditorialBrandTopBar extends StatelessWidget {
  const EditorialBrandTopBar({
    super.key,
    required this.tokens,
    this.cashBalance,
    this.cartCount,
    this.userInitials,
    this.avatarBytes,
    this.showNotifications = true,
    this.onBrandTap,
  });

  final EditorialTokens tokens;
  final double? cashBalance;
  final int? cartCount;
  final String? userInitials;
  final Uint8List? avatarBytes;
  final bool showNotifications;
  final VoidCallback? onBrandTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: tokens.background,
        border: Border(bottom: BorderSide(color: tokens.outlineVariant)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap:
                        onBrandTap ??
                        () => Scaffold.maybeOf(context)?.openDrawer(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: tokens.logoCircleBg,
                              shape: BoxShape.circle,
                            ),
                            clipBehavior: Clip.antiAlias,
                            padding: const EdgeInsets.all(2),
                            child: Image.asset(
                              AstromettLogo.darkAssetPath,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                              semanticLabel: 'Astromett logo',
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              AppConstants.appName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tokens.headlineSm(tokens.primary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              EditorialTopUtilityStrip(
                tokens: tokens,
                showTokens: false,
                showNotifications: showNotifications,
                cashBalanceOverride: cashBalance,
                cartCountOverride: cartCount,
                userInitialsOverride: userInitials,
                avatarBytesOverride: avatarBytes,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
