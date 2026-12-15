import '../../../models/birth_details.dart';

/// Represents a resolved geographic birthplace with coordinates and historical
/// IANA timezone identifier.
class BirthplaceCandidate {
  final String city;
  final String region;
  final String country;
  final double latitude;
  final double longitude;
  final String ianaTimezone;
  final List<String> aliases;

  const BirthplaceCandidate({
    required this.city,
    required this.region,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.ianaTimezone,
    this.aliases = const [],
  });

  String get displayLabel => '$city, $region, $country';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BirthplaceCandidate &&
          city == other.city &&
          region == other.region &&
          country == other.country &&
          latitude == other.latitude &&
          longitude == other.longitude &&
          ianaTimezone == other.ianaTimezone;

  @override
  int get hashCode =>
      Object.hash(city, region, country, latitude, longitude, ianaTimezone);
}

enum BirthplaceResolutionStatus {
  resolved,
  ambiguous,
  missing,
  unresolved,
}

class BirthplaceResolutionResult {
  final BirthplaceResolutionStatus status;
  final BirthplaceCandidate? resolved;
  final List<BirthplaceCandidate> candidates;
  final String message;

  const BirthplaceResolutionResult({
    required this.status,
    this.resolved,
    this.candidates = const [],
    required this.message,
  });
}

class ParsedBirthTime {
  final bool isValid;
  final int hour24;
  final int minute;
  final int second;
  final String normalizedHhMm;

  const ParsedBirthTime({
    required this.isValid,
    this.hour24 = 0,
    this.minute = 0,
    this.second = 0,
    this.normalizedHhMm = '',
  });

  const ParsedBirthTime.invalid()
      : isValid = false,
        hour24 = 0,
        minute = 0,
        second = 0,
        normalizedHhMm = '';
}

class TimeConversionResult {
  final DateTime utcDateTime;
  final int utcOffsetMinutes;
  final bool isDstActive;
  final String ianaTimezone;
  final String explanationNote;

  const TimeConversionResult({
    required this.utcDateTime,
    required this.utcOffsetMinutes,
    required this.isDstActive,
    required this.ianaTimezone,
    required this.explanationNote,
  });

  String get formattedOffset {
    final sign = utcOffsetMinutes >= 0 ? '+' : '-';
    final absMin = utcOffsetMinutes.abs();
    final h = (absMin ~/ 60).toString().padLeft(2, '0');
    final m = (absMin % 60).toString().padLeft(2, '0');
    return 'UTC$sign$h:$m';
  }
}

/// Resolves birthplaces and converts local historical birth timestamps into UTC
/// using historical timezone + DST transitions rather than the viewer's device
/// timezone.
class BirthplaceResolver {
  BirthplaceResolver._();

