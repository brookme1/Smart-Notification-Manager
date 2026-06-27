import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import '../models/models.dart';

/// Storage service for local data persistence using SQLite
class StorageService {
  static Database? _database;
  static const String _databaseName = 'smart_notification_manager.db';
  static const int _databaseVersion = 1;

  /// Table names
  static const String tableNotifications = 'notifications';
  static const String tableSettings = 'settings';

  /// Get database instance (singleton pattern)
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initialize the database
  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = p.join(documentsDirectory.path, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Create database tables
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableNotifications (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        type TEXT NOT NULL,
        receivedAt TEXT NOT NULL,
        isRead INTEGER DEFAULT 0,
        data TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableSettings (
        key TEXT PRIMARY KEY,
        value TEXT
      )
    ''');

    // Create index for faster queries
    await db.execute('''
      CREATE INDEX idx_notifications_receivedAt ON $tableNotifications(receivedAt)
    ''');
  }

  /// Handle database upgrades
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle future schema migrations here
    if (oldVersion < 2) {
      // Add future migrations
    }
  }

  // ========== Notification Operations ==========

  /// Insert a new notification record
  Future<String> insertNotification(NotificationModel notification) async {
    final db = await database;
    await db.insert(
      tableNotifications,
      notification.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return notification.id;
  }

  /// Get all notifications sorted by received time (newest first)
  Future<List<NotificationModel>> getAllNotifications() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableNotifications,
      orderBy: 'receivedAt DESC',
    );
    return List.generate(maps.length, (i) {
      return NotificationModel.fromJson(maps[i]);
    });
  }

  /// Get notifications for a specific date
  Future<List<NotificationModel>> getNotificationsForDate(DateTime date) async {
    final db = await database;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final List<Map<String, dynamic>> maps = await db.query(
      tableNotifications,
      where: 'receivedAt >= ? AND receivedAt < ?',
      whereArgs: [startOfDay.toIso8601String(), endOfDay.toIso8601String()],
      orderBy: 'receivedAt DESC',
    );
    return List.generate(maps.length, (i) {
      return NotificationModel.fromJson(maps[i]);
    });
  }

  /// Get notification count
  Future<int> getNotificationCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $tableNotifications',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Get today's notification count
  Future<int> getTodayNotificationCount() async {
    final db = await database;
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $tableNotifications WHERE receivedAt >= ? AND receivedAt < ?',
      [startOfDay.toIso8601String(), endOfDay.toIso8601String()],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    final db = await database;
    await db.update(
      tableNotifications,
      {'isRead': 1},
      where: 'id = ?',
      whereArgs: [notificationId],
    );
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    final db = await database;
    await db.update(
      tableNotifications,
      {'isRead': 1},
    );
  }

  /// Delete a specific notification
  Future<void> deleteNotification(String notificationId) async {
    final db = await database;
    await db.delete(
      tableNotifications,
      where: 'id = ?',
      whereArgs: [notificationId],
    );
  }

  /// Clear all notifications
  Future<void> clearAllNotifications() async {
    final db = await database;
    await db.delete(tableNotifications);
  }

  /// Get unread notification count
  Future<int> getUnreadCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $tableNotifications WHERE isRead = 0',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ========== Settings Operations ==========

  /// Save app settings
  Future<void> saveSettings(AppSettings settings) async {
    final db = await database;
    final settingsMap = settings.toJson();

    for (final entry in settingsMap.entries) {
      await db.insert(
        tableSettings,
        {'key': entry.key, 'value': jsonEncode(entry.value)},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  /// Load app settings
  Future<AppSettings> loadSettings() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(tableSettings);

    if (maps.isEmpty) {
      return const AppSettings();
    }

    final settingsMap = <String, dynamic>{};
    for (final map in maps) {
      final key = map['key'] as String;
      final value = map['value'] as String;
      try {
        settingsMap[key] = jsonDecode(value);
      } catch (_) {
        settingsMap[key] = value;
      }
    }

    return AppSettings.fromJson(settingsMap);
  }

  /// Save FCM token
  Future<void> saveFcmToken(String token) async {
    final db = await database;
    await db.insert(
      tableSettings,
      {'key': 'fcm_token', 'value': token},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Get FCM token
  Future<String?> getFcmToken() async {
    final db = await database;
    final result = await db.query(
      tableSettings,
      where: 'key = ?',
      whereArgs: ['fcm_token'],
    );
    if (result.isNotEmpty) {
      return result.first['value'] as String;
    }
    return null;
  }

  /// Clear all data (for logout)
  Future<void> clearAllData() async {
    final db = await database;
    await db.delete(tableNotifications);
    await db.delete(tableSettings);
  }

  /// Close database connection
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
