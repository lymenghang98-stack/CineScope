class NotificationModel {
  final int? id;
  final String icon;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;

  const NotificationModel({
    this.id,
    required this.icon,
    required this.title,
    required this.message,
    required this.createdAt,
    this.isRead = false,
  });

  // Convert notification into a SQLite map.
  Map<String, dynamic> toMap() {
    return {
      'icon': icon,
      'title': title,
      'message': message,
      'created_at': createdAt.toIso8601String(),
      'is_read': isRead ? 1 : 0,
    };
  }

  // Convert SQLite data into a notification.
  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] as int,
      icon: map['icon'] as String,
      title: map['title'] as String,
      message: map['message'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      isRead: map['is_read'] == 1,
    );
  }

  // Create an updated copy of a notification.
  NotificationModel copyWith({
    int? id,
    String? icon,
    String? title,
    String? message,
    DateTime? createdAt,
    bool? isRead,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      icon: icon ?? this.icon,
      title: title ?? this.title,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
    );
  }
}