  static const List<BirthplaceCandidate> catalog = [
    // India — Major Cities & State Capitals
    BirthplaceCandidate(
      city: 'New Delhi',
      region: 'Delhi',
      country: 'India',
      latitude: 28.6139,
      longitude: 77.2090,
      ianaTimezone: 'Asia/Kolkata',
      aliases: ['Delhi', 'Old Delhi', 'NCR'],
    ),
    BirthplaceCandidate(
      city: 'Mumbai',
      region: 'Maharashtra',
      country: 'India',
      latitude: 19.0760,
      longitude: 72.8777,
      ianaTimezone: 'Asia/Kolkata',
      aliases: ['Bombay'],
    ),
    BirthplaceCandidate(
      city: 'Pune',
      region: 'Maharashtra',
      country: 'India',
      latitude: 18.5204,
      longitude: 73.8567,
      ianaTimezone: 'Asia/Kolkata',
      aliases: ['Poona'],
    ),
    BirthplaceCandidate(
      city: 'Bengaluru',
      region: 'Karnataka',
      country: 'India',
      latitude: 12.9716,
      longitude: 77.5946,
      ianaTimezone: 'Asia/Kolkata',
      aliases: ['Bangalore'],
    ),
    BirthplaceCandidate(
      city: 'Chennai',
      region: 'Tamil Nadu',
      country: 'India',
      latitude: 13.0827,
      longitude: 80.2707,
      ianaTimezone: 'Asia/Kolkata',
      aliases: ['Madras'],
    ),
    BirthplaceCandidate(
      city: 'Hyderabad',
      region: 'Telangana',
      country: 'India',
      latitude: 17.3850,
      longitude: 78.4867,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Kolkata',
      region: 'West Bengal',
      country: 'India',
      latitude: 22.5726,
      longitude: 88.3639,
      ianaTimezone: 'Asia/Kolkata',
      aliases: ['Calcutta'],
    ),
    BirthplaceCandidate(
      city: 'Ahmedabad',
      region: 'Gujarat',
      country: 'India',
      latitude: 23.0225,
      longitude: 72.5714,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Surat',
      region: 'Gujarat',
      country: 'India',
      latitude: 21.1702,
      longitude: 72.8311,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Vadodara',
      region: 'Gujarat',
      country: 'India',
      latitude: 22.3072,
      longitude: 73.1812,
      ianaTimezone: 'Asia/Kolkata',
      aliases: ['Baroda'],
    ),
    BirthplaceCandidate(
      city: 'Rajkot',
      region: 'Gujarat',
      country: 'India',
      latitude: 22.3039,
      longitude: 70.8022,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Jaipur',
      region: 'Rajasthan',
      country: 'India',
      latitude: 26.9124,
      longitude: 75.7873,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Udaipur',
      region: 'Rajasthan',
      country: 'India',
      latitude: 24.5854,
      longitude: 73.7125,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Jodhpur',
      region: 'Rajasthan',
      country: 'India',
      latitude: 26.2389,
      longitude: 73.0243,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Lucknow',
      region: 'Uttar Pradesh',
      country: 'India',
      latitude: 26.8467,
      longitude: 80.9462,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Varanasi',
      region: 'Uttar Pradesh',
      country: 'India',
      latitude: 25.3176,
      longitude: 82.9739,
      ianaTimezone: 'Asia/Kolkata',
      aliases: ['Kashi', 'Banaras'],
    ),
    BirthplaceCandidate(
      city: 'Prayagraj',
      region: 'Uttar Pradesh',
      country: 'India',
      latitude: 25.4358,
      longitude: 81.8463,
      ianaTimezone: 'Asia/Kolkata',
      aliases: ['Allahabad'],
    ),
    BirthplaceCandidate(
      city: 'Kanpur',
      region: 'Uttar Pradesh',
      country: 'India',
      latitude: 26.4499,
      longitude: 80.3319,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Agra',
      region: 'Uttar Pradesh',
      country: 'India',
      latitude: 27.1767,
      longitude: 78.0081,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Noida',
      region: 'Uttar Pradesh',
      country: 'India',
      latitude: 28.5355,
      longitude: 77.3910,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Gurugram',
      region: 'Haryana',
      country: 'India',
      latitude: 28.4595,
      longitude: 77.0266,
      ianaTimezone: 'Asia/Kolkata',
      aliases: ['Gurgaon'],
    ),
    BirthplaceCandidate(
      city: 'Chandigarh',
      region: 'Chandigarh',
      country: 'India',
      latitude: 30.7333,
      longitude: 76.7794,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Amritsar',
      region: 'Punjab',
      country: 'India',
      latitude: 31.6340,
      longitude: 74.8723,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Ludhiana',
      region: 'Punjab',
      country: 'India',
      latitude: 30.9010,
      longitude: 75.8573,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Dehradun',
      region: 'Uttarakhand',
      country: 'India',
      latitude: 30.3165,
      longitude: 78.0322,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Haridwar',
      region: 'Uttarakhand',
      country: 'India',
      latitude: 29.9457,
      longitude: 78.1642,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Shimla',
      region: 'Himachal Pradesh',
      country: 'India',
      latitude: 31.1048,
      longitude: 77.1734,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Srinagar',
      region: 'Jammu and Kashmir',
      country: 'India',
      latitude: 34.0837,
      longitude: 74.7973,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Jammu',
      region: 'Jammu and Kashmir',
      country: 'India',
      latitude: 32.7266,
      longitude: 74.8570,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Bhopal',
      region: 'Madhya Pradesh',
      country: 'India',
      latitude: 23.2599,
      longitude: 77.4126,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Indore',
      region: 'Madhya Pradesh',
      country: 'India',
      latitude: 22.7196,
      longitude: 75.8577,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Ujjain',
      region: 'Madhya Pradesh',
      country: 'India',
      latitude: 23.1765,
      longitude: 75.7885,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Raipur',
      region: 'Chhattisgarh',
      country: 'India',
      latitude: 21.2514,
      longitude: 81.6296,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Patna',
      region: 'Bihar',
      country: 'India',
      latitude: 25.5941,
      longitude: 85.1376,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Ranchi',
      region: 'Jharkhand',
      country: 'India',
      latitude: 23.3441,
      longitude: 85.3096,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Bhubaneswar',
      region: 'Odisha',
      country: 'India',
      latitude: 20.2961,
      longitude: 85.8245,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Guwahati',
      region: 'Assam',
      country: 'India',
      latitude: 26.1445,
      longitude: 91.7362,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Nagpur',
      region: 'Maharashtra',
      country: 'India',
      latitude: 21.1458,
      longitude: 79.0882,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Nashik',
      region: 'Maharashtra',
      country: 'India',
      latitude: 19.9975,
      longitude: 73.7898,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Thane',
      region: 'Maharashtra',
      country: 'India',
      latitude: 19.2183,
      longitude: 72.9781,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Panaji',
      region: 'Goa',
      country: 'India',
      latitude: 15.4909,
      longitude: 73.8278,
      ianaTimezone: 'Asia/Kolkata',
      aliases: ['Goa'],
    ),
    BirthplaceCandidate(
      city: 'Mysuru',
      region: 'Karnataka',
      country: 'India',
      latitude: 12.2958,
      longitude: 76.6394,
      ianaTimezone: 'Asia/Kolkata',
      aliases: ['Mysore'],
    ),
    BirthplaceCandidate(
      city: 'Mangaluru',
      region: 'Karnataka',
      country: 'India',
      latitude: 12.9141,
      longitude: 74.8560,
      ianaTimezone: 'Asia/Kolkata',
      aliases: ['Mangalore'],
    ),
    BirthplaceCandidate(
      city: 'Hubballi',
      region: 'Karnataka',
      country: 'India',
      latitude: 15.3647,
      longitude: 75.1240,
      ianaTimezone: 'Asia/Kolkata',
      aliases: ['Hubli'],
    ),
    BirthplaceCandidate(
      city: 'Kochi',
      region: 'Kerala',
      country: 'India',
      latitude: 9.9312,
      longitude: 76.2673,
      ianaTimezone: 'Asia/Kolkata',
      aliases: ['Cochin'],
    ),
    BirthplaceCandidate(
      city: 'Thiruvananthapuram',
      region: 'Kerala',
      country: 'India',
      latitude: 8.5241,
      longitude: 76.9366,
      ianaTimezone: 'Asia/Kolkata',
      aliases: ['Trivandrum'],
    ),
    BirthplaceCandidate(
      city: 'Kozhikode',
      region: 'Kerala',
      country: 'India',
      latitude: 11.2588,
      longitude: 75.7804,
      ianaTimezone: 'Asia/Kolkata',
      aliases: ['Calicut'],
    ),
    BirthplaceCandidate(
      city: 'Coimbatore',
      region: 'Tamil Nadu',
      country: 'India',
      latitude: 11.0168,
      longitude: 76.9558,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Madurai',
      region: 'Tamil Nadu',
      country: 'India',
      latitude: 9.9252,
      longitude: 78.1198,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Salem',
      region: 'Tamil Nadu',
      country: 'India',
      latitude: 11.6643,
      longitude: 78.1460,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Visakhapatnam',
      region: 'Andhra Pradesh',
      country: 'India',
      latitude: 17.6868,
      longitude: 83.2185,
      ianaTimezone: 'Asia/Kolkata',
      aliases: ['Vizag'],
    ),
    BirthplaceCandidate(
      city: 'Vijayawada',
      region: 'Andhra Pradesh',
      country: 'India',
      latitude: 16.5062,
      longitude: 80.6480,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Tirupati',
      region: 'Andhra Pradesh',
      country: 'India',
      latitude: 13.6288,
      longitude: 79.4192,
      ianaTimezone: 'Asia/Kolkata',
    ),
    BirthplaceCandidate(
      city: 'Aurangabad',
      region: 'Maharashtra',
      country: 'India',
      latitude: 19.8762,
      longitude: 75.3433,
      ianaTimezone: 'Asia/Kolkata',
      aliases: ['Chhatrapati Sambhajinagar'],
    ),
    BirthplaceCandidate(
      city: 'Aurangabad',
      region: 'Bihar',
      country: 'India',
      latitude: 24.7521,
      longitude: 84.3742,
      ianaTimezone: 'Asia/Kolkata',
    ),

    // South Asia & Neighboring Regions
    BirthplaceCandidate(
      city: 'Hyderabad',
      region: 'Sindh',
      country: 'Pakistan',
      latitude: 25.3960,
      longitude: 68.3578,
      ianaTimezone: 'Asia/Karachi',
    ),
    BirthplaceCandidate(
      city: 'Karachi',
      region: 'Sindh',
      country: 'Pakistan',
      latitude: 24.8607,
      longitude: 67.0011,
      ianaTimezone: 'Asia/Karachi',
    ),
    BirthplaceCandidate(
      city: 'Lahore',
      region: 'Punjab',
      country: 'Pakistan',
      latitude: 31.5204,
      longitude: 74.3587,
      ianaTimezone: 'Asia/Karachi',
    ),
    BirthplaceCandidate(
      city: 'Kathmandu',
      region: 'Bagmati',
      country: 'Nepal',
      latitude: 27.7172,
      longitude: 85.3240,
      ianaTimezone: 'Asia/Kathmandu',
    ),
    BirthplaceCandidate(
      city: 'Colombo',
      region: 'Western',
      country: 'Sri Lanka',
      latitude: 6.9271,
      longitude: 79.8612,
      ianaTimezone: 'Asia/Colombo',
    ),
    BirthplaceCandidate(
      city: 'Dhaka',
      region: 'Dhaka Division',
      country: 'Bangladesh',
      latitude: 23.8103,
      longitude: 90.4125,
      ianaTimezone: 'Asia/Dhaka',
    ),

    // Middle East, Asia-Pacific, UK, Europe & Americas (incl. duplicate city pairs)
    BirthplaceCandidate(
      city: 'Dubai',
      region: 'Dubai',
      country: 'UAE',
      latitude: 25.2048,
      longitude: 55.2708,
      ianaTimezone: 'Asia/Dubai',
      aliases: ['United Arab Emirates'],
    ),
    BirthplaceCandidate(
      city: 'Abu Dhabi',
      region: 'Abu Dhabi',
      country: 'UAE',
      latitude: 24.4539,
      longitude: 54.3773,
      ianaTimezone: 'Asia/Dubai',
    ),
    BirthplaceCandidate(
      city: 'Doha',
      region: 'Ad-Dawhah',
      country: 'Qatar',
      latitude: 25.2854,
      longitude: 51.5310,
      ianaTimezone: 'Asia/Qatar',
    ),
    BirthplaceCandidate(
      city: 'Riyadh',
      region: 'Riyadh',
      country: 'Saudi Arabia',
      latitude: 24.7136,
      longitude: 46.6753,
      ianaTimezone: 'Asia/Riyadh',
    ),
    BirthplaceCandidate(
      city: 'Singapore',
      region: 'Central',
      country: 'Singapore',
      latitude: 1.3521,
      longitude: 103.8198,
      ianaTimezone: 'Asia/Singapore',
    ),
    BirthplaceCandidate(
      city: 'Tokyo',
      region: 'Tokyo',
      country: 'Japan',
      latitude: 35.6762,
      longitude: 139.6503,
      ianaTimezone: 'Asia/Tokyo',
    ),
    BirthplaceCandidate(
      city: 'London',
      region: 'England',
      country: 'United Kingdom',
      latitude: 51.5074,
      longitude: -0.1278,
      ianaTimezone: 'Europe/London',
      aliases: ['UK'],
    ),
    BirthplaceCandidate(
      city: 'London',
      region: 'Ontario',
      country: 'Canada',
      latitude: 42.9849,
      longitude: -81.2453,
      ianaTimezone: 'America/Toronto',
    ),
    BirthplaceCandidate(
      city: 'Cambridge',
      region: 'England',
      country: 'United Kingdom',
      latitude: 52.2053,
      longitude: 0.1218,
      ianaTimezone: 'Europe/London',
    ),
    BirthplaceCandidate(
      city: 'Cambridge',
      region: 'Massachusetts',
      country: 'United States',
      latitude: 42.3736,
      longitude: -71.1097,
      ianaTimezone: 'America/New_York',
    ),
    BirthplaceCandidate(
      city: 'Salem',
      region: 'Oregon',
      country: 'United States',
      latitude: 44.9429,
      longitude: -123.0351,
      ianaTimezone: 'America/Los_Angeles',
    ),
    BirthplaceCandidate(
      city: 'Salem',
      region: 'Massachusetts',
      country: 'United States',
      latitude: 42.5195,
      longitude: -70.8967,
      ianaTimezone: 'America/New_York',
    ),
    BirthplaceCandidate(
      city: 'Paris',
      region: 'Ile-de-France',
      country: 'France',
      latitude: 48.8566,
      longitude: 2.3522,
      ianaTimezone: 'Europe/Paris',
    ),
    BirthplaceCandidate(
      city: 'Berlin',
      region: 'Berlin',
      country: 'Germany',
      latitude: 52.5200,
      longitude: 13.4050,
      ianaTimezone: 'Europe/Berlin',
    ),
    BirthplaceCandidate(
      city: 'New York',
      region: 'New York',
      country: 'United States',
      latitude: 40.7128,
      longitude: -74.0060,
      ianaTimezone: 'America/New_York',
      aliases: ['NYC', 'New York City'],
    ),
    BirthplaceCandidate(
      city: 'Boston',
      region: 'Massachusetts',
      country: 'United States',
      latitude: 42.3601,
      longitude: -71.0589,
      ianaTimezone: 'America/New_York',
    ),
    BirthplaceCandidate(
      city: 'Chicago',
      region: 'Illinois',
      country: 'United States',
      latitude: 41.8781,
      longitude: -87.6298,
      ianaTimezone: 'America/Chicago',
    ),
    BirthplaceCandidate(
      city: 'Austin',
      region: 'Texas',
      country: 'United States',
      latitude: 30.2672,
      longitude: -97.7431,
      ianaTimezone: 'America/Chicago',
    ),
    BirthplaceCandidate(
      city: 'Denver',
      region: 'Colorado',
      country: 'United States',
      latitude: 39.7392,
      longitude: -104.9903,
      ianaTimezone: 'America/Denver',
    ),
    BirthplaceCandidate(
      city: 'Los Angeles',
      region: 'California',
      country: 'United States',
      latitude: 34.0522,
      longitude: -118.2437,
      ianaTimezone: 'America/Los_Angeles',
      aliases: ['LA'],
    ),
    BirthplaceCandidate(
      city: 'San Francisco',
      region: 'California',
      country: 'United States',
      latitude: 37.7749,
      longitude: -122.4194,
      ianaTimezone: 'America/Los_Angeles',
      aliases: ['SF'],
    ),
    BirthplaceCandidate(
      city: 'San Jose',
      region: 'California',
      country: 'United States',
      latitude: 37.3382,
      longitude: -121.8863,
      ianaTimezone: 'America/Los_Angeles',
    ),
    BirthplaceCandidate(
      city: 'San Jose',
      region: 'San Jose',
      country: 'Costa Rica',
      latitude: 9.9281,
      longitude: -84.0907,
      ianaTimezone: 'America/Costa_Rica',
    ),
    BirthplaceCandidate(
      city: 'Seattle',
      region: 'Washington',
      country: 'United States',
      latitude: 47.6062,
      longitude: -122.3321,
      ianaTimezone: 'America/Los_Angeles',
    ),
    BirthplaceCandidate(
      city: 'Toronto',
      region: 'Ontario',
      country: 'Canada',
      latitude: 43.6532,
      longitude: -79.3832,
      ianaTimezone: 'America/Toronto',
    ),
    BirthplaceCandidate(
      city: 'Vancouver',
      region: 'British Columbia',
      country: 'Canada',
      latitude: 49.2827,
      longitude: -123.1207,
      ianaTimezone: 'America/Vancouver',
    ),
    BirthplaceCandidate(
      city: 'Sydney',
      region: 'New South Wales',
      country: 'Australia',
      latitude: -33.8688,
      longitude: 151.2093,
      ianaTimezone: 'Australia/Sydney',
    ),
    BirthplaceCandidate(
      city: 'Melbourne',
      region: 'Victoria',
      country: 'Australia',
      latitude: -37.8136,
      longitude: 144.9631,
      ianaTimezone: 'Australia/Melbourne',
    ),
    BirthplaceCandidate(
      city: 'Auckland',
      region: 'Auckland',
      country: 'New Zealand',
      latitude: -36.8509,
      longitude: 174.7645,
      ianaTimezone: 'Pacific/Auckland',
    ),
  ];

