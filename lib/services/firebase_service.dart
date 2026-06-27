import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'notification_service.dart';
import 'storage_service.dart';

/// Background message handler - must be a top-level function
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('Handling background message: ${message.messageId}');
}

/// Service for managing Firebase Cloud Messaging (FCM) push notifications
class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final NotificationService _notificationService = NotificationService();
  final StorageService _storageService = StorageService();

  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  bool _isInitialized = false;

  /// Initialize Firebase Cloud Messaging
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Set up background message handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Request permission for iOS
    await _requestPermission();

    // Get and store FCM token
    await _getFcmToken();

    // Listen for token refresh
    _messaging.onTokenRefresh.listen((newToken) async {
      _fcmToken = newToken;
      await _storageService.saveFcmToken(newToken);
      debugPrint('FCM Token refreshed: $newToken');
    });

    // Set up message listeners
    _setupMessageListeners();

    _isInitialized = true;
  }

  /// Request notification permission
  Future<NotificationSettings> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: true,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    debugPrint('Notification permission status: ${settings.authorizationStatus}');
    return settings;
  }

  /// Get and store FCM token
  Future<String?> _getFcmToken() async {
    try {
      _fcmToken = await _messaging.getToken();
      if (_fcmToken != null) {
        await _storageService.saveFcmToken(_fcmToken!);
        debugPrint('FCM Token: $_fcmToken');
      }
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
    }
    return _fcmToken;
  }

  /// Refresh FCM token manually
  Future<String?> refreshToken() async {
    await _messaging.deleteToken();
    return await _getFcmToken();
  }

  /// Set up message listeners for different app states
  void _setupMessageListeners() {
    // Handle messages when app is in foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _handleForegroundMessage(message);
    });

    // Handle messages when app is opened from background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleMessageOpenedFromBackground(message);
    });

    // Handle messages when app is opened from terminated state
    _getInitialMessage();
  }

  /// Get and handle initial message (app opened from terminated state)
  Future<void> _getInitialMessage() async {
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleMessageOpenedFromTerminated(initialMessage);
    }
  }

  /// Handle foreground message
  void _handleForegroundMessage(RemoteMessage message) async {
    debugPrint('Received foreground message: ${message.messageId}');

    final notification = message.notification;
    final data = message.data;

    if (notification != null) {
      // Store and display the notification
      await _notificationService.storePushNotification(
        title: notification.title ?? '',
        body: notification.body ?? '',
        data: data,
      );

      // Show local notification for foreground messages
      await _notificationService.showInstantNotification(
        title: notification.title ?? 'New Notification',
        body: notification.body ?? '',
        payload: data.toString(),
      );
    }
  }

  /// Handle message when app is opened from background
  void _handleMessageOpenedFromBackground(RemoteMessage message) {
    debugPrint('Message opened from background: ${message.messageId}');
    _handleMessageOpenedFromTerminated(message);
  }

  /// Handle message when app is opened from terminated state
  void _handleMessageOpenedFromTerminated(RemoteMessage message) {
    debugPrint('Message opened from terminated: ${message.messageId}');
    // Navigate to specific screen or handle deep link
    final data = message.data;
    if (data.containsKey('screen')) {
      // Navigate to the specified screen
      debugPrint('Navigate to screen: ${data['screen']}');
    }
  }

  /// Subscribe to a specific topic
  Future<void> subscribeToTopic(String topic) async {
    await _messaging.subscribeToTopic(topic);
    debugPrint('Subscribed to topic: $topic');
  }

  /// Unsubscribe from a specific topic
  Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging.unsubscribeFromTopic(topic);
    debugPrint('Unsubscribed from topic: $topic');
  }

  /// Get notification permission status
  Future<bool> hasPermission() async {
    final settings = await _messaging.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.authorized;
  }

  /// Send a test notification to the device (for testing purposes)
  Future<void> sendTestNotification() async {
    if (_fcmToken == null) {
      debugPrint('No FCM token available');
      return;
    }

    // Note: In production, this would be done via a backend server
    // or Firebase Cloud Functions
    debugPrint('Test notification send initiated for token: $_fcmToken');

    // For demonstration, show a local notification instead
    await _notificationService.showInstantNotification(
      title: 'FCM Test Notification',
      body: 'This simulates a push notification from FCM. Token: ${_fcmToken != null ? "${_fcmToken!.substring(0, 10)}..." : "null"}',
      payload: 'test_push',
    );

    await _notificationService.storePushNotification(
      title: 'FCM Test Notification',
      body: 'This simulates a push notification from FCM.',
      data: {'type': 'test', 'token': _fcmToken},
    );
  }
}
