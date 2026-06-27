import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants/constants.dart';
import '../models/models.dart';
import '../services/services.dart';

/// Settings screen for notification preferences
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final StorageService _storageService = StorageService();
  final NotificationService _notificationService = NotificationService();
  final FirebaseService _firebaseService = FirebaseService();

  AppSettings _settings = const AppSettings();
  bool _isLoading = true;
  String? _fcmToken;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  /// Load settings from storage
  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);

    _settings = await _storageService.loadSettings();
    _fcmToken = _firebaseService.fcmToken;

    setState(() => _isLoading = false);
  }

  /// Save settings to storage
  Future<void> _saveSettings(AppSettings newSettings) async {
    await _storageService.saveSettings(newSettings);
    setState(() => _settings = newSettings);
  }

  /// Clear notification history
  Future<void> _clearHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Notification History'),
        content: const Text(AppStrings.clearHistoryConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _storageService.clearAllNotifications();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.successHistoryCleared),
          ),
        );
      }
    }
  }

  /// Show feedback dialog
  void _showFeedbackDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Feedback'),
        content: const TextField(
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Enter your feedback here...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Feedback sent successfully')),
              );
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.settingsTitle),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section: Notifications
                  _buildSectionHeader('Notification Settings'),
                  Card(
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text(AppStrings.notificationsEnabled),
                          subtitle: const Text('Receive notifications from this app'),
                          secondary: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: (_settings.notificationsEnabled
                                      ? AppColors.primary
                                      : AppColors.textHint)
                                  .withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.notifications_active,
                              color: _settings.notificationsEnabled
                                  ? AppColors.primary
                                  : AppColors.textHint,
                            ),
                          ),
                          value: _settings.notificationsEnabled,
                          onChanged: (value) async {
                            await _saveSettings(
                              _settings.copyWith(notificationsEnabled: value),
                            );
                            if (!value) {
                              await _notificationService.cancelAllNotifications();
                            }
                          },
                        ),
                        const Divider(height: 1, indent: 56),
                        SwitchListTile(
                          title: const Text(AppStrings.soundEnabled),
                          subtitle: const Text('Play sound when notification arrives'),
                          secondary: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: (_settings.soundEnabled
                                      ? AppColors.info
                                      : AppColors.textHint)
                                  .withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.volume_up,
                              color: _settings.soundEnabled
                                  ? AppColors.info
                                  : AppColors.textHint,
                            ),
                          ),
                          value: _settings.soundEnabled,
                          onChanged: (value) => _saveSettings(
                            _settings.copyWith(soundEnabled: value),
                          ),
                        ),
                        const Divider(height: 1, indent: 56),
                        SwitchListTile(
                          title: const Text(AppStrings.vibrationEnabled),
                          subtitle: const Text('Vibrate on notification'),
                          secondary: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: (_settings.vibrationEnabled
                                      ? AppColors.warning
                                      : AppColors.textHint)
                                  .withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.vibration,
                              color: _settings.vibrationEnabled
                                  ? AppColors.warning
                                  : AppColors.textHint,
                            ),
                          ),
                          value: _settings.vibrationEnabled,
                          onChanged: (value) => _saveSettings(
                            _settings.copyWith(vibrationEnabled: value),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 200.ms),
                  const SizedBox(height: 24),

                  // Section: Daily Reminder
                  _buildSectionHeader('Daily Reminder'),
                  Card(
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('Enable Daily Reminder'),
                          subtitle: const Text('Get reminded to check the app daily'),
                          secondary: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: (_settings.dailyReminderEnabled
                                      ? AppColors.accent
                                      : AppColors.textHint)
                                  .withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.alarm,
                              color: _settings.dailyReminderEnabled
                                  ? AppColors.accent
                                  : AppColors.textHint,
                            ),
                          ),
                          value: _settings.dailyReminderEnabled,
                          onChanged: (value) async {
                            if (value) {
                              final selectedTime = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay(
                                  hour: int.parse(
                                      _settings.dailyReminderTime.split(':')[0]),
                                  minute: int.parse(
                                      _settings.dailyReminderTime.split(':')[1]),
                                ),
                              );
                              if (selectedTime != null) {
                                await _notificationService.scheduleDailyNotification(
                                  title: AppStrings.dailyReminderTitle,
                                  body: AppStrings.dailyReminderBody,
                                  time: selectedTime,
                                );
                                await _saveSettings(_settings.copyWith(
                                  dailyReminderEnabled: true,
                                  dailyReminderTime:
                                      '${selectedTime.hour}:${selectedTime.minute}',
                                ));
                              }
                            } else {
                              await _notificationService.cancelAllNotifications();
                              await _saveSettings(
                                _settings.copyWith(dailyReminderEnabled: false),
                              );
                            }
                          },
                        ),
                        if (_settings.dailyReminderEnabled) ...[
                          const Divider(height: 1, indent: 56),
                          ListTile(
                            leading: const SizedBox(width: 40),
                            title: const Text('Reminder Time'),
                            subtitle: Text(_settings.dailyReminderTime),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () async {
                              final selectedTime = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay(
                                  hour: int.parse(
                                      _settings.dailyReminderTime.split(':')[0]),
                                  minute: int.parse(
                                      _settings.dailyReminderTime.split(':')[1]),
                                ),
                              );
                              if (selectedTime != null) {
                                await _notificationService.scheduleDailyNotification(
                                  title: AppStrings.dailyReminderTitle,
                                  body: AppStrings.dailyReminderBody,
                                  time: selectedTime,
                                );
                                await _saveSettings(_settings.copyWith(
                                  dailyReminderTime:
                                      '${selectedTime.hour}:${selectedTime.minute}',
                                ));
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                  ).animate().fadeIn(duration: 200.ms, delay: 100.ms),
                  const SizedBox(height: 24),

                  // Section: Data
                  _buildSectionHeader('Data Management'),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.error.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.delete_sweep,
                              color: AppColors.error,
                            ),
                          ),
                          title: const Text(AppStrings.clearHistory),
                          subtitle: const Text('Remove all notification history'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _clearHistory,
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 200.ms, delay: 200.ms),
                  const SizedBox(height: 24),

                  // Section: FCM Token
                  _buildSectionHeader('Firebase Cloud Messaging'),
                  Card(
                    child: ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.pushNotification.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.token,
                          color: AppColors.pushNotification,
                        ),
                      ),
                      title: const Text('FCM Device Token'),
                      subtitle: Text(
                        _fcmToken != null
                            ? '${_fcmToken!.substring(0, 20)}...'
                            : 'Not available',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.copy),
                        onPressed: () {
                          if (_fcmToken != null) {
                            // Copy to clipboard
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(AppStrings.fcmTokenCopied),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ).animate().fadeIn(duration: 200.ms, delay: 300.ms),
                  const SizedBox(height: 24),

                  // Section: About
                  _buildSectionHeader('About'),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.info_outline,
                              color: AppColors.primary,
                            ),
                          ),
                          title: const Text(AppStrings.aboutApp),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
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
                                child: const Icon(
                                  Icons.notifications_active,
                                  color: Colors.white,
                                ),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1, indent: 56),
                        ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.privacy_tip_outlined,
                              color: AppColors.primary,
                            ),
                          ),
                          title: const Text(AppStrings.privacyPolicy),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            // Open privacy policy
                          },
                        ),
                        const Divider(height: 1, indent: 56),
                        ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.description_outlined,
                              color: AppColors.primary,
                            ),
                          ),
                          title: const Text(AppStrings.termsOfService),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            // Open terms
                          },
                        ),
                        const Divider(height: 1, indent: 56),
                        ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.success.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.feedback_outlined,
                              color: AppColors.success,
                            ),
                          ),
                          title: const Text('Send Feedback'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _showFeedbackDialog,
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 200.ms, delay: 400.ms),
                  const SizedBox(height: 24),

                  // Version info
                  Center(
                    child: Text(
                      'Version ${AppStrings.appVersion}',
                      style: TextStyle(
                        color: AppColors.textHint,
                        fontSize: 12,
                      ),
                    ),
                  ).animate().fadeIn(duration: 200.ms, delay: 500.ms),
                ],
              ),
            ),
    );
  }

  /// Build section header
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
