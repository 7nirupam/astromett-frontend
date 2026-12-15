import 'app_enums.dart';
import 'birth_details.dart';

/// Core user & matchmaking profile model.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.age,
    required this.gender,
    required this.city,
    required this.country,
    required this.education,
    required this.profession,
    required this.zodiacSign,
    required this.moonSign,
    required this.nakshatra,
    required this.marriageIntent,
    required this.bio,
    required this.interests,
    required this.compatibilityScore,
    required this.gunaScore,
    required this.birthDetails,
    this.email = '',
    this.phone = '',
    this.role = UserRole.user,
    this.verificationStatus = VerificationStatus.verified,
    this.isPrivateProfile = false,
    this.messagingPermission = MessagingPermission.followedUsers,
    this.showOnlineStatus = true,
    this.showBirthTimeToFollowers = false,
    this.isOnline = false,
    this.followersCount = 0,
    this.followingCount = 0,
    this.avatarSeed = 0xFF7B52FF,
    this.isFeatured = false,
    this.photoUrl,
  });

  final String id;
  final String fullName;
  final int age;
  final String gender;
  final String city;
  final String country;
  final String education;
  final String profession;
  final String zodiacSign;
  final String moonSign;
  final String nakshatra;
  final String marriageIntent;
  final String bio;
  final List<String> interests;
  final int compatibilityScore; // 0..100 overall synergy
  final double gunaScore; // Out of 36 Ashtakoot gunas
  final BirthDetails birthDetails;
  final String email;
  final String phone;
  final UserRole role;
  final VerificationStatus verificationStatus;
  final bool isPrivateProfile;
  final MessagingPermission messagingPermission;
  final bool showOnlineStatus;
  final bool showBirthTimeToFollowers;
  final bool isOnline;
  final int followersCount;
  final int followingCount;
  final int avatarSeed;
  final bool isFeatured;
  final String? photoUrl;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  bool get isVerified => verificationStatus == VerificationStatus.verified;

  UserProfile copyWith({
    String? fullName,
    int? age,
    String? gender,
    String? city,
    String? country,
    String? education,
    String? profession,
    String? zodiacSign,
    String? moonSign,
    String? nakshatra,
    String? marriageIntent,
    String? bio,
    List<String>? interests,
    int? compatibilityScore,
    double? gunaScore,
    BirthDetails? birthDetails,
    String? email,
    String? phone,
    UserRole? role,
    VerificationStatus? verificationStatus,
    bool? isPrivateProfile,
    MessagingPermission? messagingPermission,
    bool? showOnlineStatus,
    bool? showBirthTimeToFollowers,
    bool? isOnline,
    int? followersCount,
    int? followingCount,
    int? avatarSeed,
    bool? isFeatured,
    String? photoUrl,
  }) {
    return UserProfile(
      id: id,
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      city: city ?? this.city,
      country: country ?? this.country,
      education: education ?? this.education,
      profession: profession ?? this.profession,
      zodiacSign: zodiacSign ?? this.zodiacSign,
      moonSign: moonSign ?? this.moonSign,
      nakshatra: nakshatra ?? this.nakshatra,
      marriageIntent: marriageIntent ?? this.marriageIntent,
      bio: bio ?? this.bio,
      interests: interests ?? this.interests,
      compatibilityScore: compatibilityScore ?? this.compatibilityScore,
      gunaScore: gunaScore ?? this.gunaScore,
      birthDetails: birthDetails ?? this.birthDetails,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      isPrivateProfile: isPrivateProfile ?? this.isPrivateProfile,
      messagingPermission: messagingPermission ?? this.messagingPermission,
      showOnlineStatus: showOnlineStatus ?? this.showOnlineStatus,
      showBirthTimeToFollowers:
          showBirthTimeToFollowers ?? this.showBirthTimeToFollowers,
      isOnline: isOnline ?? this.isOnline,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      avatarSeed: avatarSeed ?? this.avatarSeed,
      isFeatured: isFeatured ?? this.isFeatured,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
