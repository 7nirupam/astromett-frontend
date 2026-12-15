import 'package:flutter/material.dart';

/// Metadata for each of the 12 Vedic Rashis paired with their Western Sun/Zodiac
/// equivalents and representative Material icons from `astromett_birth_rashi_setup.html`.
@immutable
class RashiMeta {
  const RashiMeta({
    required this.sanskrit,
    required this.english,
    required this.icon,
  });

  final String sanskrit;
  final String english;
  final IconData icon;
}

class RashiMetadata {
  RashiMetadata._();

  static const List<RashiMeta> all = [
    RashiMeta(
      sanskrit: 'Mesha',
      english: 'Aries',
      icon: Icons.local_fire_department_outlined,
    ),
    RashiMeta(
      sanskrit: 'Vrishabha',
      english: 'Taurus',
      icon: Icons.spa_outlined,
    ),
    RashiMeta(sanskrit: 'Mithuna', english: 'Gemini', icon: Icons.air_rounded),
    RashiMeta(
      sanskrit: 'Karka',
      english: 'Cancer',
      icon: Icons.water_drop_outlined,
    ),
    RashiMeta(
      sanskrit: 'Simha',
      english: 'Leo',
      icon: Icons.wb_sunny_outlined,
    ),
    RashiMeta(sanskrit: 'Kanya', english: 'Virgo', icon: Icons.eco_outlined),
    RashiMeta(sanskrit: 'Tula', english: 'Libra', icon: Icons.balance_rounded),
    RashiMeta(
      sanskrit: 'Vrishchika',
      english: 'Scorpio',
      icon: Icons.nightlight_outlined,
    ),
    RashiMeta(
      sanskrit: 'Dhanu',
      english: 'Sagittarius',
      icon: Icons.explore_outlined,
    ),
    RashiMeta(
      sanskrit: 'Makara',
      english: 'Capricorn',
      icon: Icons.terrain_outlined,
    ),
    RashiMeta(
      sanskrit: 'Kumbha',
      english: 'Aquarius',
      icon: Icons.waves_rounded,
    ),
    RashiMeta(
      sanskrit: 'Meena',
      english: 'Pisces',
      icon: Icons.auto_awesome_outlined,
    ),
  ];

  static RashiMeta findByAny(String value) {
    final normalized = value.trim().toLowerCase();
    for (final item in all) {
      if (item.sanskrit.toLowerCase() == normalized ||
          item.english.toLowerCase() == normalized) {
        return item;
      }
    }
    return all[6]; // Tula / Libra default
  }

  static String sanskritFor(String signOrRashi) =>
      findByAny(signOrRashi).sanskrit;

  static String englishFor(String signOrRashi) =>
      findByAny(signOrRashi).english;

  /// Computes the Western Tropical Sun sign purely deterministically from solar
  /// calendar [dob], keeping Sun sign strictly independent of Moon Rashi.
  static String sunSignForDate(DateTime dob) {
    final m = dob.month;
    final d = dob.day;
    if ((m == 3 && d >= 21) || (m == 4 && d <= 19)) return 'Aries';
    if ((m == 4 && d >= 20) || (m == 5 && d <= 20)) return 'Taurus';
    if ((m == 5 && d >= 21) || (m == 6 && d <= 20)) return 'Gemini';
    if ((m == 6 && d >= 21) || (m == 7 && d <= 22)) return 'Cancer';
    if ((m == 7 && d >= 23) || (m == 8 && d <= 22)) return 'Leo';
    if ((m == 8 && d >= 23) || (m == 9 && d <= 22)) return 'Virgo';
    if ((m == 9 && d >= 23) || (m == 10 && d <= 22)) return 'Libra';
    if ((m == 10 && d >= 23) || (m == 11 && d <= 21)) return 'Scorpio';
    if ((m == 11 && d >= 22) || (m == 12 && d <= 21)) return 'Sagittarius';
    if ((m == 12 && d >= 22) || (m == 1 && d <= 19)) return 'Capricorn';
    if ((m == 1 && d >= 20) || (m == 2 && d <= 18)) return 'Aquarius';
    return 'Pisces';
  }
}
