import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/user_profile.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import 'rashi_metadata.dart';

/// User Identity Card faithfully matching `astromett_profile_settings.html`
/// with optional completion & follower metrics on tablet/desktop viewports.
class ProfileIdentityCard extends StatelessWidget {
  const ProfileIdentityCard({
    super.key,
    required this.tokens,
    required this.user,
    required this.completionPct,
    required this.followersCount,
    required this.followingCount,
    required this.onCelestialPassTap,
    required this.onFollowersTap,
    required this.onFollowingTap,
    this.primaryPhotoBytes,
    this.onEditTap,
    this.showMetrics = true,
  });

  final EditorialTokens tokens;
  final UserProfile user;
  final int completionPct;
  final int followersCount;
  final int followingCount;
  final VoidCallback onCelestialPassTap;
  final VoidCallback onFollowersTap;
  final VoidCallback onFollowingTap;
  final Uint8List? primaryPhotoBytes;
  final VoidCallback? onEditTap;
  final bool showMetrics;

  @override
  Widget build(BuildContext context) {
    final rawRashi = user.birthDetails.rashi?.trim() ?? '';
    final rashi = rawRashi.isNotEmpty
        ? rawRashi
        : RashiMetadata.sanskritFor(user.zodiacSign);
    final bornDate = Formatters.shortDate(user.birthDetails.dateOfBirth);

    return EditorialSurfaceCard(
      tokens: tokens,
      radius: 24,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _AvatarCircle(
                tokens: tokens,
                photoBytes: primaryPhotoBytes,
                photoUrl: user.photoUrl,
                initials: user.initials,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${user.fullName}, ${user.age}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tokens.headlineMd(),
                          ),
                        ),
                        if (onEditTap != null) ...[
                          const SizedBox(width: 8),
                          Material(
                            color: tokens.surface,
                            shape: CircleBorder(
                              side: BorderSide(color: tokens.outlineVariant),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: onEditTap,
                              customBorder: const CircleBorder(),
                              hoverColor: tokens.softSurface,
                              child: SizedBox(
                                width: 34,
                                height: 34,
                                child: Tooltip(
                                  message: 'Edit profile',
                                  child: Icon(
                                    Icons.edit_outlined,
                                    size: 16,
                                    color: tokens.primary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${user.city} · $rashi Rashi · Born $bornDate',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.bodySm(),
                    ),
                    const SizedBox(height: 8),
                    Material(
                      color: tokens.primaryContainer,
                      shape: const StadiumBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: onCelestialPassTap,
                        hoverColor: tokens.secondaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.workspace_premium_outlined,
                                size: 14,
                                color: tokens.primary,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'Upgrade to Celestial Pass',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: tokens.labelSm(tokens.primary),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (showMetrics) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Profile completion', style: tokens.bodySm()),
                Text('$completionPct%', style: tokens.monoMd(tokens.primary)),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: completionPct / 100,
                minHeight: 7,
                backgroundColor: tokens.surfaceContainer,
                valueColor: AlwaysStoppedAnimation<Color>(tokens.primary),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _FollowerMetricPill(
                    tokens: tokens,
                    label: '$followersCount Followers',
                    onTap: onFollowersTap,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _FollowerMetricPill(
                    tokens: tokens,
                    label: '$followingCount Following',
                    onTap: onFollowingTap,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _AvatarCircle extends StatelessWidget {
  const _AvatarCircle({
    required this.tokens,
    required this.initials,
    this.photoBytes,
    this.photoUrl,
  });

  final EditorialTokens tokens;
  final String initials;
  final Uint8List? photoBytes;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    Widget fallback = Center(
      child: Text(initials, style: tokens.headlineSm(tokens.primary)),
    );

    if (photoBytes != null) {
      fallback = Image.memory(
        photoBytes!,
        width: 64,
        height: 64,
        fit: BoxFit.cover,
        gaplessPlayback: true,
      );
    } else if (photoUrl != null && photoUrl!.trim().isNotEmpty) {
      fallback = Image.network(
        photoUrl!,
        width: 64,
        height: 64,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Center(
          child: Text(initials, style: tokens.headlineSm(tokens.primary)),
        ),
      );
    }

    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: tokens.surfaceContainer,
        shape: BoxShape.circle,
        border: Border.all(color: tokens.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: fallback,
    );
  }
}

class _FollowerMetricPill extends StatelessWidget {
  const _FollowerMetricPill({
    required this.tokens,
    required this.label,
    required this.onTap,
  });

  final EditorialTokens tokens;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tokens.softSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: tokens.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        hoverColor: tokens.surfaceContainer,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.labelMd(tokens.onSurface, true),
            ),
          ),
        ),
      ),
    );
  }
}
