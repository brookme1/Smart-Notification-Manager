# Smart Notification Manager

A modern Android application demonstrating Local and Push Notifications using Flutter and Firebase Cloud Messaging.

## Features

### 1. Authentication UI
- Beautiful splash screen with animations
- Login screen with email/password fields (UI only)
- Dashboard screen with notification controls

### 2. Dashboard
- Send Instant Local Notification
- Schedule Notification (1 minute later)
- Set Daily Reminder
- Cancel All Notifications
- View Notification History
- Test Firebase Push Notification

### 3. Local Notifications
- Instant notification on button press
- Scheduled notification after selected time
- Daily reminder notification
- Notification with custom icon and sound
- Notification opens the app when clicked

### 4. Push Notifications (Firebase Cloud Messaging)
- Foreground notifications
- Background notifications
- Terminated app notifications
- Display device FCM Token
- Automatic token refresh

### 5. Notification History
- Store every notification locally using SQLite
- Display title, message, and time received
- Filter by notification type
- Delete individual notifications
- Clear all history

### 6. Settings
- Enable/Disable notifications
- Enable sound
- Enable vibration
- Set daily reminder time
- Clear notification history

## Technology Stack

- **Flutter** (Latest stable version)
- **Dart** Programming Language
- **Firebase Cloud Messaging (FCM)** for push notifications
- **flutter_local_notifications** for local notifications
- **Firebase Core** for Firebase initialization
- **SQLite** for local data persistence
- **Material Design 3** for UI
- **Provider** for state management

## Project Structure

```
lib/
├── main.dart              # App entry point
├── app.dart               # Main application widget
├── firebase_options.dart  # Firebase configuration
├── screens/
│   ├── splash_screen.dart     # Splash screen
│   ├── login_screen.dart      # Login UI screen
│   ├── dashboard_screen.dart  # Main dashboard
│   ├── history_screen.dart    # Notification history
│   └── settings_screen.dart   # App settings
├── services/
│   ├── notification_service.dart  # Local notifications
│   ├── firebase_service.dart      # FCM push notifications
│   └── storage_service.dart       # SQLite database
├── models/
│   ├── notification_model.dart    # Notification data model
│   └── app_settings.dart          # Settings data model
├── widgets/
│   ├── dashboard_card.dart        # Dashboard action card
│   └── notification_list_item.dart
├── constants/
│   ├── app_colors.dart    # Color palette
│   ├── app_strings.dart   # String constants
│   └── app_theme.dart     # Theme configuration
└── utils/
    ├── date_utils.dart         # Date formatting utilities
    └── notification_helper.dart # Helper functions
```

## Installation

### Prerequisites

1. Flutter SDK (3.2.0 or higher)
2. Android Studio or VS Code
3. Firebase account
4. Android device/emulator (API 21+)

### Setup Steps

#### 1. Clone the repository
```bash
git clone <repository-url>
cd smart_notification_manager
```

#### 2. Install dependencies
```bash
flutter pub get
```

#### 3. Configure Firebase

##### Step 3.1: Create a Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create a new project
3. Enable Cloud Messaging

##### Step 3.2: Add Android App
1. In Firebase Console, click "Add app" > Android
2. Enter package name: `com.smartnotification.smart_notification_manager`
3. Download `google-services.json`
4. Place it in `android/app/`

##### Step 3.3: Update Firebase Options
Edit `lib/firebase_options.dart` with your Firebase configuration values:
```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'YOUR_ANDROID_API_KEY',
  appId: 'YOUR_ANDROID_APP_ID',
  messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
  projectId: 'YOUR_PROJECT_ID',
);
```

#### 4. Run the application
```bash
flutter run
```

## Dependencies Explained

### Core Dependencies (pubspec.yaml)

