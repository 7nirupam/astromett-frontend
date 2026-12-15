/// Centralized route paths matching Section 4 Frontend Navigation Structure.
class RoutePaths {
  RoutePaths._();

  // Authentication (Section 5.1)
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String verifyContact = '/verify-contact';
  static const String onboarding = '/onboarding';

  // Astrologer Partner Portal & Authentication (Protected Role Separation)
  static const String astrologerLogin = '/astrologer/login';
  static const String astrologerRegister = '/astrologer/register';
  static const String astrologerForgotPassword = '/astrologer/forgot-password';
  static const String astrologerResetPassword = '/astrologer/reset-password';
  static const String astrologerStatus = '/astrologer/status';
  static const String astrologerPortal = '/astrologer/portal';

  // Primary Shell Pillars
  static const String home = '/home';
  static const String notifications = '/notifications';

  // Discover & Compatibility
  static const String discover = '/discover';
  static const String discoverFilters = '/discover/filters';
  static const String profileDetail = '/discover/profile/:userId';
  static const String compatibility = '/discover/compatibility/:userId';

  static String profileDetailPath(String userId) => '/discover/profile/$userId';
  static String compatibilityPath(String userId) =>
      '/discover/compatibility/$userId';

  // Private Chats
  static const String chats = '/chats';
  static const String chatThread = '/chats/thread/:conversationId';
  static const String messageRequests = '/chats/requests';
  static const String chatSettings = '/chats/settings';

  static String chatThreadPath(String conversationId) =>
      '/chats/thread/$conversationId';

  // AI Assistant
  static const String aiAssistant = '/ai-assistant';
  static const String aiHistory = '/ai-assistant/history';
  static const String aiSuggested = '/ai-assistant/suggested';
  static const String aiSettings = '/ai-assistant/settings';

  // Astrology
  static const String astrology = '/astrology';
  static const String kundali = '/astrology/kundali';
  static const String dailyHoroscope = '/astrology/horoscope';
  static const String zodiacInfo = '/astrology/zodiac';
  static const String cosmicCalendar = '/astrology/calendar';

  // Chat with Astrologer
  static const String astrologers = '/astrologers';
  static const String astrologerProfile = '/astrologers/:astrologerId';
  static const String astrologerBooking = '/astrologers/:astrologerId/book';
  static const String astrologerConsultation =
      '/astrologers/:astrologerId/consult';

  static String astrologerProfilePath(String id) => '/astrologers/$id';
  static String astrologerBookingPath(String id) => '/astrologers/$id/book';
  static String astrologerConsultationPath(String id) =>
      '/astrologers/$id/consult';

  // Astro Shop
  static const String shop = '/shop';
  static const String productDetail = '/shop/product/:productId';
  static const String cart = '/shop/cart';
  static const String checkout = '/shop/checkout';
  static const String orders = '/shop/orders';

  static String productDetailPath(String productId) =>
      '/shop/product/$productId';

  // Wallet
  static const String wallet = '/wallet';
  static const String addMoney = '/wallet/add-money';
  static const String transactions = '/wallet/transactions';

  // Notifications
  static const String notificationPreferences = '/notifications/preferences';

  // Profile & Rewards
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String followers = '/profile/followers';
  static const String following = '/profile/following';
  static const String followRequests = '/profile/follow-requests';
  static const String privacySettings = '/profile/privacy';
  static const String blockedUsers = '/profile/privacy/blocked';
  static const String accountSettings = '/profile/account';
  static const String rewards = '/profile/rewards';
  static const String referAndEarn = '/profile/rewards/refer';
  static const String redeemRewards = '/profile/rewards/redeem';

  // Admin Dashboard (Separate Protected Route Group)
  static const String admin = '/admin';
  static const String adminUsers = '/admin/users';
  static const String adminVerification = '/admin/verification';
  static const String adminReports = '/admin/reports';
  static const String adminAstrologers = '/admin/astrologers';
  static const String adminOrders = '/admin/orders';
  static const String adminPayments = '/admin/payments';
  static const String adminRewards = '/admin/rewards';
  static const String adminContent = '/admin/content';
  static const String adminAnalytics = '/admin/analytics';
}