  /// Search candidates matching user text (used in autocomplete / birthplace disambiguation UI).
  static List<BirthplaceCandidate> searchCandidates(String query, {int limit = 8}) {
    final cleaned = query.trim().toLowerCase();
    if (cleaned.isEmpty) {
      return catalog.take(limit).toList();
    }
    final tokens = cleaned
        .split(RegExp(r'[\s,]+'))
        .where((t) => t.isNotEmpty)
        .toList();
    final scored = <(BirthplaceCandidate, int)>[];
    for (final c in catalog) {
      final hay = [
        c.city.toLowerCase(),
        c.region.toLowerCase(),
        c.country.toLowerCase(),
        ...c.aliases.map((a) => a.toLowerCase()),
      ].join(' ');
      final matchesAll = tokens.every(hay.contains);
      if (!matchesAll) continue;
      int score = 10;
      if (c.displayLabel.toLowerCase() == cleaned) score += 100;
      if (c.city.toLowerCase() == cleaned) score += 50;
      if (c.aliases.any((a) => a.toLowerCase() == cleaned)) score += 45;
      if (c.city.toLowerCase().startsWith(tokens.first)) score += 20;
      scored.add((c, score));
    }
    scored.sort((a, b) => b.$2.compareTo(a.$2));
    return scored.take(limit).map((e) => e.$1).toList();
  }

