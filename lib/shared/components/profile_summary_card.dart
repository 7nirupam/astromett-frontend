import 'package:flutter/material.dart';
import '../../models/user_profile.dart';
import '../widgets/editorial_tokens.dart';

enum ProfileCardVariant { discover, tabletOrMobile, cosmicMatch }

/// Match Discovery & Cosmic Match profile card built strictly with
/// `EditorialTokens` and `EditorialSurfaceCard` matching
/// `astromett_match_discovery.html` (and the shared Astromett Home theme).
class ProfileSummaryCard extends StatelessWidget {
  const ProfileSummaryCard({
    super.key,
    required this.profile,
    required this.isFollowing,
    required this.onTap,
    required this.onFollowToggle,
    required this.onMessageTap,
    this.onPassTap,
    this.variant = ProfileCardVariant.discover,
    this.isMobileDensity = false,
    this.hasExpressedInterest = false,
    this.isDirectMatchAllowed = false,
    this.onViewCompatibility,
  });

  final UserProfile profile;
  final bool isFollowing;
  final VoidCallback onTap;
  final VoidCallback onFollowToggle;
  final VoidCallback onMessageTap;
  final VoidCallback? onPassTap;
  final ProfileCardVariant variant;
  final bool isMobileDensity;
  final bool hasExpressedInterest;
  final bool isDirectMatchAllowed;
  final VoidCallback? onViewCompatibility;

  String get _rashiTag {
    final rashi = profile.birthDetails.rashi?.trim();
    if (rashi != null && rashi.isNotEmpty) {
      return rashi.toLowerCase().contains('rashi') ? rashi : '$rashi Rashi';
    }
    return profile.zodiacSign;
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    if (variant == ProfileCardVariant.cosmicMatch) {
      return _buildCosmicMatchCard(context, t);
    }
    return _buildStitchDiscoveryCard(context, t);
  }

