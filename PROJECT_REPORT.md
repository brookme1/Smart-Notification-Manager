# Smart Notification Manager
## Project Report

---

# Table of Contents

1. Introduction
2. Project Objectives
3. Technology Stack
4. System Architecture
5. Features Implementation
6. Local Notifications
7. Push Notifications (FCM)
8. Database Design
9. User Interface Design
10. Testing
11. Challenges and Solutions
12. Future Enhancements
13. Conclusion
14. References

---

# 1. Introduction

## 1.1 Overview
Smart Notification Manager is a modern Android application developed using Flutter framework that demonstrates comprehensive implementation of both local notifications and push notifications using Firebase Cloud Messaging (FCM). The application serves as a complete reference for developers looking to implement notification systems in their mobile applications.

## 1.2 Problem Statement
Mobile applications require effective ways to communicate with users even when they are not actively using the app. Notifications play a crucial role in:
- Reminding users about important events
- Delivering real-time messages
- Increasing user engagement
- Providing timely information

## 1.3 Purpose
This project aims to create a fully functional notification management system that:
- Demonstrates best practices for local notifications
- Implements Firebase Cloud Messaging for push notifications
- Provides a clean, user-friendly interface
- Stores notification history locally
- Offers customization options for notification behavior

---

# 2. Project Objectives

## 2.1 Primary Objectives
1. Implement a complete notification system using Flutter
2. Demonstrate local notification scheduling and delivery
3. Integrate Firebase Cloud Messaging for push notifications
4. Create a persistent storage system for notification history
5. Build an intuitive user interface following Material Design 3

## 2.2 Secondary Objectives
1. Implement proper notification handling across all app states
2. Create customizable notification settings
3. Ensure notification persistence across app restarts
4. Handle notification permissions appropriately
5. Provide comprehensive documentation

---

# 3. Technology Stack

## 3.1 Framework & Language
| Technology | Purpose |
|------------|---------|
| Flutter 3.2+ | Cross-platform UI framework |
| Dart | Programming language |
| Material Design 3 | UI design system |

## 3.2 Backend Services
| Service | Purpose |
|---------|---------|
| Firebase Core | Firebase initialization |
| Firebase Cloud Messaging | Push notifications |
| SQLite | Local database storage |

## 3.3 Key Packages
| Package | Version | Purpose |
|---------|---------|---------|
| flutter_local_notifications | 16.3.0 | Local notification management |
| firebase_messaging | 14.7.10 | Push notification handling |
| sqflite | 2.3.0 | SQLite database operations |
| provider | 6.1.1 | State management |
| flutter_animate | 4.3.0 | UI animations |

---

# 4. System Architecture

## 4.1 High-Level Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Presentation Layer                    │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐      │
│  │   Screens   │  │   Widgets   │  │  Constants  │      │
│  │  (5 screens)│  │  (2 widgets)│  │  (3 files)   │      │
│  └─────────────┘  └─────────────┘  └─────────────┘      │
└────────────────────────┬────────────────────────────────┘
                         │
┌────────────────────────┴────────────────────────────────┐
│                    Business Logic Layer                   │
│  ┌────────────────────┐   ┌────────────────────┐        │
│  │ NotificationService│   │   FirebaseService  │        │
│  │  - Local notifs    │   │  - FCM token       │        │
│  │  - Scheduling      │   │  - Message handlers│        │
│  └────────────────────┘   └────────────────────┘        │
└────────────────────────┬────────────────────────────────┘
                         │
