import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/responsive.dart';
import '../../../models/app_enums.dart';
import '../../../models/user_profile.dart';
import '../../../shared/widgets/editorial_header.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../compatibility/services/compatibility_service.dart';
import '../../compatibility/widgets/compatibility_insights_card.dart';
import '../../follow/providers/follow_provider.dart';
import '../../private_chat/providers/chat_provider.dart';
import '../../profile/widgets/rashi_metadata.dart';
import '../providers/discover_provider.dart';

/// Unified Member Profile & Compatibility detail view matching
/// `astromett_profile_compatibility.html` while preserving Follow, Privacy
/// (birth time locked hidden), Block/Report safety controls, and
/// `ChatPermissionEvaluator`.
class ProfileDetailScreen extends ConsumerWidget {
  const ProfileDetailScreen({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = EditorialTokens.of(context);
    final profile = ref.watch(profileByIdProvider(userId));
    final report = ref.watch(compatibilityReportProvider(userId));
    final follow = ref.watch(followProvider);
    final isDesktop = Responsive.isDesktop(context);
    final isMobile = Responsive.isMobile(context);

    void goBack() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(RoutePaths.discover);
      }
    }

    if (profile == null) {
      return ColoredBox(
        color: t.background,
        child: Column(
          children: [
            EditorialContextualHeader(
              tokens: t,
              backTooltip: 'Back to Matches',
              onBack: () => context.go(RoutePaths.discover),
              title: 'Profile & Compatibility',
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: EditorialSurfaceCard(
                      tokens: t,
                      radius: 24,
                      backgroundColor: t.softSurface,
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.person_off_outlined,
                            size: 32,
                            color: t.secondary,
                          ),
                          const SizedBox(height: 12),
                          Text('Profile unavailable.', style: t.headlineSm()),
                          const SizedBox(height: 6),
                          Text(
                            'This member profile could not be loaded or is currently private.',
                            textAlign: TextAlign.center,
                            style: t.bodyMd(),
                          ),
                          const SizedBox(height: 18),
                          ElevatedButton(
                            onPressed: () => context.go(RoutePaths.discover),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: t.primary,
                              foregroundColor: t.onPrimary,
                              shape: const StadiumBorder(),
                            ),
                            child: const Text('Back to Matches'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final relation = follow.relationFor(profile.id);
    final followLabel = switch (relation) {
      FollowRelationState.following => 'Following',
      FollowRelationState.requested => 'Requested',
      FollowRelationState.notFollowing => 'Follow',
    };

    void handleMessage() {
      final chat = ref.read(chatProvider.notifier);
      final decision = chat.checkPermissionFor(profile);
      switch (decision) {
        case MessagePermissionDecision.allowed:
          final convId = chat.openOrCreateConversation(profile);
          context.go(RoutePaths.chatThreadPath(convId));
        case MessagePermissionDecision.requiresRequest:
          chat.sendMessageRequest(
            profile,
            'Namaste ${profile.fullName.split(' ').first}, our charts align well. May we connect?',
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Message request sent to ${profile.fullName}.'),
              action: SnackBarAction(
                label: 'Requests',
                onPressed: () => context.go(RoutePaths.messageRequests),
              ),
            ),
          );
        case MessagePermissionDecision.restricted:
        case MessagePermissionDecision.blocked:
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                decision == MessagePermissionDecision.blocked
                    ? 'Messaging is unavailable because this user is blocked.'
                    : 'Messaging is restricted by this member\'s privacy settings.',
              ),
            ),
          );
      }
    }

    Future<void> handleBlock() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Block ${profile.fullName}?'),
          content: const Text(
            'Blocking removes any existing follow relationship and stops all future private messages or compatibility views.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: t.error,
                foregroundColor: Colors.white,
              ),
              child: const Text('Block'),
            ),
          ],
        ),
      );
      if (confirmed == true && context.mounted) {
        ref.read(followProvider.notifier).blockUser(profile.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${profile.fullName} has been blocked.')),
        );
        context.go(RoutePaths.discover);
      }
    }

    Future<void> handleReport() async {
      final reasonCtrl = TextEditingController();
      final submitted = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Report ${profile.fullName}'),
          content: TextField(
            controller: reasonCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Reason for report',
              hintText: 'Describe harassment, fake profile, or safety concern',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Submit Report'),
            ),
          ],
        ),
      );
      reasonCtrl.dispose();
      if (submitted == true && context.mounted) {
        ref.read(followProvider.notifier).reportUser(profile.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Report submitted for moderation review.'),
          ),
        );
      }
    }

    final heroCard = _ProfileCompatibilityHeroCard(
      tokens: t,
      profile: profile,
      followLabel: followLabel,
      isFollowing: relation == FollowRelationState.following,
      onFollowTap: () => ref.read(followProvider.notifier).toggleFollow(profile),
      onBlockTap: handleBlock,
      onReportTap: handleReport,
    );

    final compatibilityColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CompatibilityInsightsCard(
          tokens: t,
          report: report,
          onFullReportTap: () =>
              context.go(RoutePaths.compatibilityPath(profile.id)),
        ),
        const SizedBox(height: 16),
        _MemberAboutDetailsCard(tokens: t, profile: profile),
        const SizedBox(height: 16),
        KundaliConsultPromptCard(tokens: t),
      ],
    );

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: 'Back to Matches',
            onBack: goBack,
            title: 'Profile & Compatibility',
            horizontalPadding: isMobile ? 16 : 24,
            trailing: Tooltip(
              message: 'Open Chat',
              child: Material(
                color: t.primaryContainer,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: handleMessage,
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      Icons.chat_bubble_rounded,
                      size: 18,
                      color: t.primary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 16 : 24,
                20,
                isMobile ? 16 : 24,
                28,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isDesktop ? 1040 : 680),
                  child: isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 5, child: heroCard),
                            const SizedBox(width: 24),
                            Expanded(flex: 7, child: compatibilityColumn),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            heroCard,
                            const SizedBox(height: 16),
                            compatibilityColumn,
                          ],
                        ),
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: t.surface,
              border: Border(top: BorderSide(color: t.outlineVariant)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 16 : 24,
                  vertical: 14,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isDesktop ? 1040 : 680,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: goBack,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              backgroundColor: t.softSurface,
                              foregroundColor: t.onSurface,
                              side: BorderSide(color: t.outlineVariant),
                              shape: const StadiumBorder(),
                            ),
                            child: const Text('Back'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: handleMessage,
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              backgroundColor: t.primary,
                              foregroundColor: t.onPrimary,
                              shape: const StadiumBorder(),
                            ),
                            icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                            label: const Text('Start Chat'),
                          ),
                        ),
                      ],
                    ),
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

