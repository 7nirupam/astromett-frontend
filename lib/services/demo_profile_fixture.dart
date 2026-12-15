import '../models/app_enums.dart';
import '../models/birth_details.dart';
import '../models/user_profile.dart';

/// Single centralized demo profile retained strictly for UI development
/// and preview purposes. This is NOT a real registered Astromett user and
/// must not be duplicated or used to fabricate matches or conversations.
class DemoProfileFixture {
  DemoProfileFixture._();

  static final UserProfile demoUser = UserProfile(
    id: 'demo_preview_user',
    fullName: 'Demo Preview User',
    age: 28,
    gender: 'Prefer not to say',
    city: 'Bengaluru',
    country: 'India',
    education: 'Postgraduate',
    profession: 'Product Designer',
    zodiacSign: 'Libra',
    moonSign: 'Taurus',
    nakshatra: 'Rohini',
    marriageIntent: 'Marriage within 1 year',
    bio: 'Internal demo preview profile for Astromett UI verification.',
    interests: const ['Astrology', 'Design', 'Music'],
    compatibilityScore: 0,
    gunaScore: 0,
    email: 'demo.preview@astromett.local',
    phone: '+910000000000',
    role: UserRole.user,
    verificationStatus: VerificationStatus.unverified,
    isPrivateProfile: true,
    messagingPermission: MessagingPermission.approvedRequests,
    showOnlineStatus: false,
    showBirthTimeToFollowers: false,
    isOnline: false,
    followersCount: 0,
    followingCount: 0,
    avatarSeed: 0xFF5F259F,
    birthDetails: BirthDetails(
      dateOfBirth: DateTime(1998, 10, 14),
      timeOfBirth: '06:00 AM',
      placeOfBirth: 'Bengaluru, India',
      nakshatra: 'Rohini',
      rashi: 'Vrishabha',
      ascendant: 'Tula',
      manglikStatus: 'Unverified',
    ),
  );
}
