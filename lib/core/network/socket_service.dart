import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'api_config.dart';

/// Real-time WebSocket abstraction for 1-to-1 private chat & astrologer sessions.
abstract class SocketService {
  Stream<String> get messages;
  Stream<bool> get connectionStates;
  bool get isConnected;
  Future<void> connect(String channelPath, {String? bearerToken});
  void send(String payload);
  Future<void> disconnect();
}

/// Live WebSocket implementation backed by `web_socket_channel`.
class LiveSocketService implements SocketService {
  WebSocketChannel? _channel;
  final _controller = StreamController<String>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();
  StreamSubscription<dynamic>? _sub;
  bool _connected = false;

  @override
  Stream<String> get messages => _controller.stream;

  @override
  Stream<bool> get connectionStates => _connectionController.stream;

  @override
  bool get isConnected => _connected;

  void _setConnected(bool value) {
    _connected = value;
    if (!_connectionController.isClosed) {
      _connectionController.add(value);
    }
  }

  @override
  Future<void> connect(String channelPath, {String? bearerToken}) async {
    await disconnect();
    final base = Uri.parse('${ApiConfig.wsBaseUrl}$channelPath');
    final protocols = (bearerToken != null && bearerToken.isNotEmpty)
        ? <String>['bearer', bearerToken]
        : null;
    try {
      _channel = WebSocketChannel.connect(base, protocols: protocols);
      _setConnected(true);
      _sub = _channel!.stream.listen(
        (event) => _controller.add(event.toString()),
        onDone: () => _setConnected(false),
        onError: (_) => _setConnected(false),
      );
    } catch (_) {
      _setConnected(false);
    }
  }

  @override
  void send(String payload) {
    if (_connected) {
      _channel?.sink.add(payload);
    }
  }

  @override
  Future<void> disconnect() async {
    _setConnected(false);
    await _sub?.cancel();
    await _channel?.sink.close();
    _sub = null;
    _channel = null;
  }
}

/// Local loopback socket used when [ApiConfig.useMockData] is true.
class MockSocketService implements SocketService {
  final _controller = StreamController<String>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();
  bool _connected = false;

  @override
  Stream<String> get messages => _controller.stream;

  @override
  Stream<bool> get connectionStates => _connectionController.stream;

  @override
  bool get isConnected => _connected;

  @override
  Future<void> connect(String channelPath, {String? bearerToken}) async {
    _connected = true;
    if (!_connectionController.isClosed) {
      _connectionController.add(true);
    }
  }

  @override
  void send(String payload) {
    if (_connected) {
      _controller.add(payload);
    }
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
    if (!_connectionController.isClosed) {
      _connectionController.add(false);
    }
  }
}

final socketServiceProvider = Provider<SocketService>((ref) {
  final service = ApiConfig.useMockData
      ? MockSocketService()
      : LiveSocketService();
  ref.onDispose(service.disconnect);
  return service;
});