  /// Resolves a [BirthDetails] record cleanly without inventing missing places.
  static BirthplaceResolutionResult resolve(BirthDetails details) {
    final place = details.placeOfBirth.trim();
    if (details.latitude != null &&
        details.longitude != null &&
        details.timezone != null &&
        details.timezone!.trim().isNotEmpty) {
      final matched = searchCandidates(place, limit: 1);
      final label = place.isNotEmpty
          ? place
          : (matched.isNotEmpty ? matched.first.displayLabel : 'Custom Coordinates');
      final parts = label.split(',').map((s) => s.trim()).toList();
      return BirthplaceResolutionResult(
        status: BirthplaceResolutionStatus.resolved,
        resolved: BirthplaceCandidate(
          city: parts.isNotEmpty ? parts[0] : label,
          region: parts.length > 1 ? parts[1] : '',
          country: parts.length > 2 ? parts[2] : '',
          latitude: details.latitude!,
          longitude: details.longitude!,
          ianaTimezone: details.timezone!.trim(),
        ),
        message: 'Verified birthplace coordinates and historical timezone.',
      );
    }

    if (place.isEmpty || place.toLowerCase() == 'not set') {
      return const BirthplaceResolutionResult(
        status: BirthplaceResolutionStatus.missing,
        message: 'Add your birthplace to compute accurate Lagna, houses, and local Sunrise/Sunset.',
      );
    }

    final normalized = place.toLowerCase();
    // Exact full label match first
    for (final c in catalog) {
      if (c.displayLabel.toLowerCase() == normalized) {
        return BirthplaceResolutionResult(
          status: BirthplaceResolutionStatus.resolved,
          resolved: c,
          candidates: [c],
          message: 'Resolved ${c.displayLabel}.',
        );
      }
    }

    // Direct city / alias match check for ambiguity (e.g. "Hyderabad", "Salem", "London")
    final directMatches = catalog.where((c) {
      return c.city.toLowerCase() == normalized ||
          c.aliases.any((a) => a.toLowerCase() == normalized);
    }).toList();

    if (directMatches.length == 1) {
      final only = directMatches.first;
      return BirthplaceResolutionResult(
        status: BirthplaceResolutionStatus.resolved,
        resolved: only,
        candidates: directMatches,
        message: 'Resolved ${only.displayLabel}.',
      );
    }
    if (directMatches.length > 1) {
      return BirthplaceResolutionResult(
        status: BirthplaceResolutionStatus.ambiguous,
        candidates: directMatches,
        message: 'Multiple cities match "$place". Please confirm the state and country.',
      );
    }

    // Token-based search fallback (e.g. "Pune, India" or "Hyderabad, India")
    final tokenMatches = searchCandidates(place, limit: 6);
    if (tokenMatches.length == 1) {
      final only = tokenMatches.first;
      return BirthplaceResolutionResult(
        status: BirthplaceResolutionStatus.resolved,
        resolved: only,
        candidates: tokenMatches,
        message: 'Resolved ${only.displayLabel}.',
      );
    }
    if (tokenMatches.length > 1) {
      return BirthplaceResolutionResult(
        status: BirthplaceResolutionStatus.ambiguous,
        candidates: tokenMatches,
        message: 'Multiple locations match "$place". Please select the exact birthplace.',
      );
    }

    return BirthplaceResolutionResult(
      status: BirthplaceResolutionStatus.unresolved,
      message:
          'Could not verify coordinates for "$place". Select a city from the directory or enter coordinates & timezone.',
    );
  }

