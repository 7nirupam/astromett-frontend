import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/app_enums.dart';
import '../../../models/user_profile.dart';
import '../models/auth_state.dart';
import '../services/auth_service.dart';

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  AuthService get _service => ref.read(authServiceProvider);

  Future<bool> login({
    required String identifier,
    required String password,
    UserRole role = UserRole.user,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true, clearStatusNote: true);
    try {
      final user = await _service.login(
        identifier: identifier,
        password: password,
        demoRole: role,
      );
      // Enforce strict portal isolation even if backend returns an astrologer claim
      if (user.role == UserRole.astrologer) {
        await _service.logout();
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: false,
          clearUser: true,
          errorMessage:
              'Astrologer accounts must sign in using the dedicated Astrologer Portal.',
        );
        return false;
      }
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        isVerified: true,
        needsOnboarding: false,
        currentUser: user,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> loginAsAstrologer({
    required String identifier,
    required String password,
    VerificationStatus? demoVerificationStatus,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true, clearStatusNote: true);
    try {
      final user = await _service.astrologerLogin(
        identifier: identifier,
        password: password,
        demoVerificationStatus: demoVerificationStatus,
      );
      if (user.role != UserRole.astrologer) {
        await _service.logout();
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: false,
          clearUser: true,
          errorMessage:
              'This portal is restricted to verified or applicant Astrologer accounts.',
        );
        return false;
      }
      final statusNote = switch (user.verificationStatus) {
        VerificationStatus.pending =>
          'Your astrologer credentials are currently under review by the Astromett verification team.',
        VerificationStatus.rejected =>
          'Your astrologer application was not approved. Contact partner support for credential review.',
        VerificationStatus.suspended =>
          'This astrologer partner account is currently suspended pending compliance review.',
        VerificationStatus.unverified =>
          'Verify your email/phone and complete credential review to access consultations.',
        VerificationStatus.verified => null,
      };
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        isVerified: user.verificationStatus != VerificationStatus.unverified,
        needsOnboarding: false,
        currentUser: user,
        pendingVerificationTarget: user.email.isNotEmpty ? user.email : null,
        accountStatusNote: statusNote,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    String? referralCode,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true, clearStatusNote: true);
    try {
      final normalizedRef = referralCode?.trim();
      final user = await _service.register(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
        referralCode: (normalizedRef != null && normalizedRef.isNotEmpty)
            ? normalizedRef
            : null,
      );
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        isVerified: false,
        needsOnboarding: true,
        currentUser: user,
        pendingVerificationTarget: email,
        pendingReferralCode: (normalizedRef != null && normalizedRef.isNotEmpty)
            ? normalizedRef
            : null,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> registerAsAstrologer({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String specialty,
    required String languages,
    required int experienceYears,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true, clearStatusNote: true);
    try {
      final user = await _service.astrologerRegister(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
        specialty: specialty,
        languages: languages,
        experienceYears: experienceYears,
      );
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        isVerified: false,
        needsOnboarding: false,
        currentUser: user,
        pendingVerificationTarget: email,
        astrologerSpecialty: specialty,
        astrologerExperienceYears: experienceYears,
        accountStatusNote:
            'Contact verified. Your application ($specialty · $experienceYears yrs experience) awaits backend approval.',
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> verifyContact(String code) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _service.verifyOtp(code);
      state = state.copyWith(isLoading: false, isVerified: true);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  void completeOnboarding(UserProfile updatedProfile) {
    state = state.copyWith(currentUser: updatedProfile, needsOnboarding: false);
  }

  void updateCurrentUser(UserProfile updatedProfile) {
    state = state.copyWith(currentUser: updatedProfile);
  }

  Future<bool> sendPasswordReset(String identifier) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _service.requestPasswordReset(identifier);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> confirmPasswordReset({
    required String resetToken,
    required String newPassword,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _service.confirmPasswordReset(
        resetToken: resetToken,
        newPassword: newPassword,
      );
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    await _service.logout();
    state = const AuthState();
  }

  Future<void> deleteAccount() async {
    await _service.deleteAccount();
    state = const AuthState();
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
