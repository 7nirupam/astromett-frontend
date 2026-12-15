import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/astromett_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/widgets/cosmic_avatar.dart';
import '../../../shared/widgets/cosmic_card.dart';
import '../../../shared/widgets/state_views.dart';
import '../../discover/providers/discover_provider.dart';
import '../providers/follow_provider.dart';

enum FollowListKind { followers, following }

class FollowListScreen extends ConsumerWidget {
  const FollowListScreen({super.key, required this.kind});

  final FollowListKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final follow = ref.watch(followProvider);
    final source = ref.watch(discoverProfilesSourceProvider);
    final ids = kind == FollowListKind.followers
        ? follow.followerIds
        : follow.followingIds;
    final profiles = source
        .where((p) => ids.contains(p.id) && !follow.isBlocked(p.id))
        .toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          kind == FollowListKind.followers ? 'Followers' : 'Following',
        ),
      ),
      body: AdaptiveContainer(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: profiles.isEmpty
            ? EmptyStateView(
                icon: Icons.people_outline_rounded,
                title: kind == FollowListKind.followers
                    ? 'No followers yet'
                    : 'Not following anyone yet',
                subtitle:
                    'Explore compatible profiles in Discover to build thoughtful connections.',
                actionLabel: 'Browse Discover',
                onAction: () => context.go(RoutePaths.discover),
              )
            : ListView.separated(
                itemCount: profiles.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final user = profiles[index];
                  final isFollowing = follow.isFollowing(user.id);
                  return CosmicCard(
                    onTap: () =>
                        context.push(RoutePaths.profileDetailPath(user.id)),
                    child: Row(
                      children: [
                        CosmicAvatar(
                          initials: user.initials,
                          seedColor: user.avatarSeed,
                          isVerified: user.isVerified,
                          showOnline: user.showOnlineStatus && user.isOnline,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${user.fullName}, ${user.age}',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                '${user.zodiacSign} · ${user.city}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () => ref
                              .read(followProvider.notifier)
                              .toggleFollow(user),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: isFollowing
                                  ? context.astroColors.borderHighlight
                                  : context.astroColors.borderSubtle,
                            ),
                          ),
                          child: Text(isFollowing ? 'Following' : 'Follow'),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class FollowRequestsScreen extends ConsumerWidget {
  const FollowRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final follow = ref.watch(followProvider);
    final source = ref.watch(discoverProfilesSourceProvider);
    final requests = source
        .where((p) => follow.incomingRequestIds.contains(p.id))
        .toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Follow Requests')),
      body: AdaptiveContainer(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: requests.isEmpty
            ? const EmptyStateView(
                icon: Icons.mark_email_read_outlined,
                title: 'All caught up',
                subtitle: 'No pending follow requests right now.',
              )
            : ListView.separated(
                itemCount: requests.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final user = requests[index];
                  return CosmicCard(
                    child: Row(
                      children: [
                        CosmicAvatar(
                          initials: user.initials,
                          seedColor: user.avatarSeed,
                          isVerified: user.isVerified,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.fullName,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                '${user.profession} · ${user.city}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => ref
                              .read(followProvider.notifier)
                              .declineIncomingRequest(user.id),
                          child: const Text('Decline'),
                        ),
                        FilledButton(
                          onPressed: () => ref
                              .read(followProvider.notifier)
                              .acceptIncomingRequest(user.id),
                          child: const Text('Accept'),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