  /// Parses common local time formats ("06:45", "6:45 AM", "18:30:00", "2:30 PM").
  static ParsedBirthTime parseBirthTime(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return const ParsedBirthTime.invalid();
    final lower = trimmed.toLowerCase();
    if (lower == 'unknown' ||
        lower == 'not provided' ||
        lower == 'not set' ||
        lower == 'na' ||
        lower == 'n/a') {
      return const ParsedBirthTime.invalid();
    }

    final match12 = RegExp(r'^(\d{1,2}):(\d{2})(?::(\d{2}))?\s*(am|pm)$', caseSensitive: false)
        .firstMatch(trimmed);
    if (match12 != null) {
      var h = int.parse(match12.group(1)!);
      final m = int.parse(match12.group(2)!);
      final s = int.tryParse(match12.group(3) ?? '0') ?? 0;
      final mer = match12.group(4)!.toLowerCase();
      if (h < 1 || h > 12 || m < 0 || m > 59 || s < 0 || s > 59) {
        return const ParsedBirthTime.invalid();
      }
      if (mer == 'am') {
        if (h == 12) h = 0;
      } else {
        if (h != 12) h += 12;
      }
      return ParsedBirthTime(
        isValid: true,
        hour24: h,
        minute: m,
        second: s,
        normalizedHhMm: '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}',
      );
    }

    final match24 = RegExp(r'^(\d{1,2}):(\d{2})(?::(\d{2}))?$').firstMatch(trimmed);
    if (match24 != null) {
      final h = int.parse(match24.group(1)!);
      final m = int.parse(match24.group(2)!);
      final s = int.tryParse(match24.group(3) ?? '0') ?? 0;
      if (h < 0 || h > 23 || m < 0 || m > 59 || s < 0 || s > 59) {
        return const ParsedBirthTime.invalid();
      }
      return ParsedBirthTime(
        isValid: true,
        hour24: h,
        minute: m,
        second: s,
        normalizedHhMm: '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}',
      );
    }

    return const ParsedBirthTime.invalid();
  }
}

