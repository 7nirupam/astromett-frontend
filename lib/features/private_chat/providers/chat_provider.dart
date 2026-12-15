import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/socket_service.dart';
import '../../../core/storage/session_storage.dart';
import '../../../models/app_enums.dart';
import '../../../models/user_profile.dart';
import '../../authentication/providers/auth_provider.dart';
import '../../discover/providers/discover_provider.dart';
import '../../follow/providers/follow_provider.dart';
import '../models/chat_models.dart';
import '../services/chat_permission_evaluator.dart';
import '../services/chat_repository.dart';

class ChatNotifier extends Notifier<ChatState> {
  StreamSubscription<String>? _socketSub;
  StreamSubscription<bool>? _connectionSub;

  @override
  ChatState build() {
    ref.onDispose(() {
      _socketSub?.cancel();
      _connectionSub?.cancel();
    });
    return const ChatState();
  }

  String get currentUserId =>
      ref.read(authProvider).currentUser?.id ?? 'user_self';

  /// Binds WebSocket stream listener for real-time incoming messages, typing,
  /// presence, and delivery/read acknowledgements without fabricating events.
  Future<void> connectRealtime({String channelPath = '/ws/chats'}) async {
    final socket = ref.read(socketServiceProvider);
    final token = await ref.read(sessionStorageProvider).readAccessToken();

    await _socketSub?.cancel();
    await _connectionSub?.cancel();

    _connectionSub = socket.connectionStates.listen((connected) {
      if (!ref.mounted) return;
      state = state.copyWith(isSocketConnected: connected);
    });

    _socketSub = socket.messages.listen(_handleSocketFrame);
    await socket.connect(channelPath, bearerToken: token);
    if (!ref.mounted) return;
    state = state.copyWith(isSocketConnected: socket.isConnected);
  }