class _ProfileCompatibilityHeroCard extends StatelessWidget {
  const _ProfileCompatibilityHeroCard({
    required this.tokens,
    required this.profile,
    required this.followLabel,
    required this.isFollowing,
    required this.onFollowTap,
    required this.onBlockTap,
    required this.onReportTap,
  });

  final EditorialTokens tokens;
  final UserProfile profile;
  final String followLabel;
  final bool isFollowing;
  final VoidCallback onFollowTap;
  final VoidCallback onBlockTap;
  final VoidCallback onReportTap;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final sunRashi = RashiMetadata.sanskritFor(profile.zodiacSign);
    final moonRashi = RashiMetadata.sanskritFor(profile.moonSign);
    final hasPhoto =
        profile.photoUrl != null && profile.photoUrl!.trim().isNotEmpty;

    return EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 3 / 4,
            child: Container(
              color: t.softSurface,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (hasPhoto)
                    Image.network(
                      profile.photoUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _PortraitFallback(
                        tokens: t,
                        profile: profile,
                      ),
                    )
                  else
                    _PortraitFallback(tokens: t, profile: profile),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    right: 12,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: t.surface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: t.outlineVariant),
                        ),
                        child: Text(
                          'Sun: $sunRashi · Moon: $moonRashi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.labelMd(t.primary),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        '${profile.fullName}, ${profile.age}',
                        style: t.headlineLg(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: profile.compatibilityScore > 0
                            ? t.romanticContainer
                            : t.softSurface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: t.outlineVariant),
                      ),
                      child: Text(
                        profile.compatibilityScore > 0
                            ? '${profile.compatibilityScore}% Insight'
                            : 'Insight pending',
                        style: t.labelMd(
                          profile.compatibilityScore > 0
                              ? t.onRomanticContainer
                              : t.onSurfaceVariant,
                          true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${profile.city} · ${profile.profession} · ${profile.marriageIntent}',
                  style: t.bodyMd(),
                ),
                const SizedBox(height: 10),
                Text(profile.bio, style: t.bodyLg()),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: onFollowTap,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 38),
                        foregroundColor:
                            isFollowing ? t.onPrimaryContainer : t.primary,
                        backgroundColor:
                            isFollowing ? t.primaryContainer : t.surface,
                        side: BorderSide(color: t.outlineVariant),
                        shape: const StadiumBorder(),
                      ),
                      icon: Icon(
                        isFollowing
                            ? Icons.bookmark_added_rounded
                            : Icons.bookmark_add_outlined,
                        size: 16,
                      ),
                      label: Text(followLabel),
                    ),
                    TextButton.icon(
                      onPressed: onBlockTap,
                      style: TextButton.styleFrom(foregroundColor: t.error),
                      icon: const Icon(Icons.block_rounded, size: 15),
                      label: const Text('Block'),
                    ),
                    TextButton.icon(
                      onPressed: onReportTap,
                      style: TextButton.styleFrom(
                        foregroundColor: t.onSurfaceVariant,
                      ),
                      icon: const Icon(Icons.flag_outlined, size: 15),
                      label: const Text('Report'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PortraitFallback extends StatelessWidget {
  const _PortraitFallback({required this.tokens, required this.profile});

  final EditorialTokens tokens;
  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(
          color: tokens.surfaceContainer,
          shape: BoxShape.circle,
          border: Border.all(color: tokens.outlineVariant),
        ),
        alignment: Alignment.center,
        child: Text(profile.initials, style: tokens.headlineLg(tokens.primary)),
      ),
    );
  }
}

class _MemberAboutDetailsCard extends StatelessWidget {
  const _MemberAboutDetailsCard({required this.tokens, required this.profile});

  final EditorialTokens tokens;
  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    return EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Profile & Privacy Details', style: t.titleMd()),
          const SizedBox(height: 12),
          _InfoRow(tokens: t, label: 'Education', value: profile.education),
          _InfoRow(
            tokens: t,
            label: 'Birth Time',
            value: 'Hidden (Private)',
          ),
          _InfoRow(
            tokens: t,
            label: 'Nakshatra',
            value: profile.nakshatra,
          ),
          _InfoRow(
            tokens: t,
            label: 'Followers',
            value:
                '${profile.followersCount} followers · ${profile.followingCount} following',
          ),
          if (profile.interests.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tag in profile.interests)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: t.softSurface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: t.outlineVariant),
                    ),
                    child: Text(tag, style: t.labelSm(t.onSurface)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.tokens,
    required this.label,
    required this.value,
  });

  final EditorialTokens tokens;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 96, child: Text(label, style: tokens.bodySm())),
          Expanded(child: Text(value, style: tokens.bodyMd(tokens.onSurface))),
        ],
      ),
    );
  }
}
