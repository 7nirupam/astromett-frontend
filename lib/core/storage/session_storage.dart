import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Abstraction for JWT / session token persistence.
/// Replace [InMemorySessionStorage] with an encrypted platform adapter once
/// backend session contracts are wired.
abstract class SessionStorage {
  Future<String?> readAccessToken();
  Future<void> saveAccessToken(String token);
  Future<String?> readRefreshToken();
  Future<void> saveRefreshToken(String token);
  Future<void> clear();
}

class InMemorySessionStorage implements SessionStorage {
  String? _accessToken;
  String? _refreshToken;

  @override
  Future<String?> readAccessToken() async => _accessToken;

  @override
  Future<void> saveAccessToken(String token) async {
    _accessToken = token;
  }

  @override
  Future<String?> readRefreshToken() async => _refreshToken;

  @override
  Future<void> saveRefreshToken(String token) async {
    _refreshToken = token;
  }

  @override
  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
  }
}

final sessionStorageProvider = Provider<SessionStorage>(
  (ref) => InMemorySessionStorage(),
);
