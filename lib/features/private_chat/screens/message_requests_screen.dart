import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/responsive.dart';
import '../../../models/app_enums.dart';
import '../../../shared/widgets/editorial_header.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../providers/chat_provider.dart';

class MessageRequestsScreen extends ConsumerWidget {
  const MessageRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = EditorialTokens.of(context);
    final chat = ref.watch(chatProvider);
    final isMobile = Responsive.isMobile(context);

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: 'Back to Chats',
            onBack: () => context.canPop()
                ? context.pop()
                : context.go(RoutePaths.chats),
            title: 'Message Requests',
            horizontalPadding: isMobile ? 16 : 24,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 16 : 24,
                20,
                isMobile ? 16 : 24,
                32,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: chat.requests.isEmpty
                      ? EditorialSurfaceCard(
                          tokens: t,
                          radius: 24,
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: t.softSurface,
                                child: Icon(
                                  Icons.mark_chat_read_outlined,
                                  color: t.primary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text('No message requests', style: t.headlineSm()),
                              const SizedBox(height: 4),
                              Text(
                                'Requests appear here when someone outside your messaging rule asks to connect.',
                                textAlign: TextAlign.center,
                                style: t.bodySm(),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          children: [
                            for (final req in chat.requests) ...[
                              EditorialSurfaceCard(
                                tokens: t,
                                radius: 20,
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 20,
                                          backgroundColor: t.primaryContainer,
                                          child: Text(
                                            req.senderInitials,
                                            style: t.labelLg(t.primary),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                req.senderName,
                                                style: t.titleMd(),
                                              ),
                                              Text(
                                                req.senderZodiac,
                                                style: t.bodySm(),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: t.secondaryContainer,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            req.isIncoming ? 'Incoming' : 'Sent',
                                            style: t.labelSm(t.secondary),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(req.previewText, style: t.bodyMd()),
                                    if (req.isIncoming) ...[
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          TextButton(
                                            onPressed: () => ref
                                                .read(chatProvider.notifier)
                                                .declineMessageRequest(req.id),
                                            child: const Text('Decline'),
                                          ),
                                          const SizedBox(width: 8),
                                          ElevatedButton(
                                            onPressed: () => ref
                                                .read(chatProvider.notifier)
                                                .acceptMessageRequest(req),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: t.primary,
                                              foregroundColor: t.onPrimary,
                                              shape: const StadiumBorder(),
                                            ),
                                            child: const Text('Accept & Chat'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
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
}

class ChatSettingsScreen extends ConsumerWidget {
  const ChatSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = EditorialTokens.of(context);
    final chat = ref.watch(chatProvider);
    final notifier = ref.read(chatProvider.notifier);
    final isMobile = Responsive.isMobile(context);

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: 'Back to Chats',
            onBack: () => context.canPop()
                ? context.pop()
                : context.go(RoutePaths.chats),
            title: 'Chat & Messaging Privacy',
            horizontalPadding: isMobile ? 16 : 24,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 16 : 24,
                20,
                isMobile ? 16 : 24,
                32,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      EditorialSurfaceCard(
                        tokens: t,
                        radius: 24,
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Who can message you directly?',
                              style: t.headlineSm(),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Following someone never automatically bypasses this rule.',
                              style: t.bodySm(),
                            ),
                            const SizedBox(height: 10),
                            RadioGroup<MessagingPermission>(
                              groupValue: chat.myMessagingPermission,
                              onChanged: (v) {
                                if (v != null) {
                                  notifier.updatePrivacySettings(permission: v);
                                }
                              },
                              child: const Column(
                                children: [
                                  RadioListTile<MessagingPermission>(
                                    contentPadding: EdgeInsets.zero,
                                    value: MessagingPermission.everyone,
                                    title: Text('Everyone on Astromett'),
                                    subtitle: Text(
                                      'Any verified member can start a 1-to-1 chat',
                                    ),
                                  ),
                                  RadioListTile<MessagingPermission>(
                                    contentPadding: EdgeInsets.zero,
                                    value: MessagingPermission.followedUsers,
                                    title: Text('Users I follow'),
                                    subtitle: Text(
                                      'Recommended for serious matchmaking privacy',
                                    ),
                                  ),
                                  RadioListTile<MessagingPermission>(
                                    contentPadding: EdgeInsets.zero,
                                    value: MessagingPermission.approvedRequests,
                                    title: Text('Approved message requests only'),
                                    subtitle: Text(
                                      'Every new chat requires your approval first',
                                    ),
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
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            SwitchListTile(
                              value: chat.shareOnlineStatus,
                              title: const Text('Show online presence'),
                              subtitle: const Text(
                                'Visible only in authorized 1-to-1 chats',
                              ),
                              onChanged: (v) => notifier.updatePrivacySettings(
                                shareOnlineStatus: v,
                              ),
                            ),
                            Divider(height: 1, color: t.outlineVariant),
                            SwitchListTile(
                              value: chat.showReadReceipts,
                              title: const Text('Read receipts'),
                              subtitle: const Text(
                                'Show delivered and read indicators',
                              ),
                              onChanged: (v) => notifier.updatePrivacySettings(
                                showReadReceipts: v,
                              ),
                            ),
                            Divider(height: 1, color: t.outlineVariant),
                            SwitchListTile(
                              value: chat.allowAttachments,
                              title: const Text('Allow photo attachments'),
                              onChanged: (v) => notifier.updatePrivacySettings(
                                allowAttachments: v,
                              ),
                            ),
                          ],
                        ),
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
}
