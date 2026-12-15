import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/theme/astromett_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../models/chat_models.dart';

/// Sticky Match Chat header faithful to `astromett_match_chat.html`.
class MatchChatHeader extends StatelessWidget {
  const MatchChatHeader({
    super.key,
    required this.tokens,
    required this.conversation,
    required this.isBlocked,
    required this.shareOnlineStatus,
    this.showBackToChats = false,
    this.onBack,
    required this.onArchiveToggle,
    required this.onUnmatch,
    required this.onBlock,
    required this.onReportConversation,
    required this.onDeleteConversation,
  });

  final EditorialTokens tokens;
  final PrivateConversation conversation;
  final bool isBlocked;
  final bool shareOnlineStatus;
  final bool showBackToChats;
  final VoidCallback? onBack;
  final VoidCallback onArchiveToggle;
  final VoidCallback onUnmatch;
  final VoidCallback onBlock;
  final VoidCallback onReportConversation;
  final VoidCallback onDeleteConversation;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final astroColors = context.astroColors;
    final conv = conversation;
    final canShowPresence =
        !isBlocked &&
        conv.isMatchActive &&
        shareOnlineStatus &&
        conv.showOnlineStatus;
    final scoreText = conv.compatibilityScore != null
        ? ' · ${conv.compatibilityScore}% Insight'
        : '';

    final String statusText;
    final Color statusColor;
    if (isBlocked) {
      statusText = 'Blocked conversation';
      statusColor = t.error;
    } else if (!conv.isMatchActive) {
      statusText = 'Unmatched · Read-only';
      statusColor = t.onSurfaceVariant;
    } else if (conv.isPeerTyping) {
      statusText = 'Typing...';
      statusColor = t.secondary;
    } else if (canShowPresence && conv.isOnline) {
      statusText = 'Online now$scoreText';
      statusColor = astroColors.success;
    } else if (canShowPresence && conv.lastSeenAt != null) {
      statusText =
          'Last seen ${Formatters.relativeTime(conv.lastSeenAt!)}$scoreText';
      statusColor = t.onSurfaceVariant;
    } else {
      statusText = conv.compatibilityScore != null
          ? '${conv.compatibilityScore}% Insight · Private 1:1'
          : 'Private 1:1 conversation';
      statusColor = t.onSurfaceVariant;
    }

    return Material(
      color: t.surface,
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.outlineVariant)),
        ),
        child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              if (showBackToChats) ...[
                Semantics(
                  button: true,
                  label: 'Back to Matches',
                  child: Material(
                    color: t.softSurface,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onBack ?? () => context.go(RoutePaths.chats),
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: 36,
                        height: 36,
                        child: Icon(
                          Icons.arrow_back_rounded,
                          size: 18,
                          color: t.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: InkWell(
                  onTap: () => context.go(
                    RoutePaths.profileDetailPath(conv.participantId),
                  ),
                  borderRadius: BorderRadius.circular(12),
                  child: Row(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Color(
                                conv.participantSeedColor,
                              ).withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                              border: Border.all(color: t.outlineVariant),
                            ),
                            child: Text(
                              conv.participantInitials,
                              style: t.labelMd(
                                Color(conv.participantSeedColor),
                              ),
                            ),
                          ),
                          if (canShowPresence && conv.isOnline)
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: astroColors.success,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: t.surface,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    conv.participantName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: t.titleMd(),
                                  ),
                                ),
                                if (conv.isParticipantVerified) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.verified_rounded,
                                    size: 15,
                                    color: t.secondary,
                                  ),
                                ],
                              ],
                            ),
                            Text(
                              statusText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.bodySm(statusColor),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: 'View compatibility',
                child: Material(
                  color: t.softSurface,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.go(
                      RoutePaths.compatibilityPath(conv.participantId),
                    ),
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(
                        Icons.auto_awesome_outlined,
                        size: 18,
                        color: t.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              PopupMenuButton<String>(
                tooltip: 'Safety and conversation options',
                icon: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: t.softSurface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.more_horiz_rounded,
                    size: 18,
                    color: t.onSurface,
                  ),
                ),
                padding: EdgeInsets.zero,
                onSelected: (action) {
                  switch (action) {
                    case 'profile':
                      context.go(
                        RoutePaths.profileDetailPath(conv.participantId),
                      );
                    case 'archive':
                      onArchiveToggle();
                    case 'unmatch':
                      onUnmatch();
                    case 'block':
                      onBlock();
                    case 'report':
                      onReportConversation();
                    case 'delete':
                      onDeleteConversation();
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'profile',
                    child: Text('View Profile'),
                  ),
                  PopupMenuItem(
                    value: 'archive',
                    child: Text(
                      conv.isArchived ? 'Unarchive Chat' : 'Archive Chat',
                    ),
                  ),
                  if (conv.isMatchActive)
                    const PopupMenuItem(
                      value: 'unmatch',
                      child: Text('Unmatch'),
                    ),
                  const PopupMenuItem(
                    value: 'block',
                    child: Text('Block User'),
                  ),
                  const PopupMenuItem(
                    value: 'report',
                    child: Text('Report Conversation'),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete Conversation'),
                  ),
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
