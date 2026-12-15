import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/theme/astromett_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/widgets/editorial_header.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../models/chat_models.dart';
import '../providers/chat_provider.dart';
import 'private_chat_screen.dart';

class ConversationListScreen extends ConsumerStatefulWidget {
  const ConversationListScreen({super.key});

  @override
  ConsumerState<ConversationListScreen> createState() =>
      _ConversationListScreenState();
}

class _ConversationListScreenState
    extends ConsumerState<ConversationListScreen> {
  int _selectedTab = 0;
  String _search = '';
  String? _selectedConversationId;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final astroColors = context.astroColors;
    final chat = ref.watch(chatProvider);
    final isDesktop = Responsive.isDesktop(context);
    final isMobile = Responsive.isMobile(context);

    final activeConversations = chat.conversations.where((conv) {
      if (_search.isEmpty) return true;
      return conv.participantName.toLowerCase().contains(_search.toLowerCase());
    }).toList();

    final hasAnyData =
        chat.conversations.isNotEmpty || chat.requests.isNotEmpty;

    PrivateConversation? selectedConv;
    if (activeConversations.isNotEmpty) {
      selectedConv = activeConversations.firstWhere(
        (item) => item.id == _selectedConversationId,
        orElse: () => activeConversations.first,
      );
    }

    final settingsButton = OutlinedButton.icon(
      onPressed: () => context.go(RoutePaths.chatSettings),
      style: OutlinedButton.styleFrom(
        foregroundColor: t.primary,
        backgroundColor: t.surface,
        side: BorderSide(color: t.outlineVariant),
        shape: const StadiumBorder(),
      ),
      icon: const Icon(Icons.tune_rounded, size: 17),
      label: const Text('Chat Settings'),
    );

    if (!hasAnyData) {
      return ColoredBox(
        color: t.background,
        child: Column(
          children: [
            if (isMobile)
              EditorialContextualHeader(
                tokens: t,
                backTooltip: 'Back to Home',
                onBack: () => context.canPop()
                    ? context.pop()
                    : context.go(RoutePaths.home),
                title: 'Private Chats',
                trailing: IconButton(
                  tooltip: 'Chat Settings',
                  onPressed: () => context.go(RoutePaths.chatSettings),
                  icon: Icon(Icons.tune_rounded, color: t.primary),
                ),
              ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!isMobile) ...[
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Private Chats', style: t.headlineLg()),
                                    const SizedBox(height: 4),
                                    Text(
                                      'One-to-one conversations, visible only to you and the other person.',
                                      style: t.bodySm(),
                                    ),
                                  ],
                                ),
                              ),
                              settingsButton,
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                        _InboxTabs(
                          tokens: t,
                          selectedTab: _selectedTab,
                          chatCount: 0,
                          requestCount: 0,
                          onSelect: (i) => setState(() => _selectedTab = i),
                        ),
                        const SizedBox(height: 20),
                        Expanded(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 460),
                              child: EditorialSurfaceCard(
                                tokens: t,
                                radius: 24,
                                padding: const EdgeInsets.all(24),
                                child: _selectedTab == 1
                                    ? Column(
                                        mainAxisSize: MainAxisSize.min,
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
                                          Text(
                                            'No message requests.',
                                            style: t.headlineSm(),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            'Requests appear here when a member outside your messaging preference asks to connect.',
                                            textAlign: TextAlign.center,
                                            style: t.bodySm(),
                                          ),
                                          const SizedBox(height: 16),
                                          settingsButton,
                                        ],
                                      )
                                    : Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          CircleAvatar(
                                            radius: 24,
                                            backgroundColor: t.primaryContainer,
                                            child: Icon(
                                              Icons.chat_bubble_outline_rounded,
                                              color: t.primary,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            'Your conversations will appear here.',
                                            textAlign: TextAlign.center,
                                            style: t.headlineSm(),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            'Explore profiles and send a message request when allowed by privacy rules.',
                                            textAlign: TextAlign.center,
                                            style: t.bodySm(),
                                          ),
                                          const SizedBox(height: 16),
                                          ElevatedButton(
                                            onPressed: () =>
                                                context.go(RoutePaths.discover),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: t.primary,
                                              foregroundColor: t.onPrimary,
                                              shape: const StadiumBorder(),
                                            ),
                                            child: const Text('Explore Discover'),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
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

    final leftPane = Container(
      width: isDesktop ? 360 : null,
      decoration: isDesktop
          ? BoxDecoration(
              border: Border(right: BorderSide(color: t.outlineVariant)),
            )
          : null,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isDesktop && !isMobile) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text('Private Chats', style: t.headlineMd()),
                      ),
                      settingsButton,
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                _InboxTabs(
                  tokens: t,
                  selectedTab: _selectedTab,
                  chatCount: chat.conversations.length,
                  requestCount: chat.requests.length,
                  onSelect: (i) => setState(() => _selectedTab = i),
                ),
                if (_selectedTab == 0) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _search = v.trim()),
                    style: t.bodyMd(t.onSurface),
                    decoration: InputDecoration(
                      hintText: 'Search conversations...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 19),
                      suffixIcon: _search.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _search = '');
                              },
                              icon: const Icon(Icons.close_rounded, size: 18),
                            )
                          : null,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: _selectedTab == 1
                ? _RequestsListPane(
                    tokens: t,
                    requests: chat.requests,
                    onAccepted: () => setState(() => _selectedTab = 0),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                    itemCount: activeConversations.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final conv = activeConversations[index];
                      final isSelected =
                          isDesktop && selectedConv?.id == conv.id;
                      final last = conv.lastMessage;
                      final showOnline =
                          chat.shareOnlineStatus &&
                          conv.showOnlineStatus &&
                          conv.isOnline &&
                          conv.isMatchActive;

                      return EditorialSurfaceCard(
                        tokens: t,
                        radius: 18,
                        hasShadow: false,
                        backgroundColor: isSelected
                            ? t.primaryContainer.withValues(alpha: 0.45)
                            : t.surface,
                        borderColor: isSelected ? t.primary : t.outlineVariant,
                        padding: const EdgeInsets.all(12),
                        onTap: () {
                          ref
                              .read(chatProvider.notifier)
                              .markConversationRead(conv.id);
                          if (isDesktop) {
                            setState(() => _selectedConversationId = conv.id);
                          } else {
                            context.go(RoutePaths.chatThreadPath(conv.id));
                          }
                        },
                        child: Row(
                          children: [
                            Stack(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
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
                                    style: t.labelLg(
                                      Color(conv.participantSeedColor),
                                    ),
                                  ),
                                ),
                                if (showOnline)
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
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          conv.participantName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: t.titleMd(),
                                        ),
                                      ),
                                      if (last != null) ...[
                                        const SizedBox(width: 6),
                                        Text(
                                          Formatters.time12h(last.sentAt),
                                          style: t.labelSm(
                                            t.onSurfaceVariant,
                                            true,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          conv.isPeerTyping
                                              ? 'Typing...'
                                              : (last?.text ??
                                                    'No messages yet'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: t.bodySm(
                                            conv.isPeerTyping
                                                ? t.secondary
                                                : t.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                      if (conv.unreadCount > 0)
                                        Container(
                                          margin: const EdgeInsets.only(
                                            left: 6,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: t.primary,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            '${conv.unreadCount}',
                                            style: t.labelSm(t.onPrimary, true),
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
                    },
                  ),
          ),
        ],
      ),
    );

    if (!isDesktop) {
      return ColoredBox(
        color: t.background,
        child: Column(
          children: [
            if (isMobile)
              EditorialContextualHeader(
                tokens: t,
                backTooltip: 'Back to Home',
                onBack: () => context.canPop()
                    ? context.pop()
                    : context.go(RoutePaths.home),
                title: 'Private Chats',
                trailing: IconButton(
                  tooltip: 'Chat Settings',
                  onPressed: () => context.go(RoutePaths.chatSettings),
                  icon: Icon(Icons.tune_rounded, color: t.primary),
                ),
              ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: leftPane,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ColoredBox(
      color: t.background,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Private Chats', style: t.headlineLg()),
                      const SizedBox(height: 4),
                      Text(
                        'One-to-one conversations, visible only to you and the other person.',
                        style: t.bodySm(),
                      ),
                    ],
                  ),
                ),
                settingsButton,
              ],
            ),
            const SizedBox(height: 18),
            Expanded(
              child: EditorialSurfaceCard(
                tokens: t,
                radius: 24,
                padding: EdgeInsets.zero,
                child: Row(
                  children: [
                    leftPane,
                    Expanded(
                      child: selectedConv != null
                          ? ClipRRect(
                              borderRadius: const BorderRadius.horizontal(
                                right: Radius.circular(23),
                              ),
                              child: PrivateChatPane(conversation: selectedConv),
                            )
                          : Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 28,
                                    color: t.onSurfaceVariant,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Select a conversation',
                                    style: t.titleMd(),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Choose a private 1:1 thread from the left panel.',
                                    style: t.bodySm(),
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InboxTabs extends StatelessWidget {
  const _InboxTabs({
    required this.tokens,
    required this.selectedTab,
    required this.chatCount,
    required this.requestCount,
    required this.onSelect,
  });

  final EditorialTokens tokens;
  final int selectedTab;
  final int chatCount;
  final int requestCount;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final chatsLabel = chatCount > 0 ? 'Chats ($chatCount)' : 'Chats';
    final reqLabel = requestCount > 0
        ? 'Message Requests ($requestCount)'
        : 'Message Requests';

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.softSurface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: t.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: _PillTab(
              tokens: t,
              label: chatsLabel,
              selected: selectedTab == 0,
              onTap: () => onSelect(0),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _PillTab(
              tokens: t,
              label: reqLabel,
              selected: selectedTab == 1,
              onTap: () => onSelect(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _PillTab extends StatelessWidget {
  const _PillTab({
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
      color: selected ? tokens.primary : Colors.transparent,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.labelMd(
                selected ? tokens.onPrimary : tokens.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RequestsListPane extends ConsumerWidget {
  const _RequestsListPane({
    required this.tokens,
    required this.requests,
    required this.onAccepted,
  });

  final EditorialTokens tokens;
  final List<MessageRequest> requests;
  final VoidCallback onAccepted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = tokens;
    if (requests.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text('No message requests.', style: t.bodyMd()),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: requests.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final req = requests[i];
        return EditorialSurfaceCard(
          tokens: t,
          radius: 18,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: t.primaryContainer,
                    child: Text(req.senderInitials, style: t.labelMd(t.primary)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      req.senderName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleMd(),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: t.secondaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      req.isIncoming ? 'Incoming' : 'Sent',
                      style: t.labelSm(t.secondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(req.previewText, style: t.bodySm()),
              if (req.isIncoming) ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => ref
                          .read(chatProvider.notifier)
                          .declineMessageRequest(req.id),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: t.onSurface,
                        side: BorderSide(color: t.outlineVariant),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Decline'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        ref
                            .read(chatProvider.notifier)
                            .acceptMessageRequest(req);
                        onAccepted();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: t.primary,
                        foregroundColor: t.onPrimary,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Accept'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
