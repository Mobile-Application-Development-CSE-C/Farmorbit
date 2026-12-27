enum NotificationPermissionState {
  granted,
  denied,
  notRequested,
  unsupported,
}

typedef NotificationTapCallback = void Function(String? payload);
