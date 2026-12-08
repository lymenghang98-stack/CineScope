import 'package:cinescope_movie_app/features/models/notification_model.dart';
import 'package:cinescope_movie_app/features/notification/services/notification_service.dart';
import 'package:flutter/material.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _service = NotificationService();

  List<NotificationModel> _notifications = [];

  bool _isLoading = false;

  // Getters
  List<NotificationModel> get notifications => _notifications;

  bool get isLoading => _isLoading;

  int get unreadCount {
    return _notifications.where((notification) {
      return !notification.isRead;
    }).length;
  }

  // Load notifications from SQLite.
  Future<void> loadNotifications() async {
    _isLoading = true;
    notifyListeners();

    try {
      _notifications = await _service.getNotifications();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add a notification.
  Future<void> addNotification(NotificationModel notification) async {
    final id = await _service.addNotification(notification);

    _notifications.insert(0, notification.copyWith(id: id));

    notifyListeners();
  }

  // Mark one notification as read.
  Future<void> markAsRead(int id) async {
    await _service.markAsRead(id);

    _notifications = _notifications.map((notification) {
      if (notification.id == id) {
        return notification.copyWith(isRead: true);
      }

      return notification;
    }).toList();

    notifyListeners();
  }

  // Mark all notifications as read.
  Future<void> markAllAsRead() async {
    await _service.markAllAsRead();

    _notifications = _notifications.map((notification) {
      return notification.copyWith(isRead: true);
    }).toList();

    notifyListeners();
  }

  // Clear all notifications.
  Future<void> clearNotifications() async {
    await _service.clearNotifications();

    _notifications.clear();

    notifyListeners();
  }
}