  /// Exact Stitch `astromett_match_discovery.html` `<article>` card:
  /// - Rounded-xl white card (`radius: 24`, `1px outlineVariant`)
  /// - Portrait visual header (`3:4` mobile / balanced portrait desktop) with
  ///   real photo or clean editorial initials crest (never fake stock photos)
  /// - Overlaid Rashi/Zodiac left pill + `% Insight` romantic right pill
  /// - Bookmark follow pill + real online indicator when permitted
  /// - Playfair Display `"Name, Age"` + Verified icon + subtitle + interest tags
  /// - 3-action pill footer: `Pass` | `View Profile` | `Like`
  Widget _buildStitchDiscoveryCard(BuildContext context, EditorialTokens t) {
    final subtitleParts = [
      profile.city,
      profile.profession,
      profile.marriageIntent,
    ].where((s) => s.trim().isNotEmpty).join(' · ');

    final isDesktopCard = variant == ProfileCardVariant.discover && !isMobileDensity;

    return EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: isMobileDensity
                ? 3 / 4
                : (isDesktopCard ? 4 / 3.9 : 4 / 3.8),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _PortraitVisualMedia(tokens: t, profile: profile),
                Positioned(
                  top: 12,
                  left: 12,
                  right: 12,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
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
                            _rashiTag,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.labelMd(t.primary),
                          ),
                        ),
                      ),
                      if (profile.compatibilityScore > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: t.romanticContainer,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: t.romanticAccent.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Text(
                            '${profile.compatibilityScore}% Insight',
                            style: t.labelMd(t.onRomanticContainer, true),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: Tooltip(
                    message: isFollowing ? 'Following' : 'Follow',
                    child: Material(
                      color: isFollowing
                          ? t.primaryContainer
                          : t.surface.withValues(alpha: 0.94),
                      shape: CircleBorder(
                        side: BorderSide(
                          color: isFollowing ? t.primary : t.outlineVariant,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: onFollowToggle,
                        customBorder: const CircleBorder(),
                        child: SizedBox(
                          width: 34,
                          height: 34,
                          child: Icon(
                            isFollowing
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 18,
                            color: isFollowing ? t.primary : t.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (profile.showOnlineStatus && profile.isOnline)
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: t.surface.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: t.outlineVariant),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Color(0xFF15803D),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Active',
                            style: t.labelSm(t.onSurface),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${profile.fullName}, ${profile.age}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.headlineMd(t.onSurface),
                      ),
                    ),
                    if (profile.isVerified) ...[
                      const SizedBox(width: 6),
                      const Tooltip(
                        message: 'Verified profile',
                        child: Icon(
                          Icons.verified_rounded,
                          size: 18,
                          color: Color(0xFF15803D),
                        ),
                      ),
                    ],
                  ],
                ),
                if (subtitleParts.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitleParts,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodyMd(t.onSurfaceVariant),
                  ),
                ],
                if (profile.bio.isNotEmpty && !isDesktopCard) ...[
                  const SizedBox(height: 8),
                  Text(
                    profile.bio,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodySm(t.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final tag in profile.interests.take(3))
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: t.softSurface,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(tag, style: t.labelSm(t.onSurface)),
                      ),
                    if (!profile.showBirthTimeToFollowers)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: t.softSurface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: t.outlineVariant),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              size: 11,
                              color: t.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Birth details - Private',
                              style: t.labelSm(t.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    if (onPassTap != null) ...[
                      Expanded(
                        child: _ActionPillButton(
                          label: 'Pass',
                          backgroundColor: t.softSurface,
                          foregroundColor: t.onSurface,
                          borderColor: t.outlineVariant,
                          onTap: onPassTap!,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: _ActionPillButton(
                        label: 'View Profile',
                        backgroundColor: t.primaryContainer,
                        foregroundColor: t.primary,
                        onTap: onTap,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ActionPillButton(
                        label: hasExpressedInterest
                            ? 'Sent'
                            : (isDirectMatchAllowed ? 'Chat' : 'Like'),
                        icon: hasExpressedInterest
                            ? Icons.check_rounded
                            : (isDirectMatchAllowed
                                  ? Icons.chat_bubble_rounded
                                  : Icons.favorite_rounded),
                        iconColor: hasExpressedInterest
                            ? t.onPrimary
                            : t.romanticAccent,
                        backgroundColor: hasExpressedInterest
                            ? t.secondary
                            : t.primary,
                        foregroundColor: t.onPrimary,
                        onTap: onMessageTap,
                      ),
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

  /// Cosmic Matches compatibility-ranked card styled with `EditorialTokens`.
  Widget _buildCosmicMatchCard(BuildContext context, EditorialTokens t) {
    final ratio = (profile.compatibilityScore / 100).clamp(0.0, 1.0);
    final highlights = <String>[
      if (profile.bio.isNotEmpty) profile.bio,
      '${profile.moonSign} Moon · ${profile.nakshatra} Nakshatra'
          '${profile.gunaScore > 0 ? ' (${profile.gunaScore.toStringAsFixed(1)}/36 gunas)' : ''}',
    ];

    return EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: const EdgeInsets.all(18),
      onTap: onViewCompatibility ?? onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _MiniAvatarFrame(tokens: t, profile: profile, size: 52),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                '${profile.fullName}, ${profile.age}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.headlineSm(t.onSurface),
                              ),
                            ),
                            if (profile.isVerified) ...[
                              const SizedBox(width: 5),
                              const Icon(
                                Icons.verified_rounded,
                                size: 16,
                                color: Color(0xFF15803D),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${profile.profession} · ${profile.city} · ${profile.zodiacSign}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodyMd(t.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: t.romanticContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${profile.compatibilityScore}%',
                      style: t.monoMd(t.onRomanticContainer),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 6,
                  backgroundColor: t.surfaceContainer,
                  valueColor: AlwaysStoppedAnimation<Color>(t.secondary),
                ),
              ),
              const SizedBox(height: 12),
              for (final line in highlights.take(2))
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(top: 7),
                        decoration: BoxDecoration(
                          color: t.secondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          line,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodyMd(t.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ),
              if (profile.interests.isNotEmpty) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final tag in profile.interests.take(3))
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: t.softSurface,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(tag, style: t.labelSm(t.onSurface)),
                      ),
                  ],
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: t.outlineVariant)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _ActionPillButton(
                    label: 'View compatibility',
                    icon: Icons.auto_awesome_outlined,
                    iconColor: t.onPrimary,
                    backgroundColor: t.primary,
                    foregroundColor: t.onPrimary,
                    onTap: onViewCompatibility ?? onTap,
                  ),
                ),
                const SizedBox(width: 8),
                Tooltip(
                  message: isFollowing ? 'Following' : 'Follow',
                  child: Material(
                    color: isFollowing ? t.primaryContainer : t.softSurface,
                    shape: CircleBorder(
                      side: BorderSide(
                        color: isFollowing ? t.primary : t.outlineVariant,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onFollowToggle,
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Icon(
                          isFollowing
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 18,
                          color: isFollowing ? t.primary : t.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PortraitVisualMedia extends StatelessWidget {
  const _PortraitVisualMedia({required this.tokens, required this.profile});

  final EditorialTokens tokens;
  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final url = profile.photoUrl?.trim();
    if (url != null && url.isNotEmpty) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallbackPlaceholder(),
      );
    }
    return _fallbackPlaceholder();
  }

  Widget _fallbackPlaceholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tokens.softSurface,
            tokens.surfaceContainer,
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: tokens.surface,
                shape: BoxShape.circle,
                border: Border.all(color: tokens.outlineVariant),
              ),
              alignment: Alignment.center,
              child: Text(
                profile.initials,
                style: tokens.headlineLg(tokens.primary),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              profile.moonSign.isNotEmpty
                  ? '${profile.moonSign} Moon'
                  : profile.zodiacSign,
              style: tokens.labelMd(tokens.secondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniAvatarFrame extends StatelessWidget {
  const _MiniAvatarFrame({
    required this.tokens,
    required this.profile,
    required this.size,
  });

  final EditorialTokens tokens;
  final UserProfile profile;
  final double size;

  @override
  Widget build(BuildContext context) {
    final url = profile.photoUrl?.trim();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tokens.primaryContainer,
        shape: BoxShape.circle,
        border: Border.all(color: tokens.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: (url != null && url.isNotEmpty)
          ? Image.network(
              url,
              fit: BoxFit.cover,
              width: size,
              height: size,
              errorBuilder: (_, _, _) => Text(
                profile.initials,
                style: tokens.headlineSm(tokens.primary),
              ),
            )
          : Text(
              profile.initials,
              style: tokens.headlineSm(tokens.primary),
            ),
    );
  }
}

class _ActionPillButton extends StatelessWidget {
  const _ActionPillButton({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onTap,
    this.borderColor,
    this.icon,
    this.iconColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;
  final IconData? icon;
  final Color? iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    return Material(
      color: backgroundColor,
      shape: StadiumBorder(
        side: borderColor != null
            ? BorderSide(color: borderColor!)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 40,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 15, color: iconColor ?? foregroundColor),
                  const SizedBox(width: 5),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.labelMd(foregroundColor),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
