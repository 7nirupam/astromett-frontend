import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Push notification integration boundary for Firebase Cloud Messaging.
/// Avoids touching Firebase config files while keeping the frontend ready.
abstract class PushNotificationBridge {
  Future<void> initialize();
  Future<String?> getDeviceToken();
  Stream<Map<String, dynamic>> get onMessageOpenedApp;
}

class MockPushNotificationBridge implements PushNotificationBridge {
  final _controller = StreamController<Map<String, dynamic>>.broadcast();

  @override
  Future<void> initialize() async {}

  @override
  Future<String?> getDeviceToken() async => 'mock-fcm-device-token';

  @override
  Stream<Map<String, dynamic>> get onMessageOpenedApp => _controller.stream;
}

final pushNotificationBridgeProvider = Provider<PushNotificationBridge>(
  (ref) => MockPushNotificationBridge(),
);
