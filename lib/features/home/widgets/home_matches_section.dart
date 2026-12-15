import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../models/user_profile.dart';
import '../../../shared/widgets/state_views.dart';
import 'home_tokens.dart';

/// "Your matches" section matching `astromett_home_dashboard.html`:
/// - Header: Playfair Display `"Your matches"` + `"See all"` link
/// - Populated grid: `3:4` portrait cards with top-right pink `"% Insight"`
///   badge, `Name, Age`, and `City · Rashi`
/// - Empty state: clean tonal empty card when `profiles.isEmpty` (no fake profiles)
class HomeMatchesSection extends StatelessWidget {
  const HomeMatchesSection({
    super.key,
    required this.tokens,
    required this.profiles,
  });

  final HomeTokens tokens;
  final List<UserProfile> profiles;

  @override
  Widget build(BuildContext context) {
    final displayProfiles = profiles.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                'Your matches',
                style: tokens.headlineMd(tokens.onSurface),
              ),
            ),
            TextButton(
              onPressed: () => context.go(RoutePaths.discover),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text('See all', style: tokens.labelMd(tokens.secondary)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (displayProfiles.isEmpty)
          InlineEmptyStateCard(
            icon: Icons.explore_outlined,
            title: 'No matches yet.',
            subtitle: 'Complete your profile to see recommended matches.',
            actionLabel: 'Open Discover',
            onAction: () => context.go(RoutePaths.discover),
            backgroundColor: tokens.softSurface,
            borderColor: tokens.outlineVariant,
            iconColor: tokens.secondary,
            titleColor: tokens.onSurface,
            subtitleColor: tokens.onSurfaceVariant,
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 920
                  ? 4
                  : (constraints.maxWidth >= 600 ? 3 : 2);
              const gap = 12.0;
              final cardWidth =
                  (constraints.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final profile in displayProfiles)
                    SizedBox(
                      width: cardWidth,
                      child: _MatchPortraitCard(
                        tokens: tokens,
                        profile: profile,
                        onTap: () => context.go(
                          RoutePaths.profileDetailPath(profile.id),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _MatchPortraitCard extends StatelessWidget {
  const _MatchPortraitCard({
    required this.tokens,
    required this.profile,
    required this.onTap,
  });

  final HomeTokens tokens;
  final UserProfile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final firstName = profile.fullName.trim().split(RegExp(r'\s+')).first;
    final rashi = profile.birthDetails.rashi?.isNotEmpty == true
        ? profile.birthDetails.rashi!
        : profile.zodiacSign;

    return HomeSurfaceCard(
      tokens: tokens,
      radius: 24,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 3 / 4,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(
                  color: tokens.softSurface,
                  child: profile.photoUrl != null &&
                          profile.photoUrl!.trim().isNotEmpty
                      ? Image.network(
                          profile.photoUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _AvatarMonogramPlaceholder(
                            tokens: tokens,
                            initials: profile.initials,
                          ),
                        )
                      : _AvatarMonogramPlaceholder(
                          tokens: tokens,
                          initials: profile.initials,
                        ),
                ),
                if (profile.compatibilityScore > 0)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.romanticContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${profile.compatibilityScore}% Insight',
                        style: tokens.labelSm(tokens.onRomanticContainer, true),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$firstName, ${profile.age}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.titleMd(tokens.onSurface),
                ),
                const SizedBox(height: 2),
                Text(
                  '${profile.city} · $rashi',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.bodySm(tokens.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarMonogramPlaceholder extends StatelessWidget {
  const _AvatarMonogramPlaceholder({
    required this.tokens,
    required this.initials,
  });

  final HomeTokens tokens;
  final String initials;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: tokens.primaryContainer,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(initials, style: tokens.headlineSm(tokens.primary)),
      ),
    );
  }
}
