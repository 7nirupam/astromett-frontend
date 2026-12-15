import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/admin/screens/admin_screens.dart';
import '../../features/ai_assistant/screens/ai_chat_screen.dart';
import '../../features/ai_assistant/screens/ai_subscreens.dart';
import '../../features/ai_assistant/screens/chat_history_screen.dart';
import '../../features/astrologer/screens/astrologer_detail_and_booking_screens.dart';
import '../../features/astrologer/screens/astrologer_list_screen.dart';
import '../../features/astrologer_auth/screens/astrologer_auth_screens.dart';
import '../../features/astrology/screens/astrology_hub_screen.dart';
import '../../features/astrology/screens/astrology_subscreens.dart';
import '../../features/astrology/screens/kundali_screen.dart';
import '../../features/authentication/providers/auth_provider.dart';
import '../../features/authentication/screens/forgot_password_screen.dart';
import '../../features/authentication/screens/login_screen.dart';
import '../../features/authentication/screens/onboarding_screen.dart';
import '../../features/authentication/screens/register_screen.dart';
import '../../features/authentication/screens/verify_contact_screen.dart';
import '../../features/compatibility/screens/compatibility_screen.dart';
import '../../features/discover/screens/discover_filters_screen.dart';
import '../../features/discover/screens/discover_screen.dart';
import '../../features/discover/screens/profile_detail_screen.dart';
import '../../features/follow/screens/follow_list_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/notifications/providers/notifications_provider.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/private_chat/providers/chat_provider.dart';
import '../../features/private_chat/screens/conversation_list_screen.dart';
import '../../features/private_chat/screens/message_requests_screen.dart';
import '../../features/private_chat/screens/private_chat_screen.dart';
import '../../features/profile/screens/profile_screens.dart';
import '../../features/rewards/screens/rewards_screens.dart';
import '../../features/shop/screens/shop_screens.dart';
import '../../features/wallet/screens/wallet_screens.dart';
import '../../shared/layouts/astromett_shell.dart';
import '../constants/route_paths.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen(authProvider, (_, _) => refreshNotifier.refresh());
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: RoutePaths.login,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final path = state.matchedLocation;
      final isMemberAuthRoute =
          path == RoutePaths.login ||
          path == RoutePaths.register ||
          path == RoutePaths.forgotPassword ||
          path == RoutePaths.resetPassword;
      final isAstrologerAuthRoute =
          path == RoutePaths.astrologerLogin ||
          path == RoutePaths.astrologerRegister ||
          path == RoutePaths.astrologerForgotPassword ||
          path == RoutePaths.astrologerResetPassword;
      final isAuthRoute = isMemberAuthRoute || isAstrologerAuthRoute;

      if (!authState.isAuthenticated) {
        if (isAuthRoute) return null;
        return path.startsWith('/astrologer/')
            ? RoutePaths.astrologerLogin
            : RoutePaths.login;
      }
      if (!authState.isVerified) {
        return path == RoutePaths.verifyContact
            ? null
            : RoutePaths.verifyContact;
      }

      if (authState.isAstrologer) {
        if (!authState.isAstrologerApproved) {
          return path == RoutePaths.astrologerStatus
              ? null
              : RoutePaths.astrologerStatus;
        }
        return path == RoutePaths.astrologerPortal
            ? null
            : RoutePaths.astrologerPortal;
      }

      if (authState.needsOnboarding) {
        return path == RoutePaths.onboarding ? null : RoutePaths.onboarding;
      }
      if (isAuthRoute ||
          path == RoutePaths.verifyContact ||
          path == RoutePaths.onboarding ||
          path == RoutePaths.astrologerStatus ||
          path == RoutePaths.astrologerPortal ||
          path.startsWith('${RoutePaths.astrologerPortal}/')) {
        return RoutePaths.home;
      }
      if (path.startsWith(RoutePaths.admin) && !authState.isAdmin) {
        return RoutePaths.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: RoutePaths.login,
        builder: (_, state) => LoginScreen(
          initialReferralCode: state.uri.queryParameters['ref'],
        ),
      ),
      GoRoute(
        path: RoutePaths.register,
        builder: (_, state) => RegisterScreen(
          initialReferralCode: state.uri.queryParameters['ref'],
        ),
      ),
      GoRoute(
        path: RoutePaths.forgotPassword,
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: RoutePaths.resetPassword,
        builder: (_, _) => const PasswordResetConfirmScreen(),
      ),
      GoRoute(
        path: RoutePaths.verifyContact,
        builder: (_, _) => const VerifyContactScreen(),
      ),
      GoRoute(
        path: RoutePaths.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: RoutePaths.astrologerLogin,
        builder: (_, _) => const AstrologerLoginScreen(),
      ),
      GoRoute(
        path: RoutePaths.astrologerRegister,
        builder: (_, _) => const AstrologerRegisterScreen(),
      ),
      GoRoute(
        path: RoutePaths.astrologerForgotPassword,
        builder: (_, _) =>
            const ForgotPasswordScreen(isAstrologerPortal: true),
      ),
      GoRoute(
        path: RoutePaths.astrologerResetPassword,
        builder: (_, _) =>
            const PasswordResetConfirmScreen(isAstrologerPortal: true),
      ),
      GoRoute(
        path: RoutePaths.astrologerStatus,
        builder: (_, _) => const AstrologerApprovalStatusScreen(),
      ),
      GoRoute(
        path: RoutePaths.astrologerPortal,
        builder: (_, _) => const AstrologerPortalScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => Consumer(
          builder: (context, shellRef, _) {
            final authState = shellRef.watch(authProvider);
            final unreadNotifications = shellRef
                .watch(notificationsProvider)
                .unreadCount;
            final unreadChats = shellRef
                .watch(chatProvider)
                .conversations
                .fold<int>(0, (sum, conv) => sum + conv.unreadCount);
            final user = authState.currentUser;
            return AstromettShell(
              currentPath: state.matchedLocation,
              isAdmin: authState.isAdmin,
              unreadNotifications: unreadNotifications,
              unreadChats: unreadChats,
              userName: user?.fullName ?? 'Demo User',
              userInitials: user?.initials ?? 'DU',
              zodiacSign: user?.zodiacSign ?? 'Libra',
              child: child,
            );
          },
        ),
        routes: [
          // Home & Notifications
          GoRoute(path: RoutePaths.home, builder: (_, _) => const HomeScreen()),
          GoRoute(
            path: RoutePaths.notifications,
            builder: (_, _) => const NotificationsScreen(),
          ),
          GoRoute(
            path: RoutePaths.notificationPreferences,
            builder: (_, _) => const NotificationPreferencesScreen(),
          ),

          // Discover & Compatibility
          GoRoute(
            path: RoutePaths.discover,
            builder: (_, _) => const DiscoverScreen(),
          ),
          GoRoute(
            path: RoutePaths.discoverFilters,
            builder: (_, _) => const DiscoverFiltersScreen(),
          ),
          GoRoute(
            path: RoutePaths.profileDetail,
            builder: (_, state) => ProfileDetailScreen(
              userId: state.pathParameters['userId'] ?? '',
            ),
          ),
          GoRoute(
            path: RoutePaths.compatibility,
            builder: (_, state) => CompatibilityScreen(
              userId: state.pathParameters['userId'] ?? '',
            ),
          ),

          // Private Chats
          GoRoute(
            path: RoutePaths.chats,
            builder: (_, _) => const ConversationListScreen(),
          ),
          GoRoute(
            path: RoutePaths.chatThread,
            builder: (_, state) => PrivateChatScreen(
              conversationId: state.pathParameters['conversationId'] ?? '',
            ),
          ),
          GoRoute(
            path: RoutePaths.messageRequests,
            builder: (_, _) => const MessageRequestsScreen(),
          ),
          GoRoute(
            path: RoutePaths.chatSettings,
            builder: (_, _) => const ChatSettingsScreen(),
          ),

          // AI Assistant (Section 5.7)
          GoRoute(
            path: RoutePaths.aiAssistant,
            builder: (_, state) => AiChatScreen(
              initialPrompt: state.uri.queryParameters['prompt'],
            ),
          ),
          GoRoute(
            path: RoutePaths.aiHistory,
            builder: (_, _) => const ChatHistoryScreen(),
          ),
          GoRoute(
            path: RoutePaths.aiSuggested,
            builder: (_, _) => const AiSuggestedQuestionsScreen(),
          ),
          GoRoute(
            path: RoutePaths.aiSettings,
            builder: (_, _) => const AiSettingsScreen(),
          ),

          // Astrology (Section 5.8)
          GoRoute(
            path: RoutePaths.astrology,
            builder: (_, _) => const AstrologyHubScreen(),
          ),
          GoRoute(
            path: RoutePaths.kundali,
            builder: (_, state) {
              final tabParam = int.tryParse(state.uri.queryParameters['tab'] ?? '0') ?? 0;
              return KundaliScreen(initialTabIndex: tabParam);
            },
          ),
          GoRoute(
            path: RoutePaths.dailyHoroscope,
            builder: (_, _) => const DailyHoroscopeScreen(),
          ),
          GoRoute(
            path: RoutePaths.zodiacInfo,
            builder: (_, _) => const ZodiacInfoScreen(),
          ),
          GoRoute(
            path: RoutePaths.cosmicCalendar,
            builder: (_, _) => const CosmicCalendarScreen(),
          ),

          // Chat with Astrologer (Section 5.9)
          GoRoute(
            path: RoutePaths.astrologers,
            builder: (_, _) => const AstrologerListScreen(),
          ),
          GoRoute(
            path: RoutePaths.astrologerProfile,
            builder: (_, state) => AstrologerProfileScreen(
              astrologerId: state.pathParameters['astrologerId'] ?? '',
            ),
          ),
          GoRoute(
            path: RoutePaths.astrologerBooking,
            builder: (_, state) => AstrologerBookingScreen(
              astrologerId: state.pathParameters['astrologerId'] ?? '',
            ),
          ),
          GoRoute(
            path: RoutePaths.astrologerConsultation,
            builder: (_, state) => AstrologerConsultationScreen(
              astrologerId: state.pathParameters['astrologerId'] ?? '',
            ),
          ),

          // Astro Shop (Section 5.10)
          GoRoute(
            path: RoutePaths.shop,
            builder: (_, _) => const ShopProductsScreen(),
          ),
          GoRoute(
            path: RoutePaths.productDetail,
            builder: (_, state) => ProductDetailScreen(
              productId: state.pathParameters['productId'] ?? '',
            ),
          ),
          GoRoute(path: RoutePaths.cart, builder: (_, _) => const CartScreen()),
          GoRoute(
            path: RoutePaths.checkout,
            builder: (_, _) => const CheckoutScreen(),
          ),
          GoRoute(
            path: RoutePaths.orders,
            builder: (_, _) => const OrdersScreen(),
          ),

          // Wallet (Section 5.11)
          GoRoute(
            path: RoutePaths.wallet,
            builder: (_, _) => const WalletScreen(),
          ),
          GoRoute(
            path: RoutePaths.addMoney,
            builder: (_, _) => const AddMoneyScreen(),
          ),
          GoRoute(
            path: RoutePaths.transactions,
            builder: (_, _) => const TransactionHistoryScreen(),
          ),

          // Profile, Follow & Rewards (Sections 5.12 & 5.13)
          GoRoute(
            path: RoutePaths.profile,
            builder: (_, _) => const MyProfileScreen(),
          ),
          GoRoute(
            path: RoutePaths.editProfile,
            builder: (_, _) => const EditProfileScreen(),
          ),
          GoRoute(
            path: RoutePaths.followers,
            builder: (_, _) =>
                const FollowListScreen(kind: FollowListKind.followers),
          ),
          GoRoute(
            path: RoutePaths.following,
            builder: (_, _) =>
                const FollowListScreen(kind: FollowListKind.following),
          ),
          GoRoute(
            path: RoutePaths.followRequests,
            builder: (_, _) => const FollowRequestsScreen(),
          ),
          GoRoute(
            path: RoutePaths.privacySettings,
            builder: (_, _) => const PrivacySettingsScreen(),
          ),
          GoRoute(
            path: RoutePaths.blockedUsers,
            builder: (_, _) => const BlockedUsersScreen(),
          ),
          GoRoute(
            path: RoutePaths.accountSettings,
            builder: (_, _) => const AccountSettingsScreen(),
          ),
          GoRoute(
            path: RoutePaths.rewards,
            builder: (_, _) => const RewardsScreen(),
          ),
          GoRoute(
            path: RoutePaths.referAndEarn,
            builder: (_, _) => const ReferAndEarnScreen(),
          ),
          GoRoute(
            path: RoutePaths.redeemRewards,
            builder: (_, _) => const RedeemRewardsScreen(),
          ),

          // Admin Dashboard (Section 5.15 — Separate Protected Route Group)
          GoRoute(
            path: RoutePaths.admin,
            builder: (_, _) => const AdminDashboardScreen(),
          ),
          GoRoute(
            path: RoutePaths.adminUsers,
            builder: (_, _) =>
                const AdminSectionScreen(title: 'User Management', records: []),
          ),
          GoRoute(
            path: RoutePaths.adminVerification,
            builder: (_, _) => const AdminSectionScreen(
              title: 'Profile Verification',
              records: [],
            ),
          ),
          GoRoute(
            path: RoutePaths.adminReports,
            builder: (_, _) =>
                const AdminSectionScreen(title: 'User Reports', records: []),
          ),
          GoRoute(
            path: RoutePaths.adminAstrologers,
            builder: (_, _) => const AdminSectionScreen(
              title: 'Astrologer Management',
              records: [],
            ),
          ),
          GoRoute(
            path: RoutePaths.adminOrders,
            builder: (_, _) => const AdminSectionScreen(
              title: 'Products & Orders Management',
              records: [],
            ),
          ),
          GoRoute(
            path: RoutePaths.adminPayments,
            builder: (_, _) => const AdminSectionScreen(
              title: 'Payment Monitoring',
              records: [],
            ),
          ),
          GoRoute(
            path: RoutePaths.adminRewards,
            builder: (_, _) => const AdminSectionScreen(
              title: 'Rewards Management',
              records: [],
            ),
          ),
          GoRoute(
            path: RoutePaths.adminContent,
            builder: (_, _) => const AdminSectionScreen(
              title: 'Content Management',
              records: [],
            ),
          ),
          GoRoute(
            path: RoutePaths.adminAnalytics,
            builder: (_, _) => const AdminSectionScreen(
              title: 'Application Analytics',
              records: [],
            ),
          ),
        ],
      ),
    ],
  );
});
