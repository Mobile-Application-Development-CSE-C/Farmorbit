import 'local_notification_stub.dart'
    if (dart.library.js_interop) 'local_notification_web.dart'
    if (dart.library.io) 'local_notification_io.dart';
import 'local_notification_types.dart';

export 'local_notification_types.dart';

class LocalNotificationManager {
  static final PlatformNotificationBackend _backend =
      PlatformNotificationBackend();
  static int _nextId = 1000;

  static Future<void> init({NotificationTapCallback? onTap}) =>
      _backend.init(onTap: onTap);

  static Future<NotificationPermissionState> getPermissionStatus() =>
      _backend.getPermissionStatus();

  static Future<NotificationPermissionState> requestPermission() =>
      _backend.requestPermission();

  static Future<bool> show({
    int? id,
    required String title,
    required String body,
    String? payload,
  }) {
    final notificationId = id ?? _nextId++;
    return _backend.show(
      id: notificationId,
      title: title,
      body: body,
      payload: payload,
    );
  }

  static String get platformLabel => _backend.platformLabel;
}
