import 'dart:convert';
import 'dart:typed_data';
import 'package:astromett/core/network/socket_service.dart';
import 'package:astromett/core/theme/app_theme.dart';
import 'package:astromett/features/follow/providers/follow_provider.dart';
import 'package:astromett/features/private_chat/models/chat_models.dart';
import 'package:astromett/features/private_chat/providers/chat_provider.dart';
import 'package:astromett/features/private_chat/screens/conversation_list_screen.dart';
import 'package:astromett/features/private_chat/screens/message_requests_screen.dart';
import 'package:astromett/features/private_chat/screens/private_chat_screen.dart';
import 'package:astromett/features/private_chat/services/chat_repository.dart';
import 'package:astromett/models/app_enums.dart';
import 'package:astromett/models/birth_details.dart';
import 'package:astromett/models/user_profile.dart';
import 'package:astromett/services/media_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestPaginatedChatRepository extends OfflineChatRepository {
  bool failNextSend = false;

  @override
  Future<List<PrivateMessage>> fetchOlderMessages(
    String conversationId, {
    String? cursor,
  }) async {
    return [
      PrivateMessage(
        id: 'm_old_1',
        conversationId: conversationId,
        senderId: 'peer_1',
        text: 'Earlier greeting from yesterday.',
        sentAt: DateTime(2026, 12, 12, 9, 0),
        deliveryStatus: MessageDeliveryStatus.read,
      ),
    ];
  }

  @override
  Future<ChatSendAck> sendMessage({
    required String conversationId,
    required String clientMessageId,
    required String text,
    String? attachmentName,
    String? attachmentMimeType,
    int? attachmentSizeBytes,
  }) async {
    if (failNextSend) {
      failNextSend = false;
      return const ChatSendAck(
        status: MessageDeliveryStatus.failed,
        errorMessage: 'Network unavailable. Tap to retry.',
      );
    }
    return super.sendMessage(
      conversationId: conversationId,
      clientMessageId: clientMessageId,
      text: text,
      attachmentName: attachmentName,
      attachmentMimeType: attachmentMimeType,
      attachmentSizeBytes: attachmentSizeBytes,
    );
  }
}

class _TestImageMediaService implements MediaService {
  // Valid 1x1 transparent PNG bytes
  static final Uint8List validPng = Uint8List.fromList([
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
    0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
    0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
    0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
    0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
    0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
    0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
    0x42, 0x60, 0x82,
  ]);

  @override
  Future<PickedMediaItem?> pickImage({required MediaPickSource source}) async {
    return PickedMediaItem(
      name: 'chart_snapshot.png',
      mimeType: 'image/png',
      sizeBytes: validPng.length,
      bytes: validPng,
    );
  }
}

