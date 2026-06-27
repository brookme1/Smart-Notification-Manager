# Project Documentation: Smart Notification Manager

## File-by-File Explanation

---

## Core Application Files

### main.dart
The entry point of the Flutter application. It initializes the Flutter framework and runs the SmartNotificationApp widget. This file ensures the Flutter binding is initialized before starting the app.

```dart
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SmartNotificationApp());
}
```

---

### app.dart
Contains the main application widget. It configures MaterialApp with the theme, title, and home screen. The app uses FutureBuilder to initialize Firebase before showing the splash screen.

---

## Screen Components

### screens/splash_screen.dart
- Displays animated splash screen during app initialization
- Initializes NotificationService and FirebaseService
- Automatically navigates to LoginScreen after 2 seconds
- Uses flutter_animate for smooth animations

**Key Methods:**
- `_initializeApp()`: Initializes all services
- Animation: Scale animation on the logo icon

---

### screens/login_screen.dart
- UI-only login screen with email and password fields
- Form validation for email format and password length
- Biometric login option (UI placeholder)
- Smooth transitions to DashboardScreen

**Validation Rules:**
- Email: Must match standard email regex pattern
- Password: Minimum 6 characters

---

### screens/dashboard_screen.dart
- Main screen with notification action cards
- Shows notification statistics (total, today)
- Access to all notification features
- Navigation drawer for screens

**Key Features:**
- Instant notification button
- Schedule notification button
- Daily reminder setup
- FCM token display
- Push notification test

---

### screens/history_screen.dart
- Lists all received notifications
- Filter by notification type (local, scheduled, daily, push)
- Delete individual notifications
- Clear all history with confirmation
- Empty state when no notifications

---

### screens/settings_screen.dart
- Toggle notification preferences
- Sound and vibration settings
- Daily reminder time configuration
- FCM token display
- Clear history option
- App information

---

## Service Layer

### services/notification_service.dart
Handles all local notification operations using flutter_local_notifications package.

**Public Methods:**
| Method | Description |
|--------|-------------|
| `initialize()` | Initialize notification plugin |
| `requestPermissions()` | Request notification permission |
| `showInstantNotification()` | Show immediate notification |
| `scheduleNotification()` | Schedule for future time |
| `scheduleDailyNotification()` | Set repeating daily reminder |
| `cancelAllNotifications()` | Cancel all pending notifications |
| `getPendingNotifications()` | Get list of scheduled notifications |

**Notification Channels (Android):**
- `smart_notifications`: Default channel
- `scheduled_notifications`: Scheduled notifications
- `daily_reminders`: Daily reminder channel
- `high_priority_notifications`: High priority alerts

---

### services/firebase_service.dart
Manages Firebase Cloud Messaging (FCM) for push notifications.

**Message Handlers:**
1. `_handleForegroundMessage()` - App in foreground
2. `_handleMessageOpenedFromBackground()` - App opened from background
3. `_handleMessageOpenedFromTerminated()` - App opened from terminated state
4. `firebaseMessagingBackgroundHandler()` - Background message (top-level function)

**FCM Token Management:**
- Auto-generates on initialization
- Listens for token refresh
- Stores token locally

---

### services/storage_service.dart
SQLite database service for persistent storage.

**Tables:**
- `notifications`: Stores all received notifications
- `settings`: Key-value app settings

**Key Methods:**
| Method | Description |
|--------|-------------|
| `insertNotification()` | Save notification to history |
| `getAllNotifications()` | Retrieve all notifications |
| `getTodayNotificationCount()` | Count today's notifications |
| `saveSettings()` | Persist app settings |
| `loadSettings()` | Retrieve app settings |

---

## Data Models

### models/notification_model.dart
Represents a notification record with:
- id: Unique identifier
- title: Notification title
- body: Notification message
- type: 'local', 'scheduled', 'daily', 'push'
- receivedAt: Timestamp
- isRead: Boolean status
- data: Additional payload

---