/// Converts local date + time into exact UTC using historical IANA zone & DST
/// rules (pure Dart, zero dependency on device local timezone).
class HistoricalTimezoneResolver {
  HistoricalTimezoneResolver._();

  static const List<String> supportedTimezones = [
    'Asia/Kolkata',
    'Asia/Kathmandu',
    'Asia/Colombo',
    'Asia/Karachi',
    'Asia/Dhaka',
    'Asia/Dubai',
    'Asia/Qatar',
    'Asia/Riyadh',
    'Asia/Singapore',
    'Asia/Tokyo',
    'Europe/London',
    'Europe/Paris',
    'Europe/Berlin',
    'America/New_York',
    'America/Chicago',
    'America/Denver',
    'America/Los_Angeles',
    'America/Phoenix',
    'America/Toronto',
    'America/Vancouver',
    'America/Costa_Rica',
    'Australia/Sydney',
    'Australia/Melbourne',
    'Pacific/Auckland',
    'UTC',
  ];

  static TimeConversionResult toUtc({
    required DateTime localDate,
    required int hour24,
    required int minute,
    required int second,
    required String ianaTimezone,
  }) {
    final y = localDate.year;
    final mo = localDate.month;
    final d = localDate.day;
    final wallUtcRef = DateTime.utc(y, mo, d, hour24, minute, second);
    final tz = ianaTimezone.trim();

    final (offsetMin, isDst, note) = _resolveHistoricalOffset(tz, wallUtcRef);
    final utcMoment = wallUtcRef.subtract(Duration(minutes: offsetMin));
    return TimeConversionResult(
      utcDateTime: utcMoment,
      utcOffsetMinutes: offsetMin,
      isDstActive: isDst,
      ianaTimezone: tz,
      explanationNote: note,
    );
  }

