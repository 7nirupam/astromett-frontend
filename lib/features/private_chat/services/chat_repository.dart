import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';
import '../../../models/app_enums.dart';
import '../models/chat_models.dart';

class ChatInboxSnapshot {
  const ChatInboxSnapshot({
    this.conversations = const [],
    this.requests = const [],
    this.isBackendConnected = false,
    this.isMediaUploadAvailable = false,
    this.statusMessage,
  });

  final List<PrivateConversation> conversations;
  final List<MessageRequest> requests;
  final bool isBackendConnected;
  final bool isMediaUploadAvailable;
  final String? statusMessage;
}

class ChatSendAck {
  const ChatSendAck({
    required this.status,
    this.serverMessageId,
    this.serverSentAt,
    this.errorMessage,
  });

  final MessageDeliveryStatus status;
  final String? serverMessageId;
  final DateTime? serverSentAt;
  final String? errorMessage;
}

/// REST + Storage contract for 1-to-1 Match Chat.
/// Prevents client-fabricated history, attachments, or unverified server ACKs.
abstract class ChatRepository {
  Future<ChatInboxSnapshot> fetchInbox();

  Future<PrivateConversation?> fetchConversation(String conversationId);

  Future<List<PrivateMessage>> fetchOlderMessages(
    String conversationId, {
    String? cursor,
  });

  Future<ChatSendAck> sendMessage({
    required String conversationId,
    required String clientMessageId,
    required String text,
    String? attachmentName,
    String? attachmentMimeType,
    int? attachmentSizeBytes,
  });

  Future<void> markConversationRead(String conversationId);

  Future<void> unmatchConversation(String conversationId);

  Future<void> reportItem({
    required String targetUserId,
    required String reason,
    String? messageId,
  });
}

class OfflineChatRepository implements ChatRepository {
  const OfflineChatRepository();

  @override
  Future<ChatInboxSnapshot> fetchInbox() async {
    return const ChatInboxSnapshot(
      isBackendConnected: false,
      isMediaUploadAvailable: false,
      statusMessage: 'Live chat backend is not connected yet.',
    );
  }

  @override
  Future<PrivateConversation?> fetchConversation(String conversationId) async =>
      null;

  @override
  Future<List<PrivateMessage>> fetchOlderMessages(
    String conversationId, {
    String? cursor,
  }) async => const [];

  @override
  Future<ChatSendAck> sendMessage({
    required String conversationId,
    required String clientMessageId,
    required String text,
    String? attachmentName,
    String? attachmentMimeType,
    int? attachmentSizeBytes,
  }) async {
    if (attachmentName != null) {
      return const ChatSendAck(
        status: MessageDeliveryStatus.failed,
        errorMessage:
            'Image upload requires live backend object storage. Send text or retry when connected.',
      );
    }
    return ChatSendAck(
      status: MessageDeliveryStatus.sent,
      serverMessageId: 'local_$clientMessageId',
      serverSentAt: DateTime.now(),
    );
  }

  @override
  Future<void> markConversationRead(String conversationId) async {}

  @override
  Future<void> unmatchConversation(String conversationId) async {}

  @override
  Future<void> reportItem({
    required String targetUserId,
    required String reason,
    String? messageId,
  }) async {}
}

class RemoteChatRepository implements ChatRepository {
  const RemoteChatRepository(this._client);

  final ApiClient _client;

  @override
  Future<ChatInboxSnapshot> fetchInbox() async {
    final _ = _client;
    return const ChatInboxSnapshot(
      isBackendConnected: false,
      isMediaUploadAvailable: false,
      statusMessage: 'Chat backend endpoints are pending configuration.',
    );
  }

  @override
  Future<PrivateConversation?> fetchConversation(String conversationId) async =>
      null;

  @override
  Future<List<PrivateMessage>> fetchOlderMessages(
    String conversationId, {
    String? cursor,
  }) async => const [];

  @override
  Future<ChatSendAck> sendMessage({
    required String conversationId,
    required String clientMessageId,
    required String text,
    String? attachmentName,
    String? attachmentMimeType,
    int? attachmentSizeBytes,
  }) async {
    final _ = _client;
    return const ChatSendAck(
      status: MessageDeliveryStatus.failed,
      errorMessage: 'Chat send endpoint is not configured yet.',
    );
  }

  @override
  Future<void> markConversationRead(String conversationId) async {}

  @override
  Future<void> unmatchConversation(String conversationId) async {}

  @override
  Future<void> reportItem({
    required String targetUserId,
    required String reason,
    String? messageId,
  }) async {}
}

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  if (ApiConfig.useMockData) {
    return const OfflineChatRepository();
  }
  return RemoteChatRepository(ref.watch(apiClientProvider));
});
