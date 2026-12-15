import 'dart:typed_data';
import '../../../models/app_enums.dart';

class PrivateMessage {
  const PrivateMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.text,
    required this.sentAt,
    this.clientMessageId,
    this.attachmentName,
    this.attachmentUrl,
    this.attachmentMimeType,
    this.attachmentSizeBytes,
    this.localAttachmentBytes,
    this.deliveryStatus = MessageDeliveryStatus.sent,
    this.reportedBySelf = false,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String text;
  final DateTime sentAt;
  final String? clientMessageId;
  final String? attachmentName;
  final String? attachmentUrl;
  final String? attachmentMimeType;
  final int? attachmentSizeBytes;
  final Uint8List? localAttachmentBytes;
  final MessageDeliveryStatus deliveryStatus;
  final bool reportedBySelf;

  PrivateMessage copyWith({
    String? id,
    MessageDeliveryStatus? deliveryStatus,
    DateTime? sentAt,
    String? attachmentUrl,
    bool? reportedBySelf,
  }) {
    return PrivateMessage(
      id: id ?? this.id,
      conversationId: conversationId,
      senderId: senderId,
      text: text,
      sentAt: sentAt ?? this.sentAt,
      clientMessageId: clientMessageId,
      attachmentName: attachmentName,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      attachmentMimeType: attachmentMimeType,
      attachmentSizeBytes: attachmentSizeBytes,
      localAttachmentBytes: localAttachmentBytes,
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
      reportedBySelf: reportedBySelf ?? this.reportedBySelf,
    );
  }
}

class PrivateConversation {
  const PrivateConversation({
    required this.id,
    required this.participantId,
    required this.participantName,
    required this.participantInitials,
    required this.participantSeedColor,
    required this.isParticipantVerified,
    required this.showOnlineStatus,
    required this.isOnline,
    required this.messages,
    this.unreadCount = 0,
    this.isArchived = false,
    this.isPeerTyping = false,
    this.compatibilityScore,
    this.participantRashi,
    this.matchedAt,
    this.lastSeenAt,
    this.isMatchActive = true,
    this.hasMoreMessages = false,
    this.isLoadingHistory = false,
    this.nextCursor,
  });

  final String id;
  final String participantId;
  final String participantName;
  final String participantInitials;
  final int participantSeedColor;
  final bool isParticipantVerified;
  final bool showOnlineStatus;
  final bool isOnline;
  final List<PrivateMessage> messages;
  final int unreadCount;
  final bool isArchived;
  final bool isPeerTyping;
  final int? compatibilityScore;
  final String? participantRashi;
  final DateTime? matchedAt;
  final DateTime? lastSeenAt;
  final bool isMatchActive;
  final bool hasMoreMessages;
  final bool isLoadingHistory;
  final String? nextCursor;

  PrivateMessage? get lastMessage => messages.isEmpty ? null : messages.last;

  PrivateConversation copyWith({
    List<PrivateMessage>? messages,
    int? unreadCount,
    bool? isArchived,
    bool? isPeerTyping,
    bool? isOnline,
    DateTime? lastSeenAt,
    int? compatibilityScore,
    String? participantRashi,
    bool? isMatchActive,
    bool? hasMoreMessages,
    bool? isLoadingHistory,
    String? nextCursor,
  }) {
    return PrivateConversation(
      id: id,
      participantId: participantId,
      participantName: participantName,
      participantInitials: participantInitials,
      participantSeedColor: participantSeedColor,
      isParticipantVerified: isParticipantVerified,
      showOnlineStatus: showOnlineStatus,
      isOnline: isOnline ?? this.isOnline,
      messages: messages ?? this.messages,
      unreadCount: unreadCount ?? this.unreadCount,
      isArchived: isArchived ?? this.isArchived,
      isPeerTyping: isPeerTyping ?? this.isPeerTyping,
      compatibilityScore: compatibilityScore ?? this.compatibilityScore,
      participantRashi: participantRashi ?? this.participantRashi,
      matchedAt: matchedAt,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      isMatchActive: isMatchActive ?? this.isMatchActive,
      hasMoreMessages: hasMoreMessages ?? this.hasMoreMessages,
      isLoadingHistory: isLoadingHistory ?? this.isLoadingHistory,
      nextCursor: nextCursor ?? this.nextCursor,
    );
  }
}

class MessageRequest {
  const MessageRequest({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderInitials,
    required this.senderZodiac,
    required this.previewText,
    required this.sentAt,
    required this.isIncoming,
    this.senderCompatibilityScore,
    this.sharedCompatibilitySummary = false,
  });

  final String id;
  final String senderId;
  final String senderName;
  final String senderInitials;
  final String senderZodiac;
  final String previewText;
  final DateTime sentAt;
  final bool isIncoming;
  final int? senderCompatibilityScore;
  final bool sharedCompatibilitySummary;
}

class ChatState {
  const ChatState({
    this.conversations = const [],
    this.requests = const [],
    this.approvedPeerIds = const {},
    this.myMessagingPermission = MessagingPermission.followedUsers,
    this.shareOnlineStatus = true,
    this.showReadReceipts = true,
    this.allowAttachments = true,
    this.isSocketConnected = false,
    this.isLoadingConversations = false,
    this.isMediaUploadAvailable = false,
    this.errorMessage,
    this.reportedMessageIds = const {},
  });

  final List<PrivateConversation> conversations;
  final List<MessageRequest> requests;
  final Set<String> approvedPeerIds;
  final MessagingPermission myMessagingPermission;
  final bool shareOnlineStatus;
  final bool showReadReceipts;
  final bool allowAttachments;
  final bool isSocketConnected;
  final bool isLoadingConversations;
  final bool isMediaUploadAvailable;
  final String? errorMessage;
  final Set<String> reportedMessageIds;

  ChatState copyWith({
    List<PrivateConversation>? conversations,
    List<MessageRequest>? requests,
    Set<String>? approvedPeerIds,
    MessagingPermission? myMessagingPermission,
    bool? shareOnlineStatus,
    bool? showReadReceipts,
    bool? allowAttachments,
    bool? isSocketConnected,
    bool? isLoadingConversations,
    bool? isMediaUploadAvailable,
    String? errorMessage,
    bool clearError = false,
    Set<String>? reportedMessageIds,
  }) {
    return ChatState(
      conversations: conversations ?? this.conversations,
      requests: requests ?? this.requests,
      approvedPeerIds: approvedPeerIds ?? this.approvedPeerIds,
      myMessagingPermission:
          myMessagingPermission ?? this.myMessagingPermission,
      shareOnlineStatus: shareOnlineStatus ?? this.shareOnlineStatus,
      showReadReceipts: showReadReceipts ?? this.showReadReceipts,
      allowAttachments: allowAttachments ?? this.allowAttachments,
      isSocketConnected: isSocketConnected ?? this.isSocketConnected,
      isLoadingConversations:
          isLoadingConversations ?? this.isLoadingConversations,
      isMediaUploadAvailable:
          isMediaUploadAvailable ?? this.isMediaUploadAvailable,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      reportedMessageIds: reportedMessageIds ?? this.reportedMessageIds,
    );
  }
}
