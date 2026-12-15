import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';

/// Repository / API boundary for Astromett AI Assistant (Section 5.7).
/// AI API keys are stored strictly on the FastAPI backend, never in Flutter.
abstract class AiChatService {
  Future<String> sendPrompt({
    required String conversationId,
    required String prompt,
    required String tone,
    required bool includePersonalChartContext,
  });
}

class MockAiChatService implements AiChatService {
  @override
  Future<String> sendPrompt({
    required String conversationId,
    required String prompt,
    required String tone,
    required bool includePersonalChartContext,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 280));
    final lower = prompt.toLowerCase();
    final contextNote = includePersonalChartContext
        ? ' (personalized with your consented Libra Sun · Rohini Nakshatra context)'
        : '';

    if (lower.contains('follow')) {
      return 'In Astromett, following a profile lets you keep up with updates and request private profile access, while messaging permissions remain separate and controlled in Privacy Settings.';
    }
    if (lower.contains('private conversation') ||
        lower.contains('start a private')) {
      return 'To start a private 1-to-1 conversation, open a profile and tap Message. Astromett checks their messaging rule (Everyone, Followed Users, or Approved Requests) and either opens the chat or sends a request.';
    }
    if (lower.contains('book') && lower.contains('astrologer')) {
      return 'Open "Astrologers" from the menu, choose a specialist, review ratings and availability, tap "Book Consultation", select Text, Voice, or Video mode, and confirm with your Wallet or preferred payment method.';
    }
    if (lower.contains('wallet') || lower.contains('shop')) {
      return 'You can add funds in Wallet (with Cash and Promotional balances tracked separately) and use your balance in Astro Shop or for private astrologer consultations.';
    }
    if (lower.contains('compatibility report') || lower.contains('guna')) {
      return 'Your Compatibility Report compares birth details, 36-Guna Ashtakoot scores, and Western synastry$contextNote. Treat it as interpretive guidance to support thoughtful conversation, not a guarantee.';
    }
    if (lower.contains('zodiac') || lower.contains('sign')) {
      return 'Your zodiac sign highlights core temperament and relationship communication style$contextNote. Explore Astrology → Zodiac Information & Daily/Weekly/Monthly readings for deeper context.';
    }
    return 'From a ${tone.toLowerCase()} perspective$contextNote: Astromett blends Vedic Kundali insights, Western synastry, and privacy-first 1-to-1 connections. Ask about any chart term or app feature anytime.';
  }
}

class RemoteAiChatService implements AiChatService {
  RemoteAiChatService(this._client);

  final ApiClient _client;

  @override
  Future<String> sendPrompt({
    required String conversationId,
    required String prompt,
    required String tone,
    required bool includePersonalChartContext,
  }) {
    throw UnimplementedError(
      'Bind documented FastAPI AI endpoint using ${_client.raw.options.baseUrl}',
    );
  }
}

final aiChatServiceProvider = Provider<AiChatService>((ref) {
  if (ApiConfig.useMockData) return MockAiChatService();
  return RemoteAiChatService(ref.watch(apiClientProvider));
});
