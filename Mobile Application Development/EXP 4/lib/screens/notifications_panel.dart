import 'package:flutter/material.dart';

import '../models/notification_model.dart';
import '../services/api_service.dart';
import '../services/local_notification_manager.dart';
import '../services/notification_service.dart';

const Color _forest = Color(0xFF183D2A);
const Color _green = Color(0xFF245C3A);
const Color _paleGreen = Color(0xFFEAF1E7);
const Color _gold = Color(0xFFE6A83B);

class NotificationsPanel extends StatefulWidget {
  const NotificationsPanel({
    super.key,
    required this.onUnreadCountChanged,
    required this.onOpenNotification,
  });

  final ValueChanged<int> onUnreadCountChanged;
  final ValueChanged<NotificationModel> onOpenNotification;

  @override
  State<NotificationsPanel> createState() => _NotificationsPanelState();
}

class _NotificationsPanelState extends State<NotificationsPanel> {
  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  bool _loading = true;
  bool _busy = false;
  String? _error;
  NotificationPermissionState _permission =
      NotificationPermissionState.notRequested;

  @override
  void initState() {
    super.initState();
    _initAndLoad();
  }

  Future<void> _initAndLoad() async {
    await LocalNotificationManager.init();
    final perm = await LocalNotificationManager.getPermissionStatus();
    if (mounted) {
      setState(() => _permission = perm);
    }
    await _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final feed = await NotificationService.getMine();
      if (!mounted) return;
      setState(() {
        _notifications = feed.notifications;
        _unreadCount = feed.unreadCount;
        _loading = false;
      });
      widget.onUnreadCountChanged(_unreadCount);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    }
  }

  void _snack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : _forest,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _requestPermission() async {
    final result = await LocalNotificationManager.requestPermission();
    if (!mounted) return;
    setState(() => _permission = result);
    switch (result) {
      case NotificationPermissionState.granted:
        _snack('Notifications enabled on this device.');
        break;
      case NotificationPermissionState.denied:
        _snack(
          'Notification permission denied. Enable it in browser/device settings.',
          isError: true,
        );
        break;
      case NotificationPermissionState.unsupported:
        _snack(
          'System pop-up notifications are unavailable here. In-app alerts remain active.',
        );
        break;
      case NotificationPermissionState.notRequested:
        _snack('Permission request was dismissed.');
        break;
    }
  }

  Future<void> _sendTestNotification() async {
    final shown = await LocalNotificationManager.show(
      title: 'FarmOrbit Notification Test',
      body: 'Local notifications are active and connected to FarmOrbit.',
      payload: 'test',
    );
    if (!mounted) return;
    if (shown) {
      _snack('Test local notification sent.');
    } else if (_permission != NotificationPermissionState.granted) {
      _snack(
        'Tap "Enable Notifications" first to allow browser/device alerts.',
        isError: true,
      );
    } else {
      _snack('Could not display local notification on this platform.');
    }
  }

  Future<void> _markRead(NotificationModel item, {bool open = false}) async {
    if (!item.isRead) {
      try {
        final count = await NotificationService.markAsRead(item.id);
        if (!mounted) return;
        setState(() {
          _notifications = _notifications
              .map((n) => n.id == item.id ? n.copyWith(isRead: true) : n)
              .toList();
          _unreadCount = count;
        });
        widget.onUnreadCountChanged(count);
      } on ApiException catch (error) {
        _snack(error.message, isError: true);
        return;
      }
    }
    if (open && mounted) {
      widget.onOpenNotification(item.copyWith(isRead: true));
    }
  }

  Future<void> _markAllRead() async {
    if (_unreadCount == 0 || _busy) return;
    setState(() => _busy = true);
    try {
      final count = await NotificationService.markAllAsRead();
      if (!mounted) return;
      setState(() {
        _notifications =
            _notifications.map((n) => n.copyWith(isRead: true)).toList();
        _unreadCount = count;
      });
      widget.onUnreadCountChanged(count);
      _snack('All notifications marked as read.');
    } on ApiException catch (error) {
      _snack(error.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteOne(NotificationModel item) async {
    try {
      final count = await NotificationService.deleteOne(item.id);
      if (!mounted) return;
      setState(() {
        _notifications.removeWhere((n) => n.id == item.id);
        _unreadCount = count;
      });
      widget.onUnreadCountChanged(count);
      _snack('Notification removed.');
    } on ApiException catch (error) {
      _snack(error.message, isError: true);
    }
  }

  Future<void> _clear({required bool all}) async {
    if (_notifications.isEmpty || _busy) return;
    if (all) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Clear All Notifications'),
          content: const Text(
            'Delete all notifications from your FarmOrbit account?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Clear All'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    setState(() => _busy = true);
    try {
      final count = await NotificationService.clear(all: all);
      if (!mounted) return;
      await _loadNotifications();
      widget.onUnreadCountChanged(count);
      _snack(all ? 'All notifications cleared.' : 'Read notifications cleared.');
    } on ApiException catch (error) {
      _snack(error.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String get _permissionLabel {
    switch (_permission) {
      case NotificationPermissionState.granted:
        return 'GRANTED';
      case NotificationPermissionState.denied:
        return 'DENIED';
      case NotificationPermissionState.notRequested:
        return 'NOT REQUESTED';
      case NotificationPermissionState.unsupported:
        return 'UNSUPPORTED';
    }
  }

  Color get _permissionColor {
    switch (_permission) {
      case NotificationPermissionState.granted:
        return _green;
      case NotificationPermissionState.denied:
        return Colors.red.shade700;
      case NotificationPermissionState.notRequested:
        return Colors.orange.shade800;
      case NotificationPermissionState.unsupported:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final readCount = _notifications.where((n) => n.isRead).length;
    return RefreshIndicator(
      onRefresh: _loadNotifications,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Notifications',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _forest,
                  ),
                ),
              ),
              Chip(
                backgroundColor: _unreadCount > 0 ? _gold : _paleGreen,
                label: Text(
                  '$_unreadCount Unread',
                  style: const TextStyle(
                    color: _forest,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Real-time booking & machinery alerts stored in MongoDB with local notification support.',
            style: TextStyle(color: Colors.black54, fontSize: 13),
          ),
          const SizedBox(height: 14),
          // Permission & local notification control card
          Card(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFFE6EBDD)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.notifications_active, color: _green),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          LocalNotificationManager.platformLabel,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _forest,
                          ),
                        ),
                      ),
                      Chip(
                        backgroundColor: _paleGreen,
                        label: Text(
                          _permissionLabel,
                          style: TextStyle(
                            color: _permissionColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: _forest),
                        onPressed: _requestPermission,
                        icon: const Icon(Icons.security, size: 17),
                        label: Text(
                          _permission == NotificationPermissionState.granted
                              ? 'Re-check Permission'
                              : 'Enable Notifications',
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _sendTestNotification,
                        icon: const Icon(Icons.send_to_mobile, size: 17),
                        label: const Text('Send Test Alert'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_notifications.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                OutlinedButton.icon(
                  onPressed: (_unreadCount > 0 && !_busy) ? _markAllRead : null,
                  icon: const Icon(Icons.done_all, size: 17),
                  label: const Text('Mark All Read'),
                ),
                OutlinedButton.icon(
                  onPressed: (readCount > 0 && !_busy)
                      ? () => _clear(all: false)
                      : null,
                  icon: const Icon(Icons.cleaning_services_outlined, size: 17),
                  label: const Text('Clear Read'),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
                  ),
                  onPressed: !_busy ? () => _clear(all: true) : null,
                  icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                  label: const Text('Clear All'),
                ),
              ],
            ),
          const SizedBox(height: 10),
          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_error != null)
            Card(
              color: Colors.white,
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    TextButton.icon(
                      onPressed: _loadNotifications,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          else if (_notifications.isEmpty)
            const Card(
              color: Colors.white,
              elevation: 0,
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.notifications_off_outlined,
                      size: 46,
                      color: _green,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'No notifications yet.',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _forest,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Booking requests, status updates, and availability changes will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                  ],
                ),
              ),
            )
          else
            ..._notifications.map(
              (item) => Card(
                color: item.isRead ? Colors.white : _paleGreen,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: item.isRead
                        ? const Color(0xFFE6EBDD)
                        : _green.withValues(alpha: 0.4),
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _markRead(item, open: true),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: item.isRead
                              ? _paleGreen
                              : Colors.white,
                          child: Icon(item.icon, color: item.color, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: TextStyle(
                                        fontWeight: item.isRead
                                            ? FontWeight.w600
                                            : FontWeight.bold,
                                        color: _forest,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  if (!item.isRead)
                                    Container(
                                      width: 9,
                                      height: 9,
                                      margin: const EdgeInsets.only(left: 6),
                                      decoration: const BoxDecoration(
                                        color: _green,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.message,
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 13,
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Text(
                                    item.formattedTimestamp,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (!item.isRead)
                                    TextButton(
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                        minimumSize: const Size(0, 30),
                                      ),
                                      onPressed: () => _markRead(item),
                                      child: const Text(
                                        'Mark read',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                    ),
                                  IconButton(
                                    tooltip: 'Delete notification',
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () => _deleteOne(item),
                                    icon: Icon(
                                      Icons.delete_outline,
                                      size: 18,
                                      color: Colors.red.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
