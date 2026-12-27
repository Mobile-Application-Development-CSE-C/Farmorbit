import 'dart:js_interop';
import 'package:web/web.dart' as web;

import 'local_notification_types.dart';

class PlatformNotificationBackend {
  NotificationTapCallback? _onTap;

  bool get _isSupported {
    try {
      return web.Notification.permission.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> init({NotificationTapCallback? onTap}) async {
    _onTap = onTap;
  }

  Future<NotificationPermissionState> getPermissionStatus() async {
    if (!_isSupported) return NotificationPermissionState.unsupported;
    return _mapPermission(web.Notification.permission);
  }

  Future<NotificationPermissionState> requestPermission() async {
    if (!_isSupported) return NotificationPermissionState.unsupported;
    try {
      final result = await web.Notification.requestPermission().toDart;
      return _mapPermission(result.toDart);
    } catch (_) {
      return NotificationPermissionState.denied;
    }
  }

  Future<bool> show({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_isSupported || web.Notification.permission != 'granted') {
      return false;
    }
    try {
      final notification = web.Notification(
        title,
        web.NotificationOptions(body: body),
      );
      notification.onclick = (web.Event _) {
        _onTap?.call(payload);
        notification.close();
      }.toJS;
      return true;
    } catch (_) {
      return false;
    }
  }

  NotificationPermissionState _mapPermission(String raw) {
    switch (raw) {
      case 'granted':
        return NotificationPermissionState.granted;
      case 'denied':
        return NotificationPermissionState.denied;
      default:
        return NotificationPermissionState.notRequested;
    }
  }

  String get platformLabel => 'Web Browser Notification API';
}
