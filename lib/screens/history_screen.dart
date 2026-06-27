import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants/constants.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

/// Notification history screen displaying all received notifications
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final StorageService _storageService = StorageService();
  List<NotificationModel> _notifications = [];
  bool _isLoading = true;
  String _selectedFilter = 'all';

  final List<String> _filterOptions = ['all', 'local', 'scheduled', 'daily', 'push'];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  /// Load notifications from storage
  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);

    final notifications = await _storageService.getAllNotifications();

    if (_selectedFilter == 'all') {
      _notifications = notifications;
    } else {
      _notifications = notifications.where((n) => n.type == _selectedFilter).toList();
    }

    setState(() => _isLoading = false);
  }

  /// Delete a specific notification
  Future<void> _deleteNotification(String notificationId) async {
    await _storageService.deleteNotification(notificationId);
    _loadNotifications();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notification deleted'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  /// Clear all notifications with confirmation
  Future<void> _clearAllNotifications() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear History'),
        content: const Text(AppStrings.clearHistoryConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _storageService.clearAllNotifications();
      _loadNotifications();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.successHistoryCleared),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  /// Show notification details
  void _showNotificationDetails(NotificationModel notification) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                notification.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // Type badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: _getTypeColor(notification.type).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  notification.type.toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _getTypeColor(notification.type),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Body
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  notification.body,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Time
              ListTile(
                leading: const Icon(Icons.access_time),
                title: const Text('Received At'),
                subtitle: Text(
                  '${notification.receivedAt.day}/${notification.receivedAt.month}/${notification.receivedAt.year} '
                  'at ${notification.receivedAt.hour}:${notification.receivedAt.minute.toString().padLeft(2, '0')}',
                ),
              ),

              // Data if available
              if (notification.data != null && notification.data!.isNotEmpty) ...[
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.data_object),
                  title: const Text('Additional Data'),
                  subtitle: Text(
                    notification.data.toString(),
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                  ),
                ),
              ],

              const Spacer(),

              // Delete button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _deleteNotification(notification.id);
                  },
                  icon: const Icon(Icons.delete_outline, color: AppColors.error),
                  label: const Text('Delete Notification'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Get color based on notification type
  Color _getTypeColor(String type) {
    switch (type) {
      case 'local':
        return AppColors.localNotification;
      case 'scheduled':
        return AppColors.scheduledNotification;
      case 'daily':
        return AppColors.accent;
      case 'push':
        return AppColors.pushNotification;
      default:
        return AppColors.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.historyTitle),
        actions: [
          if (_notifications.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: _clearAllNotifications,
              tooltip: 'Clear All',
            ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filterOptions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final option = _filterOptions[index];
                final isSelected = _selectedFilter == option;

                return FilterChip(
                  label: Text(
                    option[0].toUpperCase() + option.substring(1),
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.surfaceVariant,
                  onSelected: (selected) {
                    setState(() => _selectedFilter = option);
                    _loadNotifications();
                  },
                );
              },
            ),
          ).animate().fadeIn(duration: 200.ms),
          const Divider(height: 1),

          // Notifications list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _notifications.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: _loadNotifications,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          itemCount: _notifications.length,
                          itemBuilder: (context, index) {
                            final notification = _notifications[index];
                            return NotificationListItem(
                              notification: notification,
                              onTap: () => _showNotificationDetails(notification),
                              onDelete: () => _deleteNotification(notification.id),
                            ).animate().fadeIn(
                              delay: (index * 50).ms,
                            ).slideY(begin: 0.05);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  /// Build empty state widget
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 80,
            color: AppColors.textHint.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            AppStrings.noNotificationsTitle,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.noNotificationsSubtitle,
            style: TextStyle(
              color: AppColors.textHint,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ).animate().fadeIn();
  }
}
