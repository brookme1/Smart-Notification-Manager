import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../models/models.dart';
import '../utils/utils.dart';
import 'storage_service.dart';

/// Service for managing local notifications
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  final StorageService _storageService = StorageService();

  bool _isInitialized = false;

  /// Initialize the notification service
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Initialize timezone
    tz.initializeTimeZones();

    // Android initialization settings
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _isInitialized = true;
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap - navigate to specific screen
    debugPrint('Notification tapped: ${response.payload}');
  }

  /// Request notification permissions
  Future<bool> requestPermissions() async {
    final androidPlugin = _notificationsPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    final iosPlugin = _notificationsPlugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();

    bool androidGranted = false;
    bool iosGranted = false;

    if (androidPlugin != null) {
      androidGranted = await androidPlugin.requestNotificationsPermission() ?? false;
    }

    if (iosPlugin != null) {
      iosGranted = await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    return androidGranted || iosGranted;
  }

  /// Create notification channel for Android
  Future<void> _createNotificationChannel({
    required String channelId,
    required String channelName,
    required String channelDescription,
    Importance importance = Importance.high,
    bool enableVibration = true,
    bool enableSound = true,
  }) async {
    final androidPlugin = _notificationsPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(
        AndroidNotificationChannel(
          channelId,
          channelName,
          description: channelDescription,
          importance: importance,
          enableVibration: enableVibration,
          playSound: enableSound,
        ),
      );
    }
  }

  /// Show an instant notification
  Future<void> showInstantNotification({
    required String title,
    required String body,
    String? payload,
    bool enableSound = true,
    bool enableVibration = true,
  }) async {
    await _createNotificationChannel(
      channelId: NotificationHelper.defaultChannelId,
      channelName: NotificationHelper.defaultChannelName,
      channelDescription: NotificationHelper.defaultChannelDescription,
      enableSound: enableSound,
      enableVibration: enableVibration,
    );

    final androidDetails = AndroidNotificationDetails(
      NotificationHelper.defaultChannelId,
      NotificationHelper.defaultChannelName,
      channelDescription: NotificationHelper.defaultChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      enableVibration: enableVibration,
      playSound: enableSound,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final id = NotificationHelper.generateNotificationId();

    await _notificationsPlugin.show(
      id,
      title,
      body,
      notificationDetails,
      payload: payload,
    );

    // Store notification in history
    await _storeNotification(
      id: id.toString(),
      title: title,
      body: body,
      type: 'local',
      payload: payload,
    );
  }

  /// Schedule a notification for a future time
  Future<void> scheduleNotification({
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
    bool enableSound = true,
    bool enableVibration = true,
  }) async {
    await _createNotificationChannel(
      channelId: NotificationHelper.scheduledChannelId,
      channelName: 'Scheduled Notifications',
      channelDescription: 'Notifications scheduled for future delivery',
      enableSound: enableSound,
      enableVibration: enableVibration,
    );

    final androidDetails = AndroidNotificationDetails(
      NotificationHelper.scheduledChannelId,
      'Scheduled Notifications',
      channelDescription: 'Notifications scheduled for future delivery',
      importance: Importance.high,
      priority: Priority.high,
      enableVibration: enableVibration,
      playSound: enableSound,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final id = NotificationHelper.generateNotificationId();

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: null,
      payload: payload,
    );

    // Store notification placeholder in history
    await _storeNotification(
      id: id.toString(),
      title: title,
      body: body,
      type: 'scheduled',
      payload: {'scheduledFor': scheduledDate.toIso8601String()},
    );
  }

  /// Schedule a daily repeating notification
  Future<void> scheduleDailyNotification({
    required String title,
    required String body,
    required TimeOfDay time,
    String? payload,
    bool enableSound = true,
    bool enableVibration = true,
  }) async {
    await _createNotificationChannel(
      channelId: NotificationHelper.dailyChannelId,
      channelName: 'Daily Reminders',
      channelDescription: 'Daily reminder notifications',
      enableSound: enableSound,
      enableVibration: enableVibration,
    );

    final androidDetails = AndroidNotificationDetails(
      NotificationHelper.dailyChannelId,
      'Daily Reminders',
      channelDescription: 'Daily reminder notifications',
      importance: Importance.high,
      priority: Priority.high,
      enableVibration: enableVibration,
      playSound: enableSound,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Calculate the next occurrence of the specified time
    final now = DateTime.now();
    var scheduledDate = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    // If the time has already passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    final id = NotificationHelper.generateNotificationId();

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: payload,
    );

    await _storeNotification(
      id: id.toString(),
      title: title,
      body: body,
      type: 'daily',
      payload: {
        'scheduledTime': '${time.hour}:${time.minute}',
        'nextOccurrence': scheduledDate.toIso8601String(),
      },
    );
  }

  /// Show notification with custom icon and sound
  Future<void> showCustomNotification({
    required String title,
    required String body,
    String icon = '@mipmap/ic_launcher',
    String? sound,
    String? payload,
  }) async {
    await _createNotificationChannel(
      channelId: NotificationHelper.highPriorityChannelId,
      channelName: 'High Priority Notifications',
      channelDescription: 'Important notifications with custom settings',
    );

    final androidDetails = AndroidNotificationDetails(
      NotificationHelper.highPriorityChannelId,
      'High Priority Notifications',
      channelDescription: 'Important notifications with custom settings',
      importance: Importance.max,
      priority: Priority.max,
      icon: icon,
      playSound: true,
      sound: sound != null ? RawSoundAsset(sound) : null,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final id = NotificationHelper.generateNotificationId();

    await _notificationsPlugin.show(
      id,
      title,
      body,
      notificationDetails,
      payload: payload,
    );

    await _storeNotification(
      id: id.toString(),
      title: title,
      body: body,
      type: 'local',
      payload: payload,
    );
  }

  /// Cancel a specific notification by ID
  Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
  }

  /// Cancel all scheduled and displayed notifications
  Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }

  /// Get all pending notification requests
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notificationsPlugin.pendingNotificationRequests();
  }

  /// Store notification in history
  Future<void> _storeNotification({
    required String id,
    required String title,
    required String body,
    required String type,
    dynamic payload,
  }) async {
    final notification = NotificationModel(
      id: id,
      title: title,
      body: body,
      type: type,
      receivedAt: DateTime.now(),
      data: payload is Map<String, dynamic> ? payload : {'payload': payload},
    );

    await _storageService.insertNotification(notification);
  }

  /// Store incoming push notification
  Future<void> storePushNotification({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      body: body,
      type: 'push',
      receivedAt: DateTime.now(),
      data: data,
    );

    await _storageService.insertNotification(notification);
  }
}
