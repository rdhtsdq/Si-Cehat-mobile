/// Non-web stub for browser Notification API helpers.
bool get isWebNotificationSupported => false;

Future<bool> requestWebNotificationPermission() async => false;

void showWebNotification({
  required String title,
  required String body,
}) {}
