/// App string constants for easy localization and maintenance
class AppStrings {
  AppStrings._();

  // App info
  static const String appName = 'Smart Notification Manager';
  static const String appVersion = '1.0.0';

  // Screen titles
  static const String splashTitle = 'Smart Notification Manager';
  static const String loginTitle = 'Login';
  static const String dashboardTitle = 'Dashboard';
  static const String historyTitle = 'Notification History';
  static const String settingsTitle = 'Settings';

  // Splash screen
  static const String splashSubtitle = 'Manage your notifications smartly';
  static const String splashLoading = 'Loading...';

  // Login screen
  static const String emailHint = 'Email address';
  static const String passwordHint = 'Password';
  static const String loginButton = 'Login';
  static const String forgotPassword = 'Forgot Password?';
  static const String noAccount = "Don't have an account?";
  static const String signUp = 'Sign Up';
  static const String orLoginWith = 'Or login with';
  static const String biometricLogin = 'Use Biometric';

  // Dashboard
  static const String welcomeBack = 'Welcome back!';
  static const String notificationStats = 'Notification Statistics';
  static const String totalNotifications = 'Total';
  static const String todayNotifications = 'Today';
  static const String pendingNotifications = 'Pending';

  // Dashboard actions
  static const String sendInstantNotification = 'Send Instant Notification';
  static const String scheduleNotification = 'Schedule Notification';
  static const String cancelAllNotifications = 'Cancel All Notifications';
  static const String viewNotificationHistory = 'View Notification History';
  static const String testPushNotification = 'Test Firebase Push';
  static const String dailyReminder = 'Set Daily Reminder';

  // Notification descriptions
  static const String instantNotificationDesc =
      'Send a notification immediately';
  static const String scheduleNotificationDesc =
      'Schedule a notification for later';
  static const String cancelNotificationDesc =
      'Cancel all pending notifications';
  static const String historyDesc =
      'View all received notifications';
  static const String pushNotificationDesc =
      'Test Firebase Cloud Messaging';
  static const String dailyReminderDesc =
      'Set a daily reminder notification';

  // Notification content
  static const String notificationTitle = 'Smart Notification';
  static const String notificationBody =
      'This is a notification from Smart Notification Manager';
  static const String scheduledNotificationTitle = 'Scheduled Notification';
  static const String scheduledNotificationBody =
      'This is your scheduled notification!';
  static const String dailyReminderTitle = 'Daily Reminder';
  static const String dailyReminderBody =
      'Don\'t forget to check your app today!';

  // Settings
  static const String notificationsEnabled = 'Enable Notifications';
  static const String soundEnabled = 'Enable Sound';
  static const String vibrationEnabled = 'Enable Vibration';
  static const String clearHistory = 'Clear Notification History';
  static const String clearHistoryConfirmation =
      'Are you sure you want to clear all notification history?';
  static const String aboutApp = 'About App';
  static const String privacyPolicy = 'Privacy Policy';
  static const String termsOfService = 'Terms of Service';

  // FCM Token
  static const String fcmTokenTitle = 'FCM Device Token';
  static const String fcmTokenCopied = 'FCM Token copied to clipboard';

  // Messages
  static const String successNotificationSent = 'Notification sent successfully';
  static const String successNotificationScheduled =
      'Notification scheduled for 1 minute from now';
  static const String successNotificationsCancelled =
      'All notifications cancelled';
  static const String successHistoryCleared = 'History cleared successfully';
  static const String errorNotificationFailed =
      'Failed to send notification';
  static const String errorScheduleFailed =
      'Failed to schedule notification';
  static const String noNotificationsTitle =
      'No notifications yet';
  static const String noNotificationsSubtitle =
      'Notifications you receive will appear here';
  static const String permissionDenied =
      'Notification permission denied';
  static const String permissionRequiredTitle =
      'Permission Required';
  static const String permissionRequiredMessage =
      'Please grant notification permission to use this feature';

  // Buttons
  static const String ok = 'OK';
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String retry = 'Retry';
  static const String copy = 'Copy';

  // Time
  static const String justNow = 'Just now';
  static const String minutesAgo = 'minutes ago';
  static const String hoursAgo = 'hours ago';
  static const String daysAgo = 'days ago';

  // Navigation
  static const String home = 'Home';
  static const String history = 'History';
  static const String settings = 'Settings';
  static const String logout = 'Logout';
}
