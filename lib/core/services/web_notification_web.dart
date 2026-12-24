import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:web/web.dart' as web;

/// Safe browser Notification API wrapper (handles iOS Safari tabs where
/// `window.Notification` is undefined until added to Home Screen as a PWA).
bool get isWebNotificationSupported {
  try {
    return globalContext.has('Notification');
  } catch (_) {
    return false;
  }
}

Future<bool> requestWebNotificationPermission() async {
  if (!isWebNotificationSupported) return false;
  try {
    final current = web.Notification.permission;
    if (current == 'granted') return true;
    if (current == 'denied') return false;
    final result = await web.Notification.requestPermission().toDart;
    return result.toDart == 'granted';
  } catch (_) {
    return false;
  }
}

void showWebNotification({
  required String title,
  required String body,
}) {
  if (!isWebNotificationSupported) return;
  try {
    if (web.Notification.permission == 'granted') {
      web.Notification(title, web.NotificationOptions(body: body));
    }
  } catch (_) {}
}
