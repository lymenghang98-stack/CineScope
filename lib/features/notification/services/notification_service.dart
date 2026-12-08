import 'package:cinescope_movie_app/core/database/app_database.dart';

import 'package:cinescope_movie_app/features/models/notification_model.dart';

class NotificationService {
  final AppDatabase _database = AppDatabase.instance;

  // Add notification.
  Future<int> addNotification(NotificationModel notification) async {
    return await _database.addNotification(notification);
  }

  // Get all notifications.
  Future<List<NotificationModel>> getNotifications() async {
    return await _database.getNotifications();
  }

  // Mark one notification as read.
  Future<void> markAsRead(int id) async {
    await _database.markNotificationAsRead(id);
  }

  // Mark all notifications as read.
  Future<void> markAllAsRead() async {
    await _database.markAllNotificationsAsRead();
  }

  // Clear all notifications.
  Future<void> clearNotifications() async {
    await _database.clearNotifications();
  }
}