| Package | Version | Purpose |
|---------|---------|---------|
| `firebase_core` | ^2.24.2 | Firebase initialization |
| `firebase_messaging` | ^14.7.10 | Push notifications via FCM |
| `flutter_local_notifications` | ^16.3.0 | Local notifications |
| `provider` | ^6.1.1 | State management |
| `shared_preferences` | ^2.2.2 | Simple key-value storage |
| `sqflite` | ^2.3.0 | SQLite database |
| `timezone` | ^0.9.2 | Timezone support for scheduled notifications |
| `flutter_animate` | ^4.3.0 | UI animations |
| `google_fonts` | ^6.1.0 | Custom typography |
| `uuid` | ^4.2.2 | Unique ID generation |
| `intl` | ^0.19.0 | Internationalization & date formatting |

## How Local Notifications Work

### Architecture
Local notifications are managed by the `NotificationService` class using the `flutter_local_notifications` package.

### Key Features:
1. **Instant Notifications**: Triggered immediately using `show()` method
2. **Scheduled Notifications**: Scheduled for future time using `zonedSchedule()`
3. **Repeating Notifications**: Daily reminders using `matchDateTimeComponents`
4. **Notification Channels**: Different channels for different notification types (Android)

### Code Example:
```dart
// Show instant notification
await notificationService.showInstantNotification(
  title: 'Hello',
  body: 'This is a notification!',
);

// Schedule notification
await notificationService.scheduleNotification(
  title: 'Reminder',
  body: 'Time is up!',
  scheduledDate: DateTime.now().add(Duration(minutes: 1)),
);
```

## How Push Notifications Work (FCM)

### Architecture
Push notifications are handled by the `FirebaseService` class using `firebase_messaging`.

### Message Handling:
1. **Foreground**: `FirebaseMessaging.onMessage` listener
2. **Background**: `FirebaseMessaging.onMessageOpenedApp` listener
3. **Terminated**: `getInitialMessage()` method
4. **Background Handler**: `firebaseMessagingBackgroundHandler` (top-level function)

### FCM Token:
- Generated automatically on app start
- Refreshed automatically when needed
- Can be used to send targeted notifications

### Code Example:
```dart
// Get FCM token
final token = await FirebaseMessaging.instance.getToken();

// Send notification using token (from backend)
await FirebaseFirestore.instance.collection('messages').add({
  'token': token,
  'title': 'Hello',
  'body': 'Push notification test',
});
```

## Firebase Cloud Messaging Setup

### 1. Server-side Implementation
To send notifications to devices, you need a backend server or Firebase Cloud Functions.

#### Using Firebase Admin SDK (Node.js example):
```javascript
const admin = require('firebase-admin');
admin.initializeApp();

const message = {
  notification: {
    title: 'New Message',
    body: 'You have a new notification!'
  },
  token: fcmDeviceToken
};

admin.messaging().send(message);
```

### 2. Topic Subscriptions
```dart
// Subscribe to a topic
await FirebaseMessaging.instance.subscribeToTopic('news');

// Unsubscribe
await FirebaseMessaging.instance.unsubscribeFromTopic('news');
```

## Screenshots

| Splash Screen | Login Screen | Dashboard |
|---------------|--------------|-----------|
| ![Splash](assets/screenshots/splash.png) | ![Login](assets/screenshots/login.png) | ![Dashboard](assets/screenshots/dashboard.png) |

| Settings | History | Notification |
|----------|---------|--------------|
| ![Settings](assets/screenshots/settings.png) | ![History](assets/screenshots/history.png) | ![Notification](assets/screenshots/notification.png) |

## Troubleshooting

### Common Issues

1. **Notifications not showing**
   - Ensure notification permission is granted
   - Check battery optimization settings
   - Verify notification channel is created

2. **FCM Token is null**
   - Ensure Firebase is initialized before getting token
   - Check internet connection
   - Verify google-services.json is correct

3. **Scheduled notifications not firing**
   - Check if exact alarm permission is granted
   - Disable battery optimization for the app
   - Ensure timezone is initialized

### Debug Tips
```dart
// Enable FCM debug logging
FirebaseMessaging.instance.onMessage.listen((message) {
  debugPrint('Received message: ${message.messageId}');
});
```

## License

This project is licensed under the MIT License.

## Author

Developed as a demonstration project for Flutter local and push notifications.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request
