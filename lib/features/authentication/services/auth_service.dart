import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';
import '../../../core/storage/session_storage.dart';
import '../../../models/app_enums.dart';
import '../../../models/birth_details.dart';
import '../../../models/user_profile.dart';
import '../../../services/demo_profile_fixture.dart';

/// Authentication service boundary matching Section 5.1 and Astrologer role
/// separation requirements. In live mode, [UserRole] and [VerificationStatus]
/// must come strictly from backend custom claims / session responses — never
/// from client-supplied flags.
abstract class AuthService {
  Future<UserProfile> login({
    required String identifier,
    required String password,
    UserRole demoRole = UserRole.user,
  });

  Future<UserProfile> astrologerLogin({
    required String identifier,
    required String password,
    VerificationStatus? demoVerificationStatus,
  });

  Future<UserProfile> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    String? referralCode,
  });

  Future<UserProfile> astrologerRegister({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String specialty,
    required String languages,
    required int experienceYears,
  });

  Future<void> requestPasswordReset(String identifier);
  Future<void> confirmPasswordReset({
    required String resetToken,
    required String newPassword,
  });
  Future<void> verifyOtp(String code);
  Future<void> logout();
  Future<void> deleteAccount();
}

/// Preview-only auth adapter using the single [DemoProfileFixture.demoUser]
/// when live backend auth endpoints are not connected.
class DemoAuthService implements AuthService {
  DemoAuthService(this._storage);

  final SessionStorage _storage;

  @override
  Future<UserProfile> login({
    required String identifier,
    required String password,
    UserRole demoRole = UserRole.user,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (demoRole == UserRole.astrologer) {
      throw Exception(
        'Astrologers must authenticate through the dedicated Astrologer Portal.',
      );
    }
    await _storage.saveAccessToken('demo-preview-token');
    await _storage.saveRefreshToken('demo-preview-refresh-token');
    return DemoProfileFixture.demoUser.copyWith(
      email: identifier.contains('@')
          ? identifier
          : DemoProfileFixture.demoUser.email,
      role: demoRole,
    );
  }

  @override
  Future<UserProfile> astrologerLogin({
    required String identifier,
    required String password,
    VerificationStatus? demoVerificationStatus,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await _storage.saveAccessToken('demo-astrologer-preview-token');
    await _storage.saveRefreshToken('demo-astrologer-preview-refresh-token');
    return DemoProfileFixture.demoUser.copyWith(
      fullName: 'Demo Astrologer',
      email: identifier.contains('@')
          ? identifier
          : DemoProfileFixture.demoUser.email,
      role: UserRole.astrologer,
      verificationStatus:
          demoVerificationStatus ?? VerificationStatus.verified,
    );
  }

  @override
  Future<UserProfile> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    String? referralCode,
  }) async {
    final _ = referralCode;
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await _storage.saveAccessToken('demo-preview-token');
    return DemoProfileFixture.demoUser.copyWith(
      fullName: fullName,
      email: email,
      phone: phone,
      role: UserRole.user,
      birthDetails: BirthDetails(
        dateOfBirth: DateTime(1998, 1, 1),
        timeOfBirth: '',
        placeOfBirth: '',
      ),
    );
  }

  @override
  Future<UserProfile> astrologerRegister({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String specialty,
    required String languages,
    required int experienceYears,
  }) async {
    final _ = (specialty, languages, experienceYears);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await _storage.saveAccessToken('demo-astrologer-applicant-token');
    return DemoProfileFixture.demoUser.copyWith(
      fullName: fullName,
      email: email,
      phone: phone,
      role: UserRole.astrologer,
      verificationStatus: VerificationStatus.pending,
    );
  }

  @override
  Future<void> requestPasswordReset(String identifier) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
  }

  @override
  Future<void> confirmPasswordReset({
    required String resetToken,
    required String newPassword,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    if (resetToken.trim().length < 4) {
      throw Exception('Enter the valid reset code sent to your email.');
    }
  }

  @override
  Future<void> verifyOtp(String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    if (code.trim().length < 4) {
      throw Exception('Please enter a valid verification code.');
    }
  }

  @override
  Future<void> logout() async {
    await _storage.clear();
  }

  @override
  Future<void> deleteAccount() async {
    await _storage.clear();
  }
}

/// Live backend Dio adapter. Never trusts a role supplied by the client UI:
/// all [UserRole] & [VerificationStatus] claims must come from server JWT /
/// auth session endpoints.
class RemoteAuthService implements AuthService {
  RemoteAuthService(this._client, this._storage);

  final ApiClient _client;
  final SessionStorage _storage;

  @override
  Future<UserProfile> login({
    required String identifier,
    required String password,
    UserRole demoRole = UserRole.user,
  }) {
    final _ = demoRole;
    throw UnimplementedError(
      'Bind documented auth endpoint using ${_client.raw.options.baseUrl}',
    );
  }

  @override
  Future<UserProfile> astrologerLogin({
    required String identifier,
    required String password,
    VerificationStatus? demoVerificationStatus,
  }) {
    final _ = demoVerificationStatus;
    throw UnimplementedError(
      'Bind documented backend astrologer auth endpoint (server-verified role claim) using ${_client.raw.options.baseUrl}',
    );
  }

  @override
  Future<UserProfile> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    String? referralCode,
  }) {
    throw UnimplementedError('Bind documented registration endpoint.');
  }

  @override
  Future<UserProfile> astrologerRegister({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String specialty,
    required String languages,
    required int experienceYears,
  }) {
    throw UnimplementedError(
      'Bind documented backend astrologer application endpoint.',
    );
  }

  @override
  Future<void> requestPasswordReset(String identifier) {
    throw UnimplementedError('Bind documented password reset endpoint.');
  }

  @override
  Future<void> confirmPasswordReset({
    required String resetToken,
    required String newPassword,
  }) {
    throw UnimplementedError(
      'Bind documented password reset confirmation endpoint.',
    );
  }

  @override
  Future<void> verifyOtp(String code) {
    throw UnimplementedError('Bind documented verification endpoint.');
  }

  @override
  Future<void> logout() => _storage.clear();

  @override
  Future<void> deleteAccount() => _storage.clear();
}

final authServiceProvider = Provider<AuthService>((ref) {
  final storage = ref.watch(sessionStorageProvider);
  if (ApiConfig.useMockData) {
    return DemoAuthService(storage);
  }
  return RemoteAuthService(ref.watch(apiClientProvider), storage);
});
