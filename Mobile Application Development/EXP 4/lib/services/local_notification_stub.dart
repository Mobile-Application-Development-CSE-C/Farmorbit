import 'local_notification_types.dart';

class PlatformNotificationBackend {
  Future<void> init({NotificationTapCallback? onTap}) async {}

  Future<NotificationPermissionState> getPermissionStatus() async =>
      NotificationPermissionState.unsupported;

  Future<NotificationPermissionState> requestPermission() async =>
      NotificationPermissionState.unsupported;

  Future<bool> show({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async =>
      false;

  String get platformLabel => 'Unsupported platform';
}
