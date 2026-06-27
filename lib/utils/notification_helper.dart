/// Notification type enumeration
enum NotificationType {
  local,
  scheduled,
  daily,
  push,
}

/// Extension to get display name for notification type
extension NotificationTypeExtension on NotificationType {
  String get displayName {
    switch (this) {
      case NotificationType.local:
        return 'Local';
      case NotificationType.scheduled:
        return 'Scheduled';
      case NotificationType.daily:
        return 'Daily';
      case NotificationType.push:
        return 'Push';
    }
  }

  String get icon {
    switch (this) {
      case NotificationType.local:
        return '📱';
      case NotificationType.scheduled:
        return '⏰';
      case NotificationType.daily:
        return '📅';
      case NotificationType.push:
        return '🔔';
    }
  }
}

/// Helper class for notification operations
class NotificationHelper {
  NotificationHelper._();

  /// Generate unique notification ID based on timestamp
  static int generateNotificationId() {
    return DateTime.now().millisecondsSinceEpoch ~/ 1000;
  }

  /// Default notification channel ID for Android
  static const String defaultChannelId = 'smart_notifications';

  /// Default notification channel name
  static const String defaultChannelName = 'Smart Notifications';

  /// Default notification channel description
  static const String defaultChannelDescription =
      'Notifications from Smart Notification Manager';

  /// Scheduled notification channel ID
  static const String scheduledChannelId = 'scheduled_notifications';

  /// Daily reminder channel ID
  static const String dailyChannelId = 'daily_reminders';

  /// High priority channel for immediate notifications
  static const String highPriorityChannelId = 'high_priority_notifications';
}
