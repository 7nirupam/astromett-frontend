import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/responsive.dart';
import '../../../models/app_enums.dart';
import '../../../models/user_profile.dart';
import '../../../services/demo_profile_fixture.dart';
import '../../../shared/widgets/editorial_header.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../authentication/providers/auth_provider.dart';
import '../../discover/providers/discover_provider.dart';
import '../../follow/providers/follow_provider.dart';
import '../../notifications/providers/notifications_provider.dart';
import '../../private_chat/providers/chat_provider.dart';
import '../widgets/profile_inline_panels.dart';

class PrivacySettingsScreen extends StatelessWidget {
  const PrivacySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _PrivacyAccountHubScreen(initialTab: 0);
  }
}

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _PrivacyAccountHubScreen(initialTab: 2);
  }
}

class _PrivacyAccountHubScreen extends ConsumerStatefulWidget {
  const _PrivacyAccountHubScreen({required this.initialTab});

  final int initialTab;

  @override
  ConsumerState<_PrivacyAccountHubScreen> createState() =>
      _PrivacyAccountHubScreenState();
}

class _PrivacyAccountHubScreenState
    extends ConsumerState<_PrivacyAccountHubScreen> {
  late int _activeTab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final auth = ref.watch(authProvider);
    final user = auth.currentUser ?? DemoProfileFixture.demoUser;
    final follow = ref.watch(followProvider);
    final chat = ref.watch(chatProvider);
    final notifState = ref.watch(notificationsProvider);
    final isWide = Responsive.of(context) != ScreenSize.mobile;

    const tabs = ['Privacy & Blocked', 'Notifications', 'Account & Security'];

    final tabSwitcher = EditorialSurfaceCard(
      tokens: t,
      radius: 16,
      hasShadow: false,
      padding: const EdgeInsets.all(6),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: List.generate(tabs.length, (i) {
          final selected = _activeTab == i;
          return Material(
            color: selected ? t.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => setState(() => _activeTab = i),
              hoverColor: t.softSurface,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: Text(
                  tabs[i],
                  style: t.labelMd(selected ? t.primary : t.onSurfaceVariant),
                ),
              ),
            ),
          );
        }),
      ),
    );

    return Scaffold(
      backgroundColor: t.background,
      body: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: 'Back to Profile',
            onBack: () => context.canPop()
                ? context.pop()
                : context.go(RoutePaths.profile),
            title: 'Privacy, Notifications & Account',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Control visibility, alerts, active sessions, and account security',
                              style: t.bodyMd(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Align(alignment: Alignment.centerLeft, child: tabSwitcher),
                      const SizedBox(height: 18),
                      if (_activeTab == 0)
                        _buildPrivacyTab(context, t, user, follow, chat, isWide)
                      else if (_activeTab == 1)
                        _buildNotificationsTab(context, t, notifState)
                      else
                        _buildAccountTab(
                          context,
                          t,
                          user,
                          auth.isVerified,
                          isWide,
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

  Widget _buildPrivacyTab(
    BuildContext context,
    EditorialTokens t,
    UserProfile user,
    dynamic follow,
    dynamic chat,
    bool isWide,
  ) {
    final blockedProfiles = ref
        .watch(discoverProfilesSourceProvider)
        .where((p) => (follow.blockedIds as Set<String>).contains(p.id))
        .toList();

    final followCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Who can follow me', style: t.titleMd()),
        const SizedBox(height: 8),
        _RadioCardOption(
          tokens: t,
          label: 'Everyone',
          selected: !user.isPrivateProfile,
          onTap: () => ref
              .read(authProvider.notifier)
              .updateCurrentUser(user.copyWith(isPrivateProfile: false)),
        ),
        const SizedBox(height: 8),
        _RadioCardOption(
          tokens: t,
          label: 'Approve requests',
          selected: user.isPrivateProfile,
          onTap: () => ref
              .read(authProvider.notifier)
              .updateCurrentUser(user.copyWith(isPrivateProfile: true)),
        ),
      ],
    );

    final msgCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Who can message me', style: t.titleMd()),
        const SizedBox(height: 8),
        _RadioCardOption(
          tokens: t,
          label: 'Everyone',
          selected: user.messagingPermission == MessagingPermission.everyone,
          onTap: () {
            ref
                .read(authProvider.notifier)
                .updateCurrentUser(
                  user.copyWith(
                    messagingPermission: MessagingPermission.everyone,
                  ),
                );
            ref
                .read(chatProvider.notifier)
                .updatePrivacySettings(
                  permission: MessagingPermission.everyone,
                );
          },
        ),
        const SizedBox(height: 8),
        _RadioCardOption(
          tokens: t,
          label: 'People I follow',
          selected:
              user.messagingPermission == MessagingPermission.followedUsers,
          onTap: () {
            ref
                .read(authProvider.notifier)
                .updateCurrentUser(
                  user.copyWith(
                    messagingPermission: MessagingPermission.followedUsers,
                  ),
                );
            ref
                .read(chatProvider.notifier)
                .updatePrivacySettings(
                  permission: MessagingPermission.followedUsers,
                );
          },
        ),
        const SizedBox(height: 8),
        _RadioCardOption(
          tokens: t,
          label: 'Approved requests only',
          selected:
              user.messagingPermission == MessagingPermission.approvedRequests,
          onTap: () {
            ref
                .read(authProvider.notifier)
                .updateCurrentUser(
                  user.copyWith(
                    messagingPermission: MessagingPermission.approvedRequests,
                  ),
                );
            ref
                .read(chatProvider.notifier)
                .updatePrivacySettings(
                  permission: MessagingPermission.approvedRequests,
                );
          },
        ),
        const SizedBox(height: 8),
        Text(
          'Following never gives someone permission to message you on its own.',
          style: t.bodySm(),
        ),
      ],
    );

    return EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Privacy and Blocked Users', style: t.headlineMd()),
          const SizedBox(height: 16),
          if (!isWide) ...[
            followCol,
            const SizedBox(height: 16),
            msgCol,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: followCol),
                const SizedBox(width: 20),
                Expanded(child: msgCol),
              ],
            ),
          const SizedBox(height: 20),
          Divider(color: t.outlineVariant),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final threeCol = constraints.maxWidth >= 680;
              final items = [
                _ToggleCardBox(
                  tokens: t,
                  label: 'Show online status',
                  value: user.showOnlineStatus,
                  onChanged: (v) {
                    ref
                        .read(authProvider.notifier)
                        .updateCurrentUser(user.copyWith(showOnlineStatus: v));
                    ref
                        .read(chatProvider.notifier)
                        .updatePrivacySettings(shareOnlineStatus: v);
                  },
                ),
                _ToggleCardBox(
                  tokens: t,
                  label: 'Read receipts',
                  value: chat.showReadReceipts as bool,
                  onChanged: (v) => ref
                      .read(chatProvider.notifier)
                      .updatePrivacySettings(showReadReceipts: v),
                ),
                InkWell(
                  onTap: () => ref
                      .read(authProvider.notifier)
                      .updateCurrentUser(
                        user.copyWith(
                          showBirthTimeToFollowers:
                              !user.showBirthTimeToFollowers,
                        ),
                      ),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: t.softSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: t.outlineVariant),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            'Birth time visibility',
                            style: t.bodyLg(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          user.showBirthTimeToFollowers
                              ? 'Mutual matches'
                              : 'Only me',
                          style: t.labelMd(t.primary),
                        ),
                      ],
                    ),
                  ),
                ),
              ];
              if (!threeCol) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      if (i > 0) const SizedBox(height: 8),
                      items[i],
                    ],
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: items[0]),
                  const SizedBox(width: 10),
                  Expanded(child: items[1]),
                  const SizedBox(width: 10),
                  Expanded(child: items[2]),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          Divider(color: t.outlineVariant),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Blocked users', style: t.titleMd()),
              TextButton(
                onPressed: () => context.push(RoutePaths.blockedUsers),
                child: Text('Manage', style: t.labelLg(t.primary)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if ((follow.blockedIds as Set<String>).isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: t.softSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: t.outlineVariant),
              ),
              child: Text('No blocked users.', style: t.bodyMd()),
            )
          else
            Column(
              children: [
                for (final id in follow.blockedIds as Set<String>)
                  Builder(
                    builder: (context) {
                      final match = blockedProfiles.where((p) => p.id == id);
                      final name = match.isNotEmpty ? match.first.fullName : id;
                      final initials = match.isNotEmpty
                          ? match.first.initials
                          : id.substring(0, 2).toUpperCase();
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: t.softSurface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: t.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: t.surfaceContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Text(initials, style: t.labelMd(t.primary)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(name, style: t.bodyLg())),
                            OutlinedButton(
                              onPressed: () => ref
                                  .read(followProvider.notifier)
                                  .unblockUser(id),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 36),
                                foregroundColor: t.primary,
                                side: BorderSide(color: t.outlineVariant),
                                shape: const StadiumBorder(),
                              ),
                              child: const Text('Unblock'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildNotificationsTab(
    BuildContext context,
    EditorialTokens t,
    NotificationsState notifState,
  ) {
    final prefs = notifState.preferences;
    final notifier = ref.read(notificationsProvider.notifier);

    return EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Notification Preferences', style: t.headlineMd()),
              TextButton(
                onPressed: () =>
                    context.push(RoutePaths.notificationPreferences),
                child: Text('Full view', style: t.labelLg(t.primary)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('Changes apply to your active session alerts.', style: t.bodySm()),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: prefs.matchesAndAstrology,
            title: const Text('Matches & Astrology alerts'),
            onChanged: (v) =>
                notifier.updatePreferences(prefs.copyWith(matchesAndAstrology: v)),
          ),
          Divider(height: 1, color: t.outlineVariant),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: prefs.followers,
            title: const Text('Follows & follow requests'),
            onChanged: (v) =>
                notifier.updatePreferences(prefs.copyWith(followers: v)),
          ),
          Divider(height: 1, color: t.outlineVariant),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: prefs.privateMessages,
            title: const Text('Private messages'),
            onChanged: (v) =>
                notifier.updatePreferences(prefs.copyWith(privateMessages: v)),
          ),
          Divider(height: 1, color: t.outlineVariant),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: prefs.appointments,
            title: const Text('Consultation reminders'),
            onChanged: (v) =>
                notifier.updatePreferences(prefs.copyWith(appointments: v)),
          ),
          Divider(height: 1, color: t.outlineVariant),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: prefs.paymentsAndOrders,
            title: const Text('Orders and payments'),
            onChanged: (v) =>
                notifier.updatePreferences(prefs.copyWith(paymentsAndOrders: v)),
          ),
          Divider(height: 1, color: t.outlineVariant),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: prefs.rewardsAndAnnouncements,
            title: const Text('Rewards and announcements'),
            onChanged: (v) => notifier.updatePreferences(
              prefs.copyWith(rewardsAndAnnouncements: v),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountTab(
    BuildContext context,
    EditorialTokens t,
    UserProfile user,
    bool isVerified,
    bool isWide,
  ) {
    final verified = isVerified || user.isVerified;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EditorialSurfaceCard(
          tokens: t,
          radius: 24,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Account and Security', style: t.headlineMd()),
              const SizedBox(height: 14),
              if (isWide)
                Row(
                  children: [
                    Expanded(
                      child: _ContactVerifyTile(
                        tokens: t,
                        label: 'Email',
                        value: user.email.isNotEmpty ? user.email : 'Not set',
                        verified: verified && user.email.isNotEmpty,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ContactVerifyTile(
                        tokens: t,
                        label: 'Mobile',
                        value: user.phone.isNotEmpty ? user.phone : 'Not set',
                        verified: verified && user.phone.isNotEmpty,
                      ),
                    ),
                  ],
                )
              else ...[
                _ContactVerifyTile(
                  tokens: t,
                  label: 'Email',
                  value: user.email.isNotEmpty ? user.email : 'Not set',
                  verified: verified && user.email.isNotEmpty,
                ),
                const SizedBox(height: 10),
                _ContactVerifyTile(
                  tokens: t,
                  label: 'Mobile',
                  value: user.phone.isNotEmpty ? user.phone : 'Not set',
                  verified: verified && user.phone.isNotEmpty,
                ),
              ],
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: () async {
                  if (user.email.isNotEmpty) {
                    await ref
                        .read(authProvider.notifier)
                        .sendPasswordReset(user.email);
                  }
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Password reset guidance prepared.'),
                      ),
                    );
                  }
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  foregroundColor: t.primary,
                  side: BorderSide(color: t.outlineVariant),
                  shape: const StadiumBorder(),
                ),
                child: const Text('Change password'),
              ),
              const SizedBox(height: 16),
              Divider(color: t.outlineVariant),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Active sessions', style: t.titleMd()),
                  TextButton(
                    onPressed: () => ref.read(authProvider.notifier).logout(),
                    child: Text(
                      'Log out of all',
                      style: t.labelMd(t.error),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: t.softSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: t.outlineVariant),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current Browser Session · ${user.city}',
                            style: t.bodyLg(),
                          ),
                          const SizedBox(height: 2),
                          Text('Active now', style: t.bodySm()),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () => ref.read(authProvider.notifier).logout(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        foregroundColor: t.onSurface,
                        side: BorderSide(color: t.outlineVariant),
                        backgroundColor: t.surface,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Sign Out'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        EditorialSurfaceCard(
          tokens: t,
          radius: 24,
          borderColor: t.error,
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Danger zone', style: t.titleMd(t.error)),
                    const SizedBox(height: 4),
                    Text(
                      'Permanently delete your profile, chat history, and compatibility records.',
                      style: t.bodyMd(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              OutlinedButton(
                onPressed: () => _openDeleteDialog(context, t),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  foregroundColor: t.error,
                  side: BorderSide(color: t.error),
                  backgroundColor: t.surface,
                  shape: const StadiumBorder(),
                ),
                child: const Text('Delete account'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _openDeleteDialog(
    BuildContext context,
    EditorialTokens t,
  ) async {
    final ctrl = TextEditingController();
    var canConfirm = false;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: t.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: t.error),
          ),
          title: Text('Delete account', style: t.headlineSm(t.error)),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your profile and private chats are removed immediately. Financial records for completed wallet and Astro Shop orders are retained for 7 years as required by law.',
                  style: t.bodyMd(),
                ),
                const SizedBox(height: 14),
                EditorialLabeledField(
                  tokens: t,
                  label: 'Type DELETE to confirm',
                  child: TextField(
                    controller: ctrl,
                    onChanged: (v) =>
                        setDialogState(() => canConfirm = v.trim() == 'DELETE'),
                    decoration: const InputDecoration(hintText: 'DELETE'),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              style: OutlinedButton.styleFrom(
                foregroundColor: t.primary,
                side: BorderSide(color: t.outlineVariant),
                shape: const StadiumBorder(),
              ),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: canConfirm ? () => Navigator.of(ctx).pop(true) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: t.error,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
              ),
              child: const Text('Delete account'),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
    if (confirmed == true) {
      await ref.read(authProvider.notifier).deleteAccount();
    }
  }
}

class _RadioCardOption extends StatelessWidget {
  const _RadioCardOption({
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
      color: selected ? tokens.primaryContainer : tokens.softSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? tokens.primary : tokens.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 18,
                color: selected ? tokens.primary : tokens.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: tokens.labelLg(
                    selected ? tokens.primary : tokens.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToggleCardBox extends StatelessWidget {
  const _ToggleCardBox({
    required this.tokens,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final EditorialTokens tokens;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: tokens.softSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tokens.outlineVariant),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label, style: tokens.bodyLg())),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: tokens.onPrimary,
            activeTrackColor: tokens.primary,
          ),
        ],
      ),
    );
  }
}

class _ContactVerifyTile extends StatelessWidget {
  const _ContactVerifyTile({
    required this.tokens,
    required this.label,
    required this.value,
    required this.verified,
  });

  final EditorialTokens tokens;
  final String label;
  final String value;
  final bool verified;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.softSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tokens.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: tokens.bodySm()),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.bodyLg(),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: verified ? tokens.primaryContainer : tokens.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: tokens.outlineVariant),
            ),
            child: Text(
              verified ? 'Verified' : 'Pending',
              style: tokens.labelSm(
                verified ? tokens.primary : tokens.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