### models/app_settings.dart
User preferences model:
- notificationsEnabled
- soundEnabled
- vibrationEnabled
- dailyReminderEnabled
- dailyReminderTime

---

## Constants

### constants/app_colors.dart
Material Design 3 color palette including:
- Primary: Blue (#2563EB)
- Secondary: Cyan (#0EA5E9)
- Status colors: success, warning, error, info
- Notification type colors: purple, orange, cyan, pink

---

### constants/app_strings.dart
All string constants for:
- Screen titles
- Button labels
- Notification content
- Error messages
- Settings labels

---

### constants/app_theme.dart
ThemeData configuration for MaterialApp:
- Color scheme from primary color
- Card, button, input decorations
- Dialog and snackbar themes
- Navigation drawer styling

---

## Utilities

### utils/date_utils.dart
Date formatting helpers:
- `formatDateTime()`: MMM dd, yyyy HH:mm
- `getRelativeTime()`: "2 minutes ago"
- `isToday()`, `isYesterday()`: Date checks
- `getFriendlyDate()`: "Today", "Yesterday", or date

---

### utils/notification_helper.dart
Notification utilities:
- `NotificationType` enum
- `generateNotificationId()`: Timestamp-based ID
- Channel ID constants

---

## Widgets

### widgets/dashboard_card.dart
Reusable action card widget:
- Icon with background color
- Title text
- Tap callback

---

### widgets/notification_list_item.dart
Notification history item:
- Type-based icon and color
- Title, body, timestamp
- Delete button
- Tap for details

---

## Android Configuration

### AndroidManifest.xml
Required permissions:
- POST_NOTIFICATIONS (Android 13+)
- SCHEDULE_EXACT_ALARM
- RECEIVE_BOOT_COMPLETED
- VIBRATE
- WAKE_LOCK

Components:
- MainActivity
- FirebaseMessagingService
- ScheduledNotificationReceiver
- BootReceiver

---

### build.gradle (app level)
- Application ID: com.smartnotification.smart_notification_manager
- Min SDK: 21
- Firebase BOM integration
- Google Services plugin

---

## How Local Notifications Work

### Process Flow:
1. User taps button on dashboard
2. Dashboard calls NotificationService method
3. NotificationService creates notification details with:
   - Android notification channel
   - Notification content (title, body)
   - Optional scheduling parameters
4. flutter_local_notifications plugin displays system notification
5. Notification stored to SQLite via StorageService
6. User sees notification in system tray

### Scheduled Notifications:
- Uses `zonedSchedule()` with timezone
- `AndroidScheduleMode.exactAllowWhileIdle` for precision
- `matchDateTimeComponents.time` for daily repetition
- Requires SCHEDULE_EXACT_ALARM permission

---

## How Push Notifications Work (FCM)

### Process Flow:
1. FirebaseService initializes FCM
2. Device obtains FCM token from Firebase servers
3. Token stored locally and can be sent to backend
4. Backend sends message to Firebase servers
5. Firebase delivers to device via FCM connection
6. FirebaseService receives in appropriate handler
7. Notification displayed/stored

### App States:
| State | Handler | Behavior |
|-------|---------|----------|
| Foreground | onMessage | Shown immediately |
| Background | onMessageOpenedApp | Navigate on tap |
| Terminated | getInitialMessage | Navigate on launch |

### Background Handler:
Top-level function annotated with `@pragma('vm:entry-point')`
required for background message processing.

---

## Dependencies in pubspec.yaml

### Firebase
- `firebase_core`: Initializes Firebase SDK
- `firebase_messaging`: Cloud Messaging implementation

### Local Notifications
- `flutter_local_notifications`: Local notification management
- `timezone`: Timezone support for scheduling
- `flutter_timezone`: Device timezone detection

### Storage
- `sqflite`: SQLite database
- `path`: Path utilities
- `shared_preferences`: Simple key-value storage

### UI/UX
- `provider`: State management
- `flutter_animate`: Declarative animations
- `google_fonts`: Typography
- `intl`: Internationalization

### Utilities
- `uuid`: Unique ID generation