  static (int, bool, String) _resolveHistoricalOffset(
    String tz,
    DateTime wallLocalAsUtc,
  ) {
    final y = wallLocalAsUtc.year;

    // 1. India (Asia/Kolkata) — includes WWII IST +06:30 DST (Sep 1 1942 - Oct 15 1945)
    if (tz == 'Asia/Kolkata' || tz == 'Asia/Calcutta' || tz == 'IST') {
      final ww2Start = DateTime.utc(1942, 9, 1, 0, 0);
      final ww2End = DateTime.utc(1945, 10, 15, 0, 0);
      if (!wallLocalAsUtc.isBefore(ww2Start) && wallLocalAsUtc.isBefore(ww2End)) {
        return (390, true, 'India War Time DST (UTC+06:30, 1942–1945)');
      }
      return (330, false, 'IST Standard Time (UTC+05:30)');
    }

    if (tz == 'Asia/Kathmandu') {
      if (!wallLocalAsUtc.isBefore(DateTime.utc(1986, 1, 1))) {
        return (345, false, 'Nepal Time (UTC+05:45)');
      }
      return (330, false, 'Historical Nepal Time pre-1986 (UTC+05:30)');
    }

    if (tz == 'Asia/Colombo') {
      // Sri Lanka shifted +06:30 (May-Oct 1996) and +06:00 (Oct 1996-Apr 2006)
      if (!wallLocalAsUtc.isBefore(DateTime.utc(1996, 5, 25)) &&
          wallLocalAsUtc.isBefore(DateTime.utc(1996, 10, 26))) {
        return (390, false, 'Sri Lanka 1996 offset (UTC+06:30)');
      }
      if (!wallLocalAsUtc.isBefore(DateTime.utc(1996, 10, 26)) &&
          wallLocalAsUtc.isBefore(DateTime.utc(2006, 4, 15))) {
        return (360, false, 'Sri Lanka 1996–2006 offset (UTC+06:00)');
      }
      return (330, false, 'Sri Lanka Standard Time (UTC+05:30)');
    }

    if (tz == 'Asia/Karachi') {
      // Pakistan observed DST in 2002 (Apr 7 - Oct 5), 2008 (Jun 1 - Oct 31), 2009 (Apr 15 - Oct 31)
      final inDst = _inRange(wallLocalAsUtc, DateTime.utc(2002, 4, 7), DateTime.utc(2002, 10, 5)) ||
          _inRange(wallLocalAsUtc, DateTime.utc(2008, 6, 1), DateTime.utc(2008, 11, 1)) ||
          _inRange(wallLocalAsUtc, DateTime.utc(2009, 4, 15), DateTime.utc(2009, 11, 1));
      return inDst
          ? (360, true, 'Pakistan Daylight Time (UTC+06:00)')
          : (300, false, 'Pakistan Standard Time (UTC+05:00)');
    }

    if (tz == 'Asia/Dhaka') {
      final inDst = _inRange(wallLocalAsUtc, DateTime.utc(2009, 6, 19, 23), DateTime.utc(2009, 12, 31, 23));
      return inDst
          ? (420, true, 'Bangladesh DST 2009 (UTC+07:00)')
          : (360, false, 'Bangladesh Standard Time (UTC+06:00)');
    }

    if (tz == 'Asia/Dubai' || tz == 'Asia/Muscat') {
      return (240, false, 'Gulf Standard Time (UTC+04:00)');
    }
    if (tz == 'Asia/Riyadh' || tz == 'Asia/Qatar') {
      return (180, false, 'Arabia Standard Time (UTC+03:00)');
    }
    if (tz == 'Asia/Singapore') {
      if (!wallLocalAsUtc.isBefore(DateTime.utc(1982, 1, 1))) {
        return (480, false, 'Singapore Standard Time (UTC+08:00)');
      }
      return (450, false, 'Historical Singapore Time pre-1982 (UTC+07:30)');
    }
    if (tz == 'Asia/Tokyo') {
      return (540, false, 'Japan Standard Time (UTC+09:00)');
    }
    if (tz == 'America/Costa_Rica') {
      return (-360, false, 'Central Standard Time Costa Rica (UTC-06:00)');
    }
    if (tz == 'America/Phoenix') {
      return (-420, false, 'Mountain Standard Time Arizona (UTC-07:00, no DST)');
    }

    // US & Canada zones following North American DST rules
    const naBaseOffsets = <String, int>{
      'America/New_York': -300,
      'America/Toronto': -300,
      'America/Chicago': -360,
      'America/Denver': -420,
      'America/Los_Angeles': -480,
      'America/Vancouver': -480,
    };
    if (naBaseOffsets.containsKey(tz)) {
      final base = naBaseOffsets[tz]!;
      final isDst = _isNorthAmericaDst(y, wallLocalAsUtc);
      return (
        isDst ? base + 60 : base,
        isDst,
        isDst
            ? '$tz Daylight Saving Time active (+1h)'
            : '$tz Standard Time',
      );
    }

    // UK (Europe/London)
    if (tz == 'Europe/London') {
      // 1968-10-27 to 1971-10-31 UK stayed on BST (UTC+01:00) year-round
      if (_inRange(wallLocalAsUtc, DateTime.utc(1968, 2, 18), DateTime.utc(1971, 10, 31))) {
        return (60, true, 'British Standard Time 1968–1971 (UTC+01:00)');
      }
      final isDst = _isEuDst(y, wallLocalAsUtc);
      return (
        isDst ? 60 : 0,
        isDst,
        isDst ? 'British Summer Time (UTC+01:00)' : 'Greenwich Mean Time (UTC+00:00)',
      );
    }

    // Continental Europe (Paris / Berlin CET/CEST)
    if (tz == 'Europe/Paris' || tz == 'Europe/Berlin') {
      final isDst = _isEuDst(y, wallLocalAsUtc);
      return (
        isDst ? 120 : 60,
        isDst,
        isDst ? 'Central European Summer Time (UTC+02:00)' : 'Central European Time (UTC+01:00)',
      );
    }

    // Australia (Sydney / Melbourne)
    if (tz == 'Australia/Sydney' || tz == 'Australia/Melbourne') {
      final isDst = _isSouthEastAustraliaDst(y, wallLocalAsUtc);
      return (
        isDst ? 660 : 600,
        isDst,
        isDst ? 'Australian Eastern Daylight Time (UTC+11:00)' : 'Australian Eastern Standard Time (UTC+10:00)',
      );
    }

    // New Zealand
    if (tz == 'Pacific/Auckland') {
      final isDst = _isNewZealandDst(y, wallLocalAsUtc);
      return (
        isDst ? 780 : 720,
        isDst,
        isDst ? 'New Zealand Daylight Time (UTC+13:00)' : 'New Zealand Standard Time (UTC+12:00)',
      );
    }

    // Fixed offset fallback: e.g. "UTC+05:30", "+05:30", "-04:00", "UTC"
    if (tz == 'UTC' || tz == 'GMT') {
      return (0, false, 'Coordinated Universal Time (UTC+00:00)');
    }
    final fixedMatch = RegExp(r'^(?:UTC|GMT)?\s*([+-])\s*(\d{1,2}):?(\d{2})?$', caseSensitive: false)
        .firstMatch(tz);
    if (fixedMatch != null) {
      final sign = fixedMatch.group(1) == '-' ? -1 : 1;
      final h = int.parse(fixedMatch.group(2)!);
      final m = int.tryParse(fixedMatch.group(3) ?? '0') ?? 0;
      return (sign * (h * 60 + m), false, 'Explicit offset ($tz)');
    }

    return (0, false, 'Unrecognized zone "$tz" treated as UTC+00:00');
  }