  void _handleSocketFrame(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;
      final type = decoded['type'] as String?;
      final convId = decoded['conversationId'] as String?;
      if (convId == null || convId.isEmpty) return;

      switch (type) {
        case 'typing.update':
          final senderId = decoded['senderId'] as String?;
          if (senderId == currentUserId) return;
          setTypingIndicator(convId, decoded['isTyping'] == true);
        case 'presence.update':
          final online = decoded['isOnline'] == true;
          final updated = state.conversations.map((c) {
            if (c.id != convId) return c;
            return c.copyWith(
              isOnline: online,
              lastSeenAt: online ? null : DateTime.now(),
            );
          }).toList();
          state = state.copyWith(conversations: updated);
        case 'message.read':
          final updated = state.conversations.map((c) {
            if (c.id != convId) return c;
            final msgs = c.messages.map((m) {
              if (m.senderId == currentUserId &&
                  m.deliveryStatus != MessageDeliveryStatus.failed) {
                return m.copyWith(deliveryStatus: MessageDeliveryStatus.read);
              }
              return m;
            }).toList();
            return c.copyWith(messages: msgs);
          }).toList();
          state = state.copyWith(conversations: updated);
        case 'message.created':
          final senderId = decoded['senderId'] as String? ?? '';
          if (senderId == currentUserId) return;
          final serverId = decoded['id'] as String?;
          final clientId = decoded['clientMessageId'] as String?;
          final text = decoded['text'] as String? ?? '';
          if (serverId == null && text.isEmpty) return;
          final incoming = PrivateMessage(
            id: serverId ?? 'ws_${DateTime.now().microsecondsSinceEpoch}',
            conversationId: convId,
            senderId: senderId,
            text: text,
            sentAt:
                DateTime.tryParse(decoded['sentAt'] as String? ?? '') ??
                DateTime.now(),
            clientMessageId: clientId,
            deliveryStatus: MessageDeliveryStatus.delivered,
          );
          _upsertMessage(convId, incoming, incrementUnread: true);
      }
    } catch (_) {
      // Ignore malformed non-JSON transport frames cleanly.
    }
  }

  void _upsertMessage(
    String convId,
    PrivateMessage msg, {
    bool incrementUnread = false,
  }) {
    final updated = state.conversations.map((c) {
      if (c.id != convId) return c;
      final exists = c.messages.any(
        (m) =>
            m.id == msg.id ||
            (msg.clientMessageId != null &&
                m.clientMessageId == msg.clientMessageId),
      );
      if (exists) return c;
      final next = [...c.messages, msg]
        ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
      return c.copyWith(
        messages: next,
        unreadCount: incrementUnread ? c.unreadCount + 1 : c.unreadCount,
        isPeerTyping: false,
      );
    }).toList();
    state = state.copyWith(conversations: updated);
  }

  Future<void> refreshInbox() async {
    state = state.copyWith(isLoadingConversations: true, clearError: true);
    try {
      final snap = await ref.read(chatRepositoryProvider).fetchInbox();
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoadingConversations: false,
        isMediaUploadAvailable: snap.isMediaUploadAvailable,
        conversations: snap.isBackendConnected
            ? snap.conversations
            : state.conversations,
        requests: snap.isBackendConnected ? snap.requests : state.requests,
        errorMessage: snap.isBackendConnected ? null : snap.statusMessage,
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoadingConversations: false,
        errorMessage: 'Unable to sync conversations right now.',
      );
    }
  }

  /// Hydrates a deep-linked thread if it is not yet in memory.
  Future<void> loadConversation(String conversationId) async {
    if (state.conversations.any((c) => c.id == conversationId)) return;
    final conv = await ref
        .read(chatRepositoryProvider)
        .fetchConversation(conversationId);
    if (!ref.mounted || conv == null) return;
    state = state.copyWith(conversations: [conv, ...state.conversations]);
  }

  Future<void> loadOlderMessages(String conversationId) async {
    final matches = state.conversations.where((c) => c.id == conversationId);
    if (matches.isEmpty) return;
    final conv = matches.first;
    if (!conv.hasMoreMessages || conv.isLoadingHistory) return;

    state = state.copyWith(
      conversations: state.conversations
          .map(
            (c) =>
                c.id == conversationId ? c.copyWith(isLoadingHistory: true) : c,
          )
          .toList(),
    );

    final older = await ref
        .read(chatRepositoryProvider)
        .fetchOlderMessages(conversationId, cursor: conv.nextCursor);
    if (!ref.mounted) return;

    state = state.copyWith(
      conversations: state.conversations.map((c) {
        if (c.id != conversationId) return c;
        final existingIds = c.messages.map((m) => m.id).toSet();
        final uniqueOlder = older
            .where((m) => !existingIds.contains(m.id))
            .toList();
        final combined = [...uniqueOlder, ...c.messages]
          ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
        return c.copyWith(
          messages: combined,
          hasMoreMessages: older.isNotEmpty,
          isLoadingHistory: false,
        );
      }).toList(),
    );
  }

  MessagePermissionDecision checkPermissionFor(UserProfile target) {
    final follow = ref.read(followProvider);
    final hasConv = state.conversations.any(
      (c) => c.participantId == target.id,
    );
    final hasApproved = state.approvedPeerIds.contains(target.id);
    return ChatPermissionEvaluator.evaluate(
      target: target,
      isTargetFollowingCurrentUser: follow.followerIds.contains(target.id),
      isBlocked: follow.isBlocked(target.id),
      hasExistingConversation: hasConv,
      hasApprovedRequest: hasApproved,
    );
  }

  /// Opens an existing conversation or creates one if permission allows.
  String openOrCreateConversation(UserProfile target) {
    final existing = state.conversations
        .where((c) => c.participantId == target.id)
        .toList();
    if (existing.isNotEmpty) {
      markConversationRead(existing.first.id);
      return existing.first.id;
    }

    final newConv = PrivateConversation(
      id: 'conv_${target.id}',
      participantId: target.id,
      participantName: target.fullName,
      participantInitials: target.initials,
      participantSeedColor: target.avatarSeed,
      isParticipantVerified: target.isVerified,
      showOnlineStatus: target.showOnlineStatus,
      isOnline: target.isOnline,
      compatibilityScore: target.compatibilityScore > 0
          ? target.compatibilityScore
          : null,
      participantRashi: target.birthDetails.rashi ?? target.moonSign,
      matchedAt: DateTime.now(),
      messages: const [],
    );

    state = state.copyWith(
      conversations: [newConv, ...state.conversations],
      approvedPeerIds: {...state.approvedPeerIds, target.id},
    );
    return newConv.id;
  }

  void sendMessageRequest(UserProfile target, String note) {
    if (ref.read(followProvider).isBlocked(target.id)) return;
    final exists = state.requests.any(
      (r) => r.senderId == target.id && !r.isIncoming,
    );
    if (exists) return;

    final req = MessageRequest(
      id: 'req_out_${target.id}',
      senderId: target.id,
      senderName: target.fullName,
      senderInitials: target.initials,
      senderZodiac: target.zodiacSign,
      previewText: note,
      sentAt: DateTime.now(),
      isIncoming: false,
      senderCompatibilityScore: target.compatibilityScore > 0
          ? target.compatibilityScore
          : null,
    );
    state = state.copyWith(requests: [req, ...state.requests]);
  }

  void acceptMessageRequest(MessageRequest request) {
    final remaining = state.requests.where((r) => r.id != request.id).toList();
    final target = ref.read(profileByIdProvider(request.senderId));

    final conv = PrivateConversation(
      id: 'conv_${request.senderId}',
      participantId: request.senderId,
      participantName: request.senderName,
      participantInitials: request.senderInitials,
      participantSeedColor: target?.avatarSeed ?? 0xFF5F259F,
      isParticipantVerified: target?.isVerified ?? false,
      showOnlineStatus: target?.showOnlineStatus ?? false,
      isOnline: target?.isOnline ?? false,
      compatibilityScore: target != null && target.compatibilityScore > 0
          ? target.compatibilityScore
          : request.senderCompatibilityScore,
      participantRashi: target?.birthDetails.rashi ?? target?.moonSign,
      unreadCount: 1,
      messages: [
        PrivateMessage(
          id: 'm_req_${request.id}',
          conversationId: 'conv_${request.senderId}',
          senderId: request.senderId,
          text: request.previewText,
          sentAt: request.sentAt,
          deliveryStatus: MessageDeliveryStatus.delivered,
        ),
      ],
    );

    state = state.copyWith(
      requests: remaining,
      approvedPeerIds: {...state.approvedPeerIds, request.senderId},
      conversations: [conv, ...state.conversations],
    );
  }

  void declineMessageRequest(String requestId) {
    state = state.copyWith(
      requests: state.requests.where((r) => r.id != requestId).toList(),
    );
  }

  Future<String?> sendMessage({
    required String conversationId,
    required String text,
    String? attachmentName,
    String? attachmentMimeType,
    int? attachmentSizeBytes,
    Uint8List? localAttachmentBytes,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty && attachmentName == null) return null;

    final matches = state.conversations.where((c) => c.id == conversationId);
    if (matches.isEmpty) return 'Conversation not found.';
    final conv = matches.first;

    if (!conv.isMatchActive ||
        ref.read(followProvider).isBlocked(conv.participantId)) {
      return 'Messaging is disabled for this conversation.';
    }

    final clientMsgId = 'cli_${DateTime.now().microsecondsSinceEpoch}';
    final optimistic = PrivateMessage(
      id: clientMsgId,
      clientMessageId: clientMsgId,
      conversationId: conversationId,
      senderId: currentUserId,
      text: trimmed,
      sentAt: DateTime.now(),
      attachmentName: attachmentName,
      attachmentMimeType: attachmentMimeType,
      attachmentSizeBytes: attachmentSizeBytes,
      localAttachmentBytes: localAttachmentBytes,
      deliveryStatus: MessageDeliveryStatus.sending,
    );

    // Zero fake typing indicators; zero optimistic fake delivery status.
    state = state.copyWith(
      conversations: state.conversations.map((c) {
        if (c.id != conversationId) return c;
        return c.copyWith(messages: [...c.messages, optimistic], unreadCount: 0);
      }).toList(),
      clearError: true,
    );

    final socket = ref.read(socketServiceProvider);
    if (socket.isConnected) {
      socket.send(
        jsonEncode({
          'type': 'message.created',
          'conversationId': conversationId,
          'clientMessageId': clientMsgId,
          'senderId': currentUserId,
          'text': trimmed,
        }),
      );
    }

    final ack = await ref.read(chatRepositoryProvider).sendMessage(
          conversationId: conversationId,
          clientMessageId: clientMsgId,
          text: trimmed,
          attachmentName: attachmentName,
          attachmentMimeType: attachmentMimeType,
          attachmentSizeBytes: attachmentSizeBytes,
        );
    if (!ref.mounted) return ack.errorMessage;

    state = state.copyWith(
      conversations: state.conversations.map((c) {
        if (c.id != conversationId) return c;
        final nextMessages = c.messages.map((m) {
          if (m.clientMessageId != clientMsgId) return m;
          return m.copyWith(
            id: ack.serverMessageId ?? m.id,
            sentAt: ack.serverSentAt ?? m.sentAt,
            deliveryStatus: ack.status,
          );
        }).toList();
        return c.copyWith(messages: nextMessages);
      }).toList(),
      errorMessage: ack.errorMessage,
    );
    return ack.errorMessage;
  }

  Future<String?> retryMessage({
    required String conversationId,
    required String messageId,
  }) async {
    final convs = state.conversations.where((c) => c.id == conversationId);
    if (convs.isEmpty) return 'Conversation not found.';
    final msgs = convs.first.messages.where((m) => m.id == messageId);
    if (msgs.isEmpty) return null;
    final msg = msgs.first;

    state = state.copyWith(
      conversations: state.conversations.map((c) {
        if (c.id != conversationId) return c;
        return c.copyWith(
          messages: c.messages
              .map(
                (m) => m.id == messageId
                    ? m.copyWith(deliveryStatus: MessageDeliveryStatus.sending)
                    : m,
              )
              .toList(),
        );
      }).toList(),
      clearError: true,
    );

    final ack = await ref.read(chatRepositoryProvider).sendMessage(
          conversationId: conversationId,
          clientMessageId: msg.clientMessageId ?? msg.id,
          text: msg.text,
          attachmentName: msg.attachmentName,
          attachmentMimeType: msg.attachmentMimeType,
          attachmentSizeBytes: msg.attachmentSizeBytes,
        );
    if (!ref.mounted) return ack.errorMessage;

    state = state.copyWith(
      conversations: state.conversations.map((c) {
        if (c.id != conversationId) return c;
        return c.copyWith(
          messages: c.messages
              .map(
                (m) => m.id == messageId
                    ? m.copyWith(
                        id: ack.serverMessageId ?? m.id,
                        sentAt: ack.serverSentAt ?? m.sentAt,
                        deliveryStatus: ack.status,
                      )
                    : m,
              )
              .toList(),
        );
      }).toList(),
      errorMessage: ack.errorMessage,
    );
    return ack.errorMessage;
  }

  void setTypingIndicator(String conversationId, bool isTyping) {
    final updated = state.conversations
        .map(
          (c) =>
              c.id == conversationId ? c.copyWith(isPeerTyping: isTyping) : c,
        )
        .toList();
    state = state.copyWith(conversations: updated);
  }

  void markConversationRead(String conversationId) {
    final updated = state.conversations
        .map((c) => c.id == conversationId ? c.copyWith(unreadCount: 0) : c)
        .toList();
    state = state.copyWith(conversations: updated);
    ref.read(chatRepositoryProvider).markConversationRead(conversationId);
  }

  Future<void> unmatchConversation(String conversationId) async {
    await ref.read(chatRepositoryProvider).unmatchConversation(conversationId);
    if (!ref.mounted) return;
    state = state.copyWith(
      conversations: state.conversations
          .map(
            (c) => c.id == conversationId
                ? c.copyWith(isMatchActive: false, isPeerTyping: false)
                : c,
          )
          .toList(),
    );
  }

  Future<void> reportMessage({
    required String conversationId,
    required String messageId,
    required String participantId,
    required String reason,
  }) async {
    await ref
        .read(chatRepositoryProvider)
        .reportItem(
          targetUserId: participantId,
          reason: reason,
          messageId: messageId,
        );
    if (!ref.mounted) return;
    ref.read(followProvider.notifier).reportUser(participantId);
    state = state.copyWith(
      reportedMessageIds: {...state.reportedMessageIds, messageId},
      conversations: state.conversations.map((c) {
        if (c.id != conversationId) return c;
        return c.copyWith(
          messages: c.messages
              .map(
                (m) => m.id == messageId ? m.copyWith(reportedBySelf: true) : m,
              )
              .toList(),
        );
      }).toList(),
    );
  }

  void toggleArchive(String conversationId) {
    final updated = state.conversations
        .map(
          (c) => c.id == conversationId
              ? c.copyWith(isArchived: !c.isArchived)
              : c,
        )
        .toList();
    state = state.copyWith(conversations: updated);
  }

  void deleteConversation(String conversationId) {
    state = state.copyWith(
      conversations: state.conversations
          .where((c) => c.id != conversationId)
          .toList(),
    );
  }

  void updatePrivacySettings({
    MessagingPermission? permission,
    bool? shareOnlineStatus,
    bool? showReadReceipts,
    bool? allowAttachments,
  }) {
    state = state.copyWith(
      myMessagingPermission: permission,
      shareOnlineStatus: shareOnlineStatus,
      showReadReceipts: showReadReceipts,
      allowAttachments: allowAttachments,
    );
  }
}

final chatProvider = NotifierProvider<ChatNotifier, ChatState>(
  ChatNotifier.new,
);
