import '../../../models/app_enums.dart';
import '../../../models/user_profile.dart';

class AuthState {
  const AuthState({
    this.isAuthenticated = false,
    this.isVerified = false,
    this.needsOnboarding = false,
    this.isLoading = false,
    this.currentUser,
    this.errorMessage,
    this.pendingVerificationTarget,
    this.pendingReferralCode,
    this.accountStatusNote,
    this.astrologerSpecialty,
    this.astrologerExperienceYears,
  });

  final bool isAuthenticated;
  final bool isVerified;
  final bool needsOnboarding;
  final bool isLoading;
  final UserProfile? currentUser;
  final String? errorMessage;
  final String? pendingVerificationTarget;
  final String? pendingReferralCode;
  final String? accountStatusNote;
  final String? astrologerSpecialty;
  final int? astrologerExperienceYears;

  bool get isAdmin => currentUser?.role == UserRole.admin;
  bool get isAstrologer => currentUser?.role == UserRole.astrologer;
  bool get isNormalUser => currentUser?.role == UserRole.user;

  /// Only approved astrologer accounts returned with [VerificationStatus.verified]
  /// by the authentication boundary may enter the Astrologer Portal.
  bool get isAstrologerApproved =>
      isAstrologer &&
      currentUser?.verificationStatus == VerificationStatus.verified;

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isVerified,
    bool? needsOnboarding,
    bool? isLoading,
    UserProfile? currentUser,
    bool clearUser = false,
    String? errorMessage,
    bool clearError = false,
    String? pendingVerificationTarget,
    String? pendingReferralCode,
    String? accountStatusNote,
    bool clearStatusNote = false,
    String? astrologerSpecialty,
    int? astrologerExperienceYears,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isVerified: isVerified ?? this.isVerified,
      needsOnboarding: needsOnboarding ?? this.needsOnboarding,
      isLoading: isLoading ?? this.isLoading,
      currentUser: clearUser ? null : (currentUser ?? this.currentUser),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      pendingVerificationTarget:
          pendingVerificationTarget ?? this.pendingVerificationTarget,
      pendingReferralCode: pendingReferralCode ?? this.pendingReferralCode,
      accountStatusNote: clearStatusNote
          ? null
          : (accountStatusNote ?? this.accountStatusNote),
      astrologerSpecialty: astrologerSpecialty ?? this.astrologerSpecialty,
      astrologerExperienceYears:
          astrologerExperienceYears ?? this.astrologerExperienceYears,
    );
  }
}
