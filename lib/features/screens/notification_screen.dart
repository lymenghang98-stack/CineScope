import 'package:cinescope_movie_app/features/notification/providers/notification_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  static const cardColor = Color(0xFF16161D);
  static const purple = Color(0xFF8B5CF6);

  TextStyle _titleStyle(BuildContext context) {
    return Theme.of(context).textTheme.displayLarge!
        .copyWith(color: Theme.of(context).colorScheme.onSurface);
  }

  TextStyle _subtitleStyle(BuildContext context) {
    return Theme.of(context).textTheme.titleLarge!.copyWith(color: Colors.grey);
  }

  TextStyle _bodyStyle(BuildContext context) {
    return Theme.of(context).textTheme.bodyLarge!
        .copyWith(color: Theme.of(context).colorScheme.onSurface);
  }

  // Convert the saved icon name into an IconData.
  IconData _getNotificationIcon(String icon) {
    switch (icon) {
      case 'tv':
        return Icons.tv;
      case 'auto_awesome':
        return Icons.auto_awesome;
      case 'calendar_today':
        return Icons.calendar_today_outlined;
      case 'phone_android':
        return Icons.phone_android;
      default:
        return Icons.notifications_outlined;
    }
  }

  // Display how long ago the notification was created.
  String _getTimeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final notificationProvider = context.watch<NotificationProvider>();
    final notifications = notificationProvider.notifications;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- HEADER ----------
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const SizedBox(width: 12),

                  Expanded(
                    child: Text('Notifications', style: _titleStyle(context)),
                  ),

                  GestureDetector(
                    onTap: notificationProvider.unreadCount == 0
                        ? null
                        : () {
                            context
                                .read<NotificationProvider>()
                                .markAllAsRead();
                          },
                    child: const Text(
                      'Mark all read',
                      style: TextStyle(
                        fontSize: 14,
                        color: purple,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  GestureDetector(
                    onTap: notifications.isEmpty
                        ? null
                        : () {
                            context
                                .read<NotificationProvider>()
                                .clearNotifications();
                          },
                    child: const Text(
                      'Clear',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: Colors.white12),

            // ---------- LIST ----------
            Expanded(
              child: notificationProvider.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: purple),
                    )
                  : notifications.isEmpty
                  ? Center(
                      child: Text(
                        'No notifications',
                        style: _subtitleStyle(context),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: notifications.length,
                      itemBuilder: (context, index) {
                        final n = notifications[index];
                        final unread = !n.isRead;

                        return GestureDetector(
                          onTap: () {
                            if (n.id != null && unread) {
                              context.read<NotificationProvider>().markAsRead(
                                n.id!,
                              );
                            }
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: unread
                                    ? purple.withValues(alpha: 0.6)
                                    : Colors.white12,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: const BoxDecoration(
                                    color: Colors.white10,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _getNotificationIcon(n.icon),
                                    color: purple,
                                    size: 16,
                                  ),
                                ),

                                const SizedBox(width: 12),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        n.title,
                                        style: _bodyStyle(
                                          context,
                                        ).copyWith(fontWeight: FontWeight.bold),
                                      ),

                                      const SizedBox(height: 2),

                                      Text(
                                        n.message,
                                        style: _subtitleStyle(context),
                                      ),

                                      const SizedBox(height: 4),

                                      Text(
                                        _getTimeAgo(n.createdAt),
                                        style: const TextStyle(
                                          fontSize: 9,
                                          fontFamily: 'monospace',
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                if (unread)
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: const BoxDecoration(
                                      color: purple,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