  static bool _inRange(DateTime t, DateTime start, DateTime end) =>
      !t.isBefore(start) && t.isBefore(end);

  static DateTime _nthWeekday(int year, int month, int weekday, int n) {
    final first = DateTime.utc(year, month, 1);
    final diff = (weekday - first.weekday + 7) % 7;
    return DateTime.utc(year, month, 1 + diff + (n - 1) * 7, 2, 0);
  }

  static DateTime _lastWeekday(int year, int month, int weekday, {int hour = 2}) {
    final nextMonth = month == 12 ? DateTime.utc(year + 1, 1, 1) : DateTime.utc(year, month + 1, 1);
    final lastDay = nextMonth.subtract(const Duration(days: 1));
    final diff = (lastDay.weekday - weekday + 7) % 7;
    return DateTime.utc(year, month, lastDay.day - diff, hour, 0);
  }

  static bool _isNorthAmericaDst(int y, DateTime wall) {
    if (y >= 2007) {
      final start = _nthWeekday(y, 3, DateTime.sunday, 2);
      final end = _nthWeekday(y, 11, DateTime.sunday, 1);
      return _inRange(wall, start, end);
    }
    if (y >= 1987) {
      final start = _nthWeekday(y, 4, DateTime.sunday, 1);
      final end = _lastWeekday(y, 10, DateTime.sunday);
      return _inRange(wall, start, end);
    }
    if (y >= 1967) {
      final start = _lastWeekday(y, 4, DateTime.sunday);
      final end = _lastWeekday(y, 10, DateTime.sunday);
      return _inRange(wall, start, end);
    }
    return false;
  }

  static bool _isEuDst(int y, DateTime wall) {
    if (y < 1981) return false;
    final start = _lastWeekday(y, 3, DateTime.sunday, hour: 1);
    final endMonth = y >= 1996 ? 10 : 9;
    final end = _lastWeekday(y, endMonth, DateTime.sunday, hour: 2);
    return _inRange(wall, start, end);
  }

  static bool _isSouthEastAustraliaDst(int y, DateTime wall) {
    if (y < 1971) return false;
    // Southern hemisphere DST spans Oct -> Mar/Apr across year boundary
    final start = y >= 2008
        ? _nthWeekday(y, 10, DateTime.sunday, 1)
        : _lastWeekday(y, 10, DateTime.sunday);
    final end = y >= 2008
        ? _nthWeekday(y, 4, DateTime.sunday, 1)
        : _lastWeekday(y, 3, DateTime.sunday);
    return !wall.isBefore(start) || wall.isBefore(end);
  }

  static bool _isNewZealandDst(int y, DateTime wall) {
    if (y < 1974) return false;
    final start = _lastWeekday(y, 9, DateTime.sunday);
    final end = _nthWeekday(y, 4, DateTime.sunday, 1);
    return !wall.isBefore(start) || wall.isBefore(end);
  }
}