┌────────────────────────┴────────────────────────────────┐
│                     Data Layer                            │
│  ┌────────────────────┐   ┌────────────────────┐        │
│  │   StorageService   │   │     Firebase      │        │
│  │  - SQLite database │   │  - Cloud Messaging│        │
│  │  - Preferences     │   │  - Remote config   │        │
│  └────────────────────┘   └────────────────────┘        │
└──────────────────────────────────────────────────────────┘
```

## 4.2 Component Interaction

1. **User Interface** triggers actions via button taps
2. **Dashboard Screen** coordinates notification operations
3. **Notification Service** handles local notification logic
4. **Firebase Service** manages FCM operations
5. **Storage Service** persists notification data

---

# 5. Features Implementation

## 5.1 Authentication UI
- Splash screen with animated logo
- Login form with validation
- Biometric login placeholder
- Smooth screen transitions

## 5.2 Dashboard Features
1. **Statistics Cards**: Display total and today's notifications
2. **Quick Actions Grid**:
   - Send Instant Notification
   - Schedule Notification
   - Set Daily Reminder
   - Test Push Notification

## 5.3 Notification History
- Chronological list of all notifications
- Type-based filtering
- Delete functionality
- Detail view modal

## 5.4 Settings
- Toggle notifications on/off
- Sound and vibration preferences
- Daily reminder configuration
- History management

---

# 6. Local Notifications

## 6.1 Implementation Overview
Local notifications are implemented using the `flutter_local_notifications` package, which provides a unified API for both Android and iOS.

## 6.2 Notification Types

### 6.2.1 Instant Notifications
```dart
await notificationService.showInstantNotification(
  title: 'Smart Notification',
  body: 'This is an instant notification',
);
```
- Display immediately
- Custom icon and sound
- Stored to local history

### 6.2.2 Scheduled Notifications
```dart
await notificationService.scheduleNotification(
  title: 'Scheduled Reminder',
  body: 'This is your scheduled notification',
  scheduledDate: DateTime.now().add(Duration(minutes: 1)),
);
```
- Uses timezone scheduling
- Exact timing support
- Survives app restart

### 6.2.3 Daily Reminders
- Repeating notifications at specific time
- Uses `matchDateTimeComponents: DateTimeComponents.time`
- Automatically reschedules daily

## 6.3 Android Notification Channels
| Channel ID | Purpose | Importance |
|------------|---------|------------|
| smart_notifications | Default notifications | High |
| scheduled_notifications | Future scheduled | High |
| daily_reminders | Daily reminder | Default |
| high_priority_notifications | Important alerts | Max |

## 6.4 Permissions Required
- `POST_NOTIFICATIONS`: Required for Android 13+
- `SCHEDULE_EXACT_ALARM`: For precise scheduling
- `VIBRATE`: For vibration feedback
- `RECEIVE_BOOT_COMPLETED`: Restore notifications after reboot

---

# 7. Push Notifications (FCM)

## 7.1 Firebase Cloud Messaging Architecture

```
┌──────────────┐      ┌──────────────┐      ┌──────────────┐
│   Backend    │─────▶│    FCM       │─────▶│    Device    │
│   Server     │      │   Servers    │      │   (App)      │
└──────────────┘      └──────────────┘      └──────────────┘
       │                                            │
       │                                            │
       │              FCM Token                     │
       │◀───────────────────────────────────────────┘
```

## 7.2 Message Handlers

### Foreground Messages
```dart
FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  // Handle when app is in foreground
  _handleForegroundMessage(message);
});
```

### Background Messages
```dart
FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
  // Handle when app opened from background
  _handleMessageOpenedFromBackground(message);
});
```

### Terminated State
```dart
final initialMessage = await _messaging.getInitialMessage();
if (initialMessage != null) {
  // Handle when app opened from terminated state
}
```

### Background Handler (Top-level)
```dart
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  // Process background message
}
```

## 7.3 FCM Token Management
- Auto-generated on app initialization
- Stored locally for reference
- Refresh listener watches for updates
- Can be used for targeted messaging

---

# 8. Database Design

## 8.1 SQLite Schema

### Notifications Table
```sql
CREATE TABLE notifications (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  type TEXT NOT NULL,
  receivedAt TEXT NOT NULL,
  isRead INTEGER DEFAULT 0,
  data TEXT
);

