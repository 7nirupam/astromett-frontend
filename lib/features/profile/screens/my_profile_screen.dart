import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/responsive.dart';
import '../../../models/user_profile.dart';
import '../../../services/demo_profile_fixture.dart';
import '../../../shared/widgets/editorial_header.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../authentication/providers/auth_provider.dart';
import '../../celestial_pass/widgets/celestial_pass_sheet.dart';
import '../../follow/providers/follow_provider.dart';
import '../../notifications/providers/notifications_provider.dart';
import '../../rewards/providers/rewards_provider.dart';
import '../../shop/providers/shop_provider.dart';
import '../../wallet/providers/wallet_provider.dart';
import '../providers/profile_photos_provider.dart';
import '../widgets/profile_identity_card.dart';
import '../widgets/profile_inline_panels.dart';
import '../widgets/profile_quick_preferences_card.dart';
import '../widgets/profile_shortcuts_card.dart';

int _computeProfileCompletion(UserProfile user) {
  final checks = [
    user.fullName.trim().isNotEmpty,
    user.profession.trim().isNotEmpty,
    user.education.trim().isNotEmpty,
    user.city.trim().isNotEmpty,
    user.bio.trim().isNotEmpty,
    user.interests.isNotEmpty,
    user.zodiacSign.trim().isNotEmpty,
    user.nakshatra.trim().isNotEmpty,
    user.birthDetails.timeOfBirth.trim().isNotEmpty,
    user.birthDetails.placeOfBirth.trim().isNotEmpty,
  ];
  final filled = checks.where((c) => c).length;
  return ((filled / checks.length) * 100).round().clamp(10, 100);
}

/// Main Profile & Settings view matching `astromett_profile_settings.html`
/// across Light/Dark themes and Mobile/Tablet/Desktop layouts while preserving
/// every route, privacy preference, and desktop master-detail panel.
class MyProfileScreen extends ConsumerStatefulWidget {
  const MyProfileScreen({super.key});

