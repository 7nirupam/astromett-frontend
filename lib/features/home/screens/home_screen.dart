import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/responsive.dart';
import '../../../services/demo_profile_fixture.dart';
import '../../astrology/models/astrology_models.dart';
import '../../astrology/providers/astrology_provider.dart';
import '../../authentication/providers/auth_provider.dart';
import '../../discover/providers/discover_provider.dart';
import '../../notifications/providers/notifications_provider.dart';
import '../../profile/providers/profile_photos_provider.dart';
import '../../profile/widgets/rashi_metadata.dart';
import '../../rewards/providers/rewards_provider.dart';
import '../../shop/providers/shop_provider.dart';
import '../../wallet/providers/wallet_provider.dart';
import '../widgets/daily_cosmic_energy_card.dart';
import '../widgets/home_curated_store_section.dart';
import '../widgets/home_greeting_header.dart';
import '../widgets/home_matches_section.dart';
import '../widgets/home_quick_actions_grid.dart';
import '../widgets/home_referral_banner.dart';
import '../widgets/home_tokens.dart';
import '../widgets/home_top_bar.dart';

/// Unified Superapp Home dashboard faithfully built from
/// `astromett_home_dashboard.html` and `astromett_design_system.md`,
/// connected to real Riverpod state without fabricated matches, products,
/// horoscope predictions, or wallet/reward balances.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = HomeTokens.of(context);
    final screen = Responsive.of(context);
    final isMobile = screen == ScreenSize.mobile;
    final isDesktop = screen == ScreenSize.desktop;

    final auth = ref.watch(authProvider);
    final user = auth.currentUser ?? DemoProfileFixture.demoUser;
    ref.watch(profilePhotosProvider);
    final primaryPhoto = ref.read(profilePhotosProvider.notifier).primaryPhoto;
    final wallet = ref.watch(walletProvider);
    final shop = ref.watch(shopProvider);
    final rewards = ref.watch(rewardsProvider);
    final astrology = ref.watch(astrologyProvider);
    final profiles = ref.watch(discoverProfilesProvider);
    final notifications = ref.watch(notificationsProvider);

    final DailyHoroscope? dailyHoroscope = _resolveUserHoroscope(
      astrology.horoscopes,
      user.birthDetails.rashi,
      user.moonSign,
      user.zodiacSign,
    );

    final horizontalPad = isMobile ? 16.0 : (isDesktop ? 32.0 : 24.0);
    final verticalPad = isMobile ? 20.0 : 24.0;

    final bodyScroll = SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        horizontalPad,
        verticalPad,
        horizontalPad,
        isMobile ? 28.0 : 36.0,
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isDesktop ? 1120 : 880),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HomeGreetingHeader(
                tokens: tokens,
                user: user,
                isMobile: isMobile,
                rewardPoints: rewards.points,
                cashBalance: wallet.cashBalance,
                cartCount: shop.cartCount,
                unreadNotifications: notifications.unreadCount,
                avatarBytes: primaryPhoto?.bytes,
              ),
              const SizedBox(height: 24),
              DailyCosmicEnergyCard(tokens: tokens, horoscope: dailyHoroscope),
              const SizedBox(height: 24),
              HomeQuickActionsGrid(tokens: tokens, isMobile: isMobile),
              const SizedBox(height: 24),
              HomeMatchesSection(tokens: tokens, profiles: profiles),
              const SizedBox(height: 24),
              HomeCuratedStoreSection(tokens: tokens, products: shop.products),
              const SizedBox(height: 24),
              HomeReferralBanner(tokens: tokens, rewards: rewards),
            ],
          ),
        ),
      ),
    );

    return ColoredBox(
      color: tokens.background,
      child: isMobile
          ? Column(
              children: [
                HomeMobileTopBar(
                  tokens: tokens,
                  cashBalance: wallet.cashBalance,
                  cartCount: shop.cartCount,
                  userInitials: user.initials,
                  avatarBytes: primaryPhoto?.bytes,
                ),
                Expanded(child: bodyScroll),
              ],
            )
          : bodyScroll,
    );
  }

  static DailyHoroscope? _resolveUserHoroscope(
    List<DailyHoroscope> horoscopes,
    String? rashi,
    String moonSign,
    String zodiacSign,
  ) {
    if (horoscopes.isEmpty) return null;
    final raw = (rashi != null && rashi.trim().isNotEmpty)
        ? rashi
        : (moonSign.trim().isNotEmpty ? moonSign : zodiacSign);
    final meta = RashiMetadata.findByAny(raw);
    final sanskrit = meta.sanskrit.toLowerCase();
    final english = meta.english.toLowerCase();
    final sun = zodiacSign.trim().toLowerCase();

    for (final h in horoscopes) {
      final s = h.sign.trim().toLowerCase();
      if (s == sanskrit || s == english) return h;
    }
    for (final h in horoscopes) {
      if (h.sign.trim().toLowerCase() == sun) return h;
    }
    return null;
  }
}
