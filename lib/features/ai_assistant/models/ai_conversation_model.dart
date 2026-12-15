import 'ai_message_model.dart';

class AiConversationModel {
  const AiConversationModel({
    required this.id,
    required this.title,
    required this.updatedAt,
    required this.messages,
  });

  final String id;
  final String title;
  final DateTime updatedAt;
  final List<AiMessageModel> messages;
}

class AiChatState {
  const AiChatState({
    required this.activeSessionId,
    required this.sessions,
    this.tone = 'Warm & Analytical',
    this.hasPersonalContextConsent = false,
    this.saveHistory = true,
    this.isTyping = false,
    this.dailyUsageCount = 0,
    this.dailyUsageLimit = 25,
  });

  final String activeSessionId;
  final List<AiConversationModel> sessions;
  final String tone;
  final bool hasPersonalContextConsent;
  final bool saveHistory;
  final bool isTyping;
  final int dailyUsageCount;
  final int dailyUsageLimit;

  int get remainingQuota =>
      (dailyUsageLimit - dailyUsageCount).clamp(0, dailyUsageLimit);

  AiConversationModel get activeSession => sessions.firstWhere(
    (s) => s.id == activeSessionId,
    orElse: () => sessions.first,
  );

  AiChatState copyWith({
    String? activeSessionId,
    List<AiConversationModel>? sessions,
    String? tone,
    bool? hasPersonalContextConsent,
    bool? saveHistory,
    bool? isTyping,
    int? dailyUsageCount,
  }) {
    return AiChatState(
      activeSessionId: activeSessionId ?? this.activeSessionId,
      sessions: sessions ?? this.sessions,
      tone: tone ?? this.tone,
      hasPersonalContextConsent:
          hasPersonalContextConsent ?? this.hasPersonalContextConsent,
      saveHistory: saveHistory ?? this.saveHistory,
      isTyping: isTyping ?? this.isTyping,
      dailyUsageCount: dailyUsageCount ?? this.dailyUsageCount,
      dailyUsageLimit: dailyUsageLimit,
    );
  }
}