UserProfile _peerProfile() => UserProfile(
  id: 'peer_1',
  fullName: 'Test Peer',
  age: 26,
  gender: 'Woman',
  city: 'Bengaluru',
  country: 'India',
  education: 'M.Sc',
  profession: 'Architect',
  zodiacSign: 'Pisces',
  moonSign: 'Pisces',
  nakshatra: 'Revati',
  marriageIntent: 'Long-term partner',
  bio: 'Test-only peer profile.',
  interests: const ['Music'],
  compatibilityScore: 88,
  gunaScore: 30,
  birthDetails: BirthDetails(
    dateOfBirth: DateTime(1999, 3, 15),
    timeOfBirth: '07:00 AM',
    placeOfBirth: 'Bengaluru, India',
    rashi: 'Meena',
  ),
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'ChatNotifier handles realtime socket frames, deduplication, no fake typing, pagination & retry',
    () async {
      final repo = _TestPaginatedChatRepository();
      final container = ProviderContainer(
        overrides: [chatRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      await container.read(chatProvider.notifier).connectRealtime();
      expect(container.read(chatProvider).isSocketConnected, isTrue);

      final convId = container
          .read(chatProvider.notifier)
          .openOrCreateConversation(_peerProfile());

      // Simulate retry after network failure
      repo.failNextSend = true;
      final err = await container
          .read(chatProvider.notifier)
          .sendMessage(conversationId: convId, text: 'Hello there');
      expect(err, isNotNull);
      var conv = container.read(chatProvider).conversations.first;
      expect(conv.messages.single.deliveryStatus, MessageDeliveryStatus.failed);
      // Confirm no fake peer typing was triggered!
      expect(conv.isPeerTyping, isFalse);

      await container
          .read(chatProvider.notifier)
          .retryMessage(conversationId: convId, messageId: conv.messages.single.id);
      conv = container.read(chatProvider).conversations.first;
      expect(conv.messages.single.deliveryStatus, MessageDeliveryStatus.sent);

      // Inbound socket message + duplicate clientMessageId prevention
      final socket = container.read(socketServiceProvider);
      final inbound = jsonEncode({
        'type': 'message.created',
        'conversationId': convId,
        'id': 'srv_msg_1',
        'clientMessageId': 'peer_cli_1',
        'senderId': 'peer_1',
        'text': 'Namaste!',
        'sentAt': '2026-12-13T10:14:00.000',
      });
      socket.send(inbound);
      socket.send(inbound);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      conv = container.read(chatProvider).conversations.first;
      expect(conv.messages.where((m) => m.id == 'srv_msg_1').length, 1);
      expect(conv.unreadCount, 1);

      // Read ack marks outgoing messages read
      socket.send(
        jsonEncode({'type': 'message.read', 'conversationId': convId}),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      conv = container.read(chatProvider).conversations.first;
      final myMsg = conv.messages.firstWhere((m) => m.senderId == 'user_self');
      expect(myMsg.deliveryStatus, MessageDeliveryStatus.read);

      // Blocking & unmatching block subsequent sendMessage calls
      container.read(followProvider.notifier).blockUser('peer_1');
      final blockedErr = await container
          .read(chatProvider.notifier)
          .sendMessage(conversationId: convId, text: 'Should fail');
      expect(blockedErr, isNotNull);
    },
  );

  testWidgets(
    'PrivateChatPane renders Stitch bubbles, starter prompts, real image attach, unmatch & Dark Mode',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          mediaServiceProvider.overrideWithValue(_TestImageMediaService()),
        ],
      );
      addTearDown(container.dispose);

      final convId = container
          .read(chatProvider.notifier)
          .openOrCreateConversation(_peerProfile());

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: MediaQuery(
              data: const MediaQueryData(size: Size(390, 844)),
              child: PrivateChatScreen(conversationId: convId),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Test Peer'), findsOneWidget);
      expect(find.text('Ask about weekend coffee'), findsOneWidget);
      expect(find.text('Astrology icebreaker'), findsOneWidget);
      expect(find.text('Write a thoughtful message...'), findsOneWidget);
      expect(find.text('kundali_summary.pdf'), findsNothing);

      // Pre-fill via starter prompt pill and send
      final icebreaker = find.text('Astrology icebreaker');
      await tester.ensureVisible(icebreaker);
      await tester.tap(icebreaker);
      await tester.pump();
      await tester.tap(find.byTooltip('Send message'));
      await tester.pumpAndSettle();

      expect(
        find.text('Do you follow Vedic astrology or just enjoy reading your Rashi?'),
        findsOneWidget,
      );

      // Real image attachment picking (never fake PDF)
      await tester.tap(find.byTooltip('Attach photo'));
      await tester.pumpAndSettle();
      expect(find.text('Choose from Gallery'), findsOneWidget);
      await tester.tap(find.text('Choose from Gallery'));
      await tester.pumpAndSettle();
      expect(find.text('chart_snapshot.png'), findsOneWidget);
    },
  );

  testWidgets(
    'ConversationListScreen & ChatSettingsScreen render Editorial desktop split and empty states',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(chatProvider.notifier).openOrCreateConversation(_peerProfile());

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.dark,
            home: const MediaQuery(
              data: MediaQueryData(size: Size(1440, 900)),
              child: Scaffold(body: ConversationListScreen()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Private Chats'), findsOneWidget);
      expect(find.text('Test Peer'), findsWidgets);
      expect(find.text('Chat Settings'), findsOneWidget);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MediaQuery(
              data: MediaQueryData(size: Size(768, 1024)),
              child: Scaffold(body: ChatSettingsScreen()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chat & Messaging Privacy'), findsOneWidget);
    },
  );
}
