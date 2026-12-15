enum NotificationCategory {
  newFollower,
  followRequest,
  privateMessage,
  matchAlert,
  appointmentReminder,
  paymentUpdate,
  orderUpdate,
  rewardUpdate,
  announcement,
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.createdAt,
    required this.targetRoute,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final NotificationCategory category;
  final DateTime createdAt;
  final String targetRoute;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      category: category,
      createdAt: createdAt,
      targetRoute: targetRoute,
      isRead: isRead ?? this.isRead,
    );
  }
}

class NotificationPreferences {
  const NotificationPreferences({
    this.followers = true,
    this.privateMessages = true,
    this.matchesAndAstrology = true,
    this.appointments = true,
    this.paymentsAndOrders = true,
    this.rewardsAndAnnouncements = true,
  });

  final bool followers;
  final bool privateMessages;
  final bool matchesAndAstrology;
  final bool appointments;
  final bool paymentsAndOrders;
  final bool rewardsAndAnnouncements;

  NotificationPreferences copyWith({
    bool? followers,
    bool? privateMessages,
    bool? matchesAndAstrology,
    bool? appointments,
    bool? paymentsAndOrders,
    bool? rewardsAndAnnouncements,
  }) {
    return NotificationPreferences(
      followers: followers ?? this.followers,
      privateMessages: privateMessages ?? this.privateMessages,
      matchesAndAstrology: matchesAndAstrology ?? this.matchesAndAstrology,
      appointments: appointments ?? this.appointments,
      paymentsAndOrders: paymentsAndOrders ?? this.paymentsAndOrders,
      rewardsAndAnnouncements:
          rewardsAndAnnouncements ?? this.rewardsAndAnnouncements,
    );
  }
}
