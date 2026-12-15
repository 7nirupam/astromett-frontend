import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../shared/widgets/editorial_header.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../discover/providers/discover_provider.dart';
import '../../follow/providers/follow_provider.dart';

class BlockedUsersScreen extends ConsumerWidget {
  const BlockedUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = EditorialTokens.of(context);
    final follow = ref.watch(followProvider);
    final blockedProfiles = ref
        .watch(discoverProfilesSourceProvider)
        .where((p) => follow.blockedIds.contains(p.id))
        .toList();

    return Scaffold(
      backgroundColor: t.background,
      body: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: 'Back to Privacy',
            onBack: () => context.canPop()
                ? context.pop()
                : context.go(RoutePaths.privacySettings),
            title: 'Blocked Users',
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: blockedProfiles.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: EditorialSurfaceCard(
                          tokens: t,
                          radius: 24,
                          backgroundColor: t.softSurface,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 36,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_user_outlined,
                                size: 32,
                                color: t.secondary,
                              ),
                              const SizedBox(height: 12),
                              Text('No blocked users', style: t.headlineSm()),
                              const SizedBox(height: 6),
                              Text(
                                'Profiles you block cannot follow you or send private messages.',
                                textAlign: TextAlign.center,
                                style: t.bodyMd(),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: blockedProfiles.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final p = blockedProfiles[index];
                          return EditorialSurfaceCard(
                            tokens: t,
                            radius: 20,
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: t.surfaceContainer,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    p.initials,
                                    style: t.labelMd(t.primary),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(p.fullName, style: t.titleMd()),
                                ),
                                OutlinedButton(
                                  onPressed: () => ref
                                      .read(followProvider.notifier)
                                      .unblockUser(p.id),
                                  style: OutlinedButton.styleFrom(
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
              ),
            ),
          ),
        ],
      ),
    );
  }
}
