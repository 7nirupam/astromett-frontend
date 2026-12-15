import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_notification.dart';

class NotificationsState {
  const NotificationsState({
    required this.items,
    this.preferences = const NotificationPreferences(),
  });

  final List<AppNotification> items;
  final NotificationPreferences preferences;

  int get unreadCount => items.where((n) => !n.isRead).length;

  NotificationsState copyWith({
    List<AppNotification>? items,
    NotificationPreferences? preferences,
  }) {
    return NotificationsState(
      items: items ?? this.items,
      preferences: preferences ?? this.preferences,
    );
  }
}

/// Starts empty until backend notification events arrive.
class NotificationsNotifier extends Notifier<NotificationsState> {
  @override
  NotificationsState build() {
    return const NotificationsState(items: []);
  }

  void markAsRead(String id) {
    state = state.copyWith(
      items: state.items
          .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
          .toList(),
    );
  }

  void markAllRead() {
    state = state.copyWith(
      items: state.items.map((n) => n.copyWith(isRead: true)).toList(),
    );
  }

  void updatePreferences(NotificationPreferences next) {
    state = state.copyWith(preferences: next);
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, NotificationsState>(
      NotificationsNotifier.new,
    );