CREATE INDEX idx_notifications_receivedAt
ON notifications(receivedAt);
```

### Settings Table
```sql
CREATE TABLE settings (
  key TEXT PRIMARY KEY,
  value TEXT
);
```

## 8.2 Data Flow
1. User action creates notification
2. Notification details saved to notifications table
3. Settings stored in key-value format
4. Queries support filtering and counting

---

# 9. User Interface Design

## 9.1 Design Principles
- Material Design 3 guidelines
- Clean, minimal interface
- Consistent color palette
- Intuitive navigation

## 9.2 Color Palette
| Color | Hex Code | Usage |
|-------|----------|-------|
| Primary | #2563EB | Buttons, App Bar |
| Secondary | #0EA5E9 | Accent elements |
| Success | #10B981 | Positive states |
| Warning | #F59E0B | Caution indicators |
| Error | #EF4444 | Error states |

## 9.3 Typography
- Primary Font: Roboto
- Headings: 24-28px, Bold
- Body: 14-16px, Regular
- Captions: 12px, Light

## 9.4 Screen Flow
```
SplashScreen ➜ LoginScreen ➜ DashboardScreen
                                  ├── HistoryScreen
                                  └── SettingsScreen
```

---

# 10. Testing

## 10.1 Unit Testing Areas
- Notification ID generation
- Date formatting utilities
- Model serialization
- Settings persistence

## 10.2 Integration Testing
- Notification display verification
- FCM token retrieval
- Database operations
- Permission handling

## 10.3 Manual Testing Checklist
- [ ] Instant notification appears
- [ ] Scheduled notification fires at correct time
- [ ] Daily reminder repeats correctly
- [ ] Push notification received in all states
- [ ] Notification opens app on tap
- [ ] History persists after app restart
- [ ] Settings save and load correctly

---

# 11. Challenges and Solutions

## 11.1 Challenge: Notification Permissions
**Problem:** Android 13+ requires runtime permission for notifications.
**Solution:** Implement `requestPermissions()` method with proper handling of denied state.

## 11.2 Challenge: Background Message Handling
**Problem:** Background messages require a top-level function.
**Solution:** Created `firebaseMessagingBackgroundHandler` outside the class, annotated with `@pragma('vm:entry-point')`.

## 11.3 Challenge: Exact Alarm Scheduling
**Problem:** Some devices restrict exact alarm scheduling.
**Solution:** Used `AndroidScheduleMode.exactAllowWhileIdle` and documented permission requirements.

## 11.4 Challenge: Timezone Handling
**Problem:** Scheduled notifications need timezone-aware timing.
**Solution:** Initialized timezone database and used `tz.TZDateTime` for scheduling.

---

# 12. Future Enhancements

## 12.1 Short-term
1. Add notification categories/tags
2. Implement notification grouping
3. Add rich notifications with images
4. Support notification actions/replies

## 12.2 Long-term
1. Backend server for push notifications
2. User authentication system
3. Notification analytics dashboard
4. Multi-language support
5. iOS-specific features (APNs)

---

# 13. Conclusion

The Smart Notification Manager project successfully demonstrates a complete implementation of both local and push notifications in a Flutter application. The project covers:

- Comprehensive local notification scheduling
- Firebase Cloud Messaging integration
- Persistent storage using SQLite
- Clean Material Design 3 interface
- Proper handling of all app states

The application serves as a reference implementation for developers looking to implement notification systems in their Flutter applications. The modular architecture allows for easy extension and customization.

---

# 14. References

1. Flutter Documentation: https://docs.flutter.dev
2. Firebase Cloud Messaging: https://firebase.google.com/docs/cloud-messaging
3. flutter_local_notifications: https://pub.dev/packages/flutter_local_notifications
4. Material Design 3: https://m3.material.io
5. SQLite Documentation: https://www.sqlite.org/docs.html

---

## Appendix A: Project Statistics

| Metric | Value |
|--------|-------|
| Total Dart Files | 20+ |
| Lines of Code | ~3000+ |
| Screens | 5 |
| Services | 3 |
| Models | 2 |
| Widgets | 2 |

---

## Appendix B: Installation Time Estimate

| Step | Time |
|------|------|
| Flutter Setup | 15 min |
| Firebase Configuration | 20 min |
| Dependencies Install | 5 min |
| First Build | 5 min |
| **Total** | **~45 min** |
