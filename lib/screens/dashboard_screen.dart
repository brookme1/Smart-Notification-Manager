import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants/constants.dart';
import '../services/services.dart';
import '../models/models.dart';
import '../widgets/dashboard_card.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

/// Dashboard screen containing notification controls and statistics
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final NotificationService _notificationService = NotificationService();
  final FirebaseService _firebaseService = FirebaseService();
  final StorageService _storageService = StorageService();

  int _totalNotifications = 0;
  int _todayNotifications = 0;
  String? _fcmToken;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// Load initial data
  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    _totalNotifications = await _storageService.getNotificationCount();
    _todayNotifications = await _storageService.getTodayNotificationCount();
    _fcmToken = _firebaseService.fcmToken;

    setState(() => _isLoading = false);
  }

  /// Send instant notification
  Future<void> _sendInstantNotification() async {
    await _notificationService.showInstantNotification(
      title: AppStrings.notificationTitle,
      body: 'This is an instant notification sent at ${DateTime.now().hour}:${DateTime.now().minute}',
    );
    _showSnackBar(AppStrings.successNotificationSent);
    _loadData();
  }

  /// Schedule notification for 1 minute later
  Future<void> _scheduleNotification() async {
    final scheduledTime = DateTime.now().add(const Duration(minutes: 1));
    await _notificationService.scheduleNotification(
      title: AppStrings.scheduledNotificationTitle,
      body: AppStrings.scheduledNotificationBody,
      scheduledDate: scheduledTime,
    );
    _showSnackBar(AppStrings.successNotificationScheduled);
    _loadData();
  }

  /// Set daily reminder
  Future<void> _setDailyReminder() async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );

    if (selectedTime != null) {
      await _notificationService.scheduleDailyNotification(
        title: AppStrings.dailyReminderTitle,
        body: AppStrings.dailyReminderBody,
        time: selectedTime,
      );
      _showSnackBar('Daily reminder set for ${selectedTime.format(context)}');
      _loadData();
    }
  }

  /// Cancel all notifications
  Future<void> _cancelAllNotifications() async {
    await _notificationService.cancelAllNotifications();
    _showSnackBar(AppStrings.successNotificationsCancelled);
  }

  /// Test FCM push notification
  Future<void> _testPushNotification() async {
    await _firebaseService.sendTestNotification();
    _showSnackBar('Test push notification sent');
    _loadData();
  }

  /// Show FCM token dialog
  void _showFcmTokenDialog() {
    if (_fcmToken == null) {
      _showSnackBar('FCM token not available');
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.fcmTokenTitle),
        content: SelectableText(
          _fcmToken!,
          style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: _fcmToken!));
              Navigator.pop(context);
              _showSnackBar(AppStrings.fcmTokenCopied);
            },
            icon: const Icon(Icons.copy),
            label: Text(AppStrings.copy),
          ),
        ],
      ),
    );
  }

  /// Show snackbar message
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Navigate to history screen
  void _navigateToHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const HistoryScreen()),
    ).then((_) => _loadData());
  }

  /// Navigate to settings screen
  void _navigateToSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    ).then((_) => _loadData());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.dashboardTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: _showFcmTokenDialog,
            tooltip: 'View FCM Token',
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome message
                    Text(
                      AppStrings.welcomeBack,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ).animate().fadeIn(duration: 300.ms),
                    const SizedBox(height: 8),

                    // Statistics section
                    _buildStatisticsSection(),
                    const SizedBox(height: 24),

                    // Notification actions
                    Text(
                      'Quick Actions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ).animate().fadeIn(duration: 300.ms, delay: 200.ms),
                    const SizedBox(height: 16),

                    // Action cards
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.0,
                      children: [
                        DashboardCard(
                          title: AppStrings.sendInstantNotification,
                          icon: Icons.notifications_active,
                          iconColor: AppColors.localNotification,
                          onTap: _sendInstantNotification,
                        ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
                        DashboardCard(
                          title: AppStrings.scheduleNotification,
                          icon: Icons.schedule,
                          iconColor: AppColors.scheduledNotification,
                          onTap: _scheduleNotification,
                        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
                        DashboardCard(
                          title: AppStrings.dailyReminder,
                          icon: Icons.today,
                          iconColor: AppColors.accent,
                          onTap: _setDailyReminder,
                        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
                        DashboardCard(
                          title: AppStrings.testPushNotification,
                          icon: Icons.cloud,
                          iconColor: AppColors.pushNotification,
                          onTap: _testPushNotification,
                        ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // More actions
                    _buildActionTile(
                      icon: Icons.history,
                      title: AppStrings.viewNotificationHistory,
                      subtitle: AppStrings.historyDesc,
                      onTap: _navigateToHistory,
                    ),
                    const SizedBox(height: 8),
                    _buildActionTile(
                      icon: Icons.cancel,
                      title: AppStrings.cancelAllNotifications,
                      subtitle: AppStrings.cancelNotificationDesc,
                      onTap: _cancelAllNotifications,
                      iconColor: AppColors.error,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  /// Build navigation drawer
  Widget _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: AppColors.primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.notifications,
                    size: 32,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Smart Notification',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'manager@example.com',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text(AppStrings.home),
            selected: true,
            selectedTileColor: AppColors.primary.withOpacity(0.1),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text(AppStrings.history),
            onTap: () {
              Navigator.pop(context);
              _navigateToHistory();
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text(AppStrings.settings),
            onTap: () {
              Navigator.pop(context);
              _navigateToSettings();
            },
          ),
          const Divider(),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text(AppStrings.aboutApp),
            onTap: () {
              Navigator.pop(context);
              _showAboutDialog();
            },
          ),
        ],
      ),
    );
  }

  /// Build statistics section
  Widget _buildStatisticsSection() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            title: AppStrings.totalNotifications,
            value: _totalNotifications.toString(),
            icon: Icons.notifications,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            title: AppStrings.todayNotifications,
            value: _todayNotifications.toString(),
            icon: Icons.today,
            color: AppColors.success,
          ),
        ),
      ],
    ).animate().fadeIn(duration: 300.ms, delay: 100.ms);
  }

  /// Build individual stat card
  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  /// Build action tile
  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return Card(
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: (iconColor ?? AppColors.primary).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: iconColor ?? AppColors.primary,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  /// Show about dialog
  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: AppStrings.appName,
      applicationVersion: AppStrings.appVersion,
      applicationIcon: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.notifications_active, color: Colors.white),
      ),
      children: [
        const Text(
          'A modern Android application demonstrating Local and Push Notifications'
              ' using Flutter and Firebase Cloud Messaging.',
        ),
      ],
    );
  }
}
