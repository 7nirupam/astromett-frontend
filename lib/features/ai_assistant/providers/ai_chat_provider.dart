import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ai_conversation_model.dart';
import '../models/ai_message_model.dart';
import '../services/ai_chat_service.dart';

class AiChatNotifier extends Notifier<AiChatState> {
  static const List<String> suggestedQuestions = [
    'What does my zodiac sign mean?',
    'Explain my compatibility report.',
    'How does the follow system work?',
    'How can I start a private conversation?',
    'How can I book an astrologer?',
  ];

  @override
  AiChatState build() {
    return AiChatState(
      activeSessionId: 'ai_initial',
      dailyUsageCount: 0,
      sessions: [
        AiConversationModel(
          id: 'ai_initial',
          title: 'New AI Consultation',
          updatedAt: DateTime.now(),
          messages: [
            AiMessageModel(
              id: 'welcome',
              isUser: false,
              isAiGenerated: true,
              text:
                  'Namaste! I am Astromett AI. Ask about astrology concepts, compatibility reports, or how to use Astromett features.',
              timestamp: DateTime.now(),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> askQuestion(String prompt) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty) return;
    if (state.remainingQuota <= 0) return;

    final userMsg = AiMessageModel(
      id: 'u_${DateTime.now().microsecondsSinceEpoch}',
      isUser: true,
      text: trimmed,
      timestamp: DateTime.now(),
    );

    _appendMessage(userMsg);
    state = state.copyWith(
      isTyping: true,
      dailyUsageCount: state.dailyUsageCount + 1,
    );

    final replyText = await ref
        .read(aiChatServiceProvider)
        .sendPrompt(
          conversationId: state.activeSessionId,
          prompt: trimmed,
          tone: state.tone,
          includePersonalChartContext: state.hasPersonalContextConsent,
        );

    if (!ref.mounted) return;

    final aiMsg = AiMessageModel(
      id: 'ai_${DateTime.now().microsecondsSinceEpoch}',
      isUser: false,
      isAiGenerated: true,
      text: replyText,
      timestamp: DateTime.now(),
    );

    _appendMessage(aiMsg);
    state = state.copyWith(isTyping: false);
  }

  void _appendMessage(AiMessageModel msg) {
    final updatedSessions = state.sessions.map((s) {
      if (s.id != state.activeSessionId) return s;
      return AiConversationModel(
        id: s.id,
        title: s.title,
        updatedAt: DateTime.now(),
        messages: [...s.messages, msg],
      );
    }).toList();
    state = state.copyWith(sessions: updatedSessions);
  }

  void selectSession(String sessionId) {
    state = state.copyWith(activeSessionId: sessionId);
  }

  void startNewSession() {
    final id = 'ai_${DateTime.now().millisecondsSinceEpoch}';
    final session = AiConversationModel(
      id: id,
      title: 'New AI Consultation',
      updatedAt: DateTime.now(),
      messages: [
        AiMessageModel(
          id: 'welcome_$id',
          isUser: false,
          isAiGenerated: true,
          text:
              'Starting a fresh conversation. Ask about astrology concepts, compatibility reports, or Astromett features.',
          timestamp: DateTime.now(),
        ),
      ],
    );
    state = state.copyWith(
      activeSessionId: id,
      sessions: [session, ...state.sessions],
    );
  }

  void updateSettings({
    String? tone,
    bool? hasPersonalContextConsent,
    bool? saveHistory,
  }) {
    state = state.copyWith(
      tone: tone,
      hasPersonalContextConsent: hasPersonalContextConsent,
      saveHistory: saveHistory,
    );
  }
}

final aiChatProvider = NotifierProvider<AiChatNotifier, AiChatState>(
  AiChatNotifier.new,
);