  @override
  ConsumerState<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends ConsumerState<MyProfileScreen> {
  // 0=Edit Profile, 1=Birth Details, 2=Partner Preferences, 3=Follow Requests
  int _desktopTab = 0;

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final auth = ref.watch(authProvider);
    final user = auth.currentUser ?? DemoProfileFixture.demoUser;
    final follow = ref.watch(followProvider);
    final rewards = ref.watch(rewardsProvider);
    final wallet = ref.watch(walletProvider);
    final shop = ref.watch(shopProvider);
    final notifState = ref.watch(notificationsProvider);
    final photos = ref.watch(profilePhotosProvider);
    final primaryPhoto = photos.isEmpty
        ? null
        : photos.firstWhere((p) => p.isPrimary, orElse: () => photos.first);

    final isMobile = Responsive.isMobile(context);
    final isDesktop = Responsive.isDesktop(context);
    final completionPct = _computeProfileCompletion(user);

    final identityCard = ProfileIdentityCard(
      tokens: t,
      user: user,
      completionPct: completionPct,
      followersCount: follow.followerIds.length,
      followingCount: follow.followingIds.length,
      primaryPhotoBytes: primaryPhoto?.bytes,
      showMetrics: !isMobile,
      onEditTap: isMobile
          ? null
          : () => setState(() => _desktopTab = 0),
      onCelestialPassTap: () => showCelestialPassSheet(context),
      onFollowersTap: () => context.push(RoutePaths.followers),
      onFollowingTap: () => context.push(RoutePaths.following),
    );

    final shortcutsCard = ProfileShortcutsCard(
      tokens: t,
      cashBalance: wallet.cashBalance,
      rewardPoints: rewards.points,
      ordersCount: shop.orders.length,
      onWalletTap: () => context.go(RoutePaths.wallet),
      onRewardsTap: () => context.push(RoutePaths.rewards),
      onOrdersTap: () => context.go(RoutePaths.orders),
    );

    final quickPreferencesCard = ProfileQuickPreferencesCard(
      tokens: t,
      dailyHoroscopeAlerts: notifState.preferences.matchesAndAstrology,
      hideExactBirthTime: !user.showBirthTimeToFollowers,
      onDailyHoroscopeChanged: (enabled) => ref
          .read(notificationsProvider.notifier)
          .updatePreferences(
            notifState.preferences.copyWith(matchesAndAstrology: enabled),
          ),
      onHideBirthTimeChanged: (hidden) => ref
          .read(authProvider.notifier)
          .updateCurrentUser(
            user.copyWith(showBirthTimeToFollowers: !hidden),
          ),
    );

    final settingsMenuItems = <ProfileSettingsMenuItem>[
      ProfileSettingsMenuItem(
        title: 'Partner Preferences',
        subtitle: user.marriageIntent,
        onTap: () {
          if (!isMobile) {
            setState(() => _desktopTab = 2);
          } else {
            context.push(RoutePaths.editProfile);
          }
        },
      ),
      ProfileSettingsMenuItem(
        title: 'Follow Requests',
        subtitle: '${follow.incomingRequestIds.length} pending',
        onTap: () {
          if (!isMobile) {
            setState(() => _desktopTab = 3);
          } else {
            context.push(RoutePaths.followRequests);
          }
        },
      ),
      ProfileSettingsMenuItem(
        title: 'Privacy and Blocked Users',
        subtitle:
            '${follow.blockedIds.length} blocked · Birth time & visibility controls',
        onTap: () => context.push(RoutePaths.privacySettings),
      ),
      ProfileSettingsMenuItem(
        title: 'Notification Preferences',
        subtitle: 'Manage match, message, astrology & order alerts',
        onTap: () => context.push(RoutePaths.notificationPreferences),
      ),
      ProfileSettingsMenuItem(
        title: 'Account Settings',
        subtitle: 'Security, active sessions & account deletion',
        onTap: () => context.push(RoutePaths.accountSettings),
      ),
      if (auth.isAdmin)
        ProfileSettingsMenuItem(
          title: 'Admin Dashboard',
          subtitle: 'Moderation, verification & analytics',
          onTap: () => context.go(RoutePaths.admin),
        ),
    ];

    final settingsMenuCard = ProfileSettingsMenuCard(
      tokens: t,
      items: settingsMenuItems,
    );

    final signOutButton = ProfileSignOutButton(
      tokens: t,
      onPressed: () => ref.read(authProvider.notifier).logout(),
    );

    if (isMobile) {
      const services = [
        ('AI Assistant', RoutePaths.aiAssistant),
        ('Astrologers', RoutePaths.astrologers),
        ('Astro Shop', RoutePaths.shop),
        ('Wallet', RoutePaths.wallet),
        ('Rewards', RoutePaths.rewards),
        ('Notifications', RoutePaths.notifications),
      ];

      return ColoredBox(
        color: t.background,
        child: Column(
          children: [
            EditorialContextualHeader(
              tokens: t,
              backTooltip: 'Back to Home',
              onBack: () => context.go(RoutePaths.home),
              title: 'Profile & Settings',
              trailing: TextButton(
                onPressed: () => context.push(RoutePaths.editProfile),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text('Edit', style: t.labelLg(t.secondary)),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    identityCard,
                    const SizedBox(height: 16),
                    shortcutsCard,
                    const SizedBox(height: 16),
                    quickPreferencesCard,
                    const SizedBox(height: 16),
                    EditorialSurfaceCard(
                      tokens: t,
                      radius: 24,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Services', style: t.titleMd()),
                              InkWell(
                                onTap: () =>
                                    context.push(RoutePaths.editProfile),
                                borderRadius: BorderRadius.circular(999),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.edit_outlined,
                                        size: 14,
                                        color: t.primary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Edit profile',
                                        style: t.labelMd(t.primary),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 3.1,
                            children: [
                              for (final s in services)
                                EditorialSurfaceCard(
                                  tokens: t,
                                  radius: 14,
                                  hasShadow: false,
                                  backgroundColor: t.softSurface,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  onTap: () => context.go(s.$2),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      s.$1,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: t.labelLg(t.onSurface),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    settingsMenuCard,
                    const SizedBox(height: 20),
                    signOutButton,
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    const tabs = [
      'Edit Profile',
      'Birth Details',
      'Partner Preferences',
      'Follow Requests',
    ];

    final rightDetailColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EditorialSurfaceCard(
          tokens: t,
          radius: 16,
          hasShadow: false,
          padding: const EdgeInsets.all(6),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: List.generate(tabs.length, (i) {
              final selected = _desktopTab == i;
              return Material(
                color: selected ? t.primaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => setState(() => _desktopTab = i),
                  hoverColor: t.softSurface,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Text(
                      tabs[i],
                      style: t.labelMd(
                        selected ? t.primary : t.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 16),
        if (_desktopTab == 0)
          ProfileInlineEditPanel(tokens: t, user: user)
        else if (_desktopTab == 1)
          ProfileInlineBirthDetailsPanel(tokens: t, user: user)
        else if (_desktopTab == 2)
          ProfileInlinePartnerPreferencesPanel(tokens: t, user: user)
        else
          ProfileInlineFollowRequestsPanel(
            tokens: t,
            incomingIds: follow.incomingRequestIds,
          ),
      ],
    );

    return ColoredBox(
      color: t.background,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 32 : 24,
          vertical: 24,
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isDesktop ? 1120 : 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Profile & Settings', style: t.headlineLg()),
                          const SizedBox(height: 2),
                          Text(
                            'Manage your cosmic blueprint, privacy controls, and account shortcuts',
                            style: t.bodyMd(),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.push(RoutePaths.editProfile),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: t.primary,
                        backgroundColor: t.surface,
                        side: BorderSide(color: t.outlineVariant),
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(Icons.photo_library_outlined, size: 16),
                      label: const Text('Photos & Full Edit'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (!isDesktop) ...[
                  identityCard,
                  const SizedBox(height: 16),
                  shortcutsCard,
                  const SizedBox(height: 16),
                  quickPreferencesCard,
                  const SizedBox(height: 16),
                  settingsMenuCard,
                  const SizedBox(height: 20),
                  rightDetailColumn,
                  const SizedBox(height: 20),
                  signOutButton,
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            identityCard,
                            const SizedBox(height: 16),
                            shortcutsCard,
                            const SizedBox(height: 16),
                            quickPreferencesCard,
                            const SizedBox(height: 16),
                            settingsMenuCard,
                            const SizedBox(height: 16),
                            signOutButton,
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(flex: 7, child: rightDetailColumn),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
