import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../authentication/providers/auth_provider.dart';
import '../../follow/providers/follow_provider.dart';
import '../models/chat_models.dart';
import '../providers/chat_provider.dart';
import '../widgets/match_chat_bubble.dart';
import '../widgets/match_chat_composer.dart';
import '../widgets/match_chat_header.dart';

class PrivateChatScreen extends ConsumerStatefulWidget {
  const PrivateChatScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  ConsumerState<PrivateChatScreen> createState() => _PrivateChatScreenState();
}

class _PrivateChatScreenState extends ConsumerState<PrivateChatScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() async {
      await ref
          .read(chatProvider.notifier)
          .loadConversation(widget.conversationId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final chat = ref.watch(chatProvider);
    final matches = chat.conversations
        .where((c) => c.id == widget.conversationId)
        .toList();

    if (matches.isEmpty) {
      return Scaffold(
        backgroundColor: t.background,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: EditorialSurfaceCard(
                tokens: t,
                radius: 24,
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: t.softSurface,
                      child: Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: t.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Conversation not found.', style: t.headlineSm()),
                    const SizedBox(height: 6),
                    Text(
                      'This conversation may have been archived, unmatched, or removed.',
                      textAlign: TextAlign.center,
                      style: t.bodySm(),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.go(RoutePaths.chats),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: t.primary,
                        foregroundColor: t.onPrimary,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Back to Chats'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: t.background,
      body: PrivateChatPane(
        conversation: matches.first,
        showBackToChats: true,
        onBack: () => context.go(RoutePaths.chats),
      ),
    );
  }
}

/// Shared 1:1 thread pane used both in standalone mobile route and desktop split view.
class PrivateChatPane extends ConsumerWidget {
  const PrivateChatPane({
    super.key,
    required this.conversation,
    this.showBackToChats = false,
    this.onBack,
  });

  final PrivateConversation conversation;
  final bool showBackToChats;
  final VoidCallback? onBack;

  Future<void> _showReportDialog(
    BuildContext context,
    WidgetRef ref, {
    String? messageId,
  }) async {
    const reasons = [
      'Unsolicited spam or scam',
      'Disrespectful or harassing language',
      'Suspected fake profile',
      'Safety concern',
    ];
    var selected = reasons.first;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            messageId != null ? 'Report message' : 'Report conversation',
          ),
          content: RadioGroup<String>(
            groupValue: selected,
            onChanged: (v) {
              if (v != null) setDialogState(() => selected = v);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: reasons
                  .map(
                    (r) => RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      value: r,
                      title: Text(r),
                    ),
                  )
                  .toList(),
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
      ),
    );

    if (confirmed != true || !context.mounted) return;
    if (messageId != null) {
      await ref
          .read(chatProvider.notifier)
          .reportMessage(
            conversationId: conversation.id,
            messageId: messageId,
            participantId: conversation.participantId,
            reason: selected,
          );
    } else {
      ref.read(followProvider.notifier).reportUser(conversation.participantId);
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report submitted to safety team.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = EditorialTokens.of(context);
    final conv = conversation;
    final follow = ref.watch(followProvider);
    final chat = ref.watch(chatProvider);
    final currentUser = ref.watch(authProvider).currentUser;
    final currentUserId = currentUser?.id ?? 'user_self';
    final isBlocked = follow.isBlocked(conv.participantId);

    final String? matchContextBanner;
    if (conv.matchedAt != null &&
        conv.participantRashi != null &&
        currentUser?.birthDetails.rashi != null) {
      matchContextBanner =
          'Matched ${Formatters.shortDate(conv.matchedAt!)} · ${currentUser!.birthDetails.rashi} × ${conv.participantRashi}';
    } else if (conv.matchedAt != null) {
      matchContextBanner = 'Matched ${Formatters.shortDate(conv.matchedAt!)}';
    } else {
      matchContextBanner = null;
    }

    return Column(
      children: [
        MatchChatHeader(
          tokens: t,
          conversation: conv,
          isBlocked: isBlocked,
          shareOnlineStatus: chat.shareOnlineStatus,
          showBackToChats: showBackToChats,
          onBack: onBack,
          onArchiveToggle: () =>
              ref.read(chatProvider.notifier).toggleArchive(conv.id),
          onUnmatch: () async {
            final ok = await showConfirmDialog(
              context,
              title: 'Unmatch ${conv.participantName}?',
              message:
                  'Neither of you will be able to continue messaging in this conversation.',
              confirmLabel: 'Unmatch',
              destructive: true,
            );
            if (ok == true) {
              await ref
                  .read(chatProvider.notifier)
                  .unmatchConversation(conv.id);
            }
          },
          onBlock: () async {
            final ok = await showConfirmDialog(
              context,
              title: 'Block ${conv.participantName}?',
              message:
                  'Blocked users cannot send or continue private conversations.',
              confirmLabel: 'Block User',
              destructive: true,
            );
            if (ok == true) {
              ref.read(followProvider.notifier).blockUser(conv.participantId);
            }
          },
          onReportConversation: () => _showReportDialog(context, ref),
          onDeleteConversation: () async {
            final ok = await showConfirmDialog(
              context,
              title: 'Delete conversation?',
              message:
                  'This removes the local thread from your conversation list.',
              confirmLabel: 'Delete',
              destructive: true,
            );
            if (ok == true) {
              ref.read(chatProvider.notifier).deleteConversation(conv.id);
              if (showBackToChats && context.mounted) {
                context.go(RoutePaths.chats);
              }
            }
          },
        ),
        Expanded(
          child: ColoredBox(
            color: t.background,
            child: conv.messages.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 380),
                        child: EditorialSurfaceCard(
                          tokens: t,
                          radius: 24,
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (matchContextBanner != null) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: t.softSurface,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    matchContextBanner,
                                    style: t.bodySm(),
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              Icon(
                                Icons.lock_outline_rounded,
                                color: t.primary,
                                size: 26,
                              ),
                              const SizedBox(height: 10),
                              Text('Private 1:1 space', style: t.titleMd()),
                              const SizedBox(height: 4),
                              Text(
                                'Start a respectful conversation with ${conv.participantName}. Only approved participants can view messages.',
                                textAlign: TextAlign.center,
                                style: t.bodySm(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    itemCount:
                        conv.messages.length +
                        (conv.hasMoreMessages ? 1 : 0) +
                        (matchContextBanner != null ? 1 : 0),
                    itemBuilder: (context, index) {
                      var cursor = index;
                      if (conv.hasMoreMessages) {
                        if (cursor == 0) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: TextButton(
                                onPressed: conv.isLoadingHistory
                                    ? null
                                    : () => ref
                                          .read(chatProvider.notifier)
                                          .loadOlderMessages(conv.id),
                                child: Text(
                                  conv.isLoadingHistory
                                      ? 'Loading older messages...'
                                      : 'Load older messages',
                                ),
                              ),
                            ),
                          );
                        }
                        cursor--;
                      }
                      if (matchContextBanner != null) {
                        if (cursor == 0) {
                          return Center(
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: t.softSurface,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                matchContextBanner,
                                style: t.bodySm(),
                              ),
                            ),
                          );
                        }
                        cursor--;
                      }

                      final msg = conv.messages[cursor];
                      final isMe =
                          msg.senderId == currentUserId ||
                          msg.senderId == 'user_self';
                      return MatchChatBubble(
                        tokens: t,
                        message: msg,
                        isMe: isMe,
                        showReadReceipts: chat.showReadReceipts,
                        onRetry: () => ref
                            .read(chatProvider.notifier)
                            .retryMessage(
                              conversationId: conv.id,
                              messageId: msg.id,
                            ),
                        onReportMessage: () => _showReportDialog(
                          context,
                          ref,
                          messageId: msg.id,
                        ),
                      );
                    },
                  ),
          ),
        ),
        MatchChatComposer(
          tokens: t,
          isBlocked: isBlocked,
          isMatchActive: conv.isMatchActive,
          allowAttachments: chat.allowAttachments,
          showStarterPrompts: conv.messages.length < 3,
          onUnblock: () =>
              ref.read(followProvider.notifier).unblockUser(conv.participantId),
          onSend: ({required text, attachment}) {
            return ref.read(chatProvider.notifier).sendMessage(
                  conversationId: conv.id,
                  text: text,
                  attachmentName: attachment?.name,
                  attachmentMimeType: attachment?.mimeType,
                  attachmentSizeBytes: attachment?.sizeBytes,
                  localAttachmentBytes: attachment?.bytes,
                );
          },
        ),
      ],
    );
  }
}
