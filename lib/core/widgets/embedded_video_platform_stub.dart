import 'package:flutter/widgets.dart';
import '../utils/video_source_resolver.dart';

/// Non-web stub: returns null so mobile platforms use `WebViewWidget`.
Widget? buildWebEmbeddedVideo({
  required ResolvedVideoSource source,
  required String viewId,
  required VoidCallback onLoaded,
  required ValueChanged<String> onError,
}) {
  return null;
}

/// Non-web stub: returns false because mobile platforms seek via `WebViewController`.
bool seekWebEmbeddedVideo(String viewId, int deltaSeconds) {
  return false;
}

/// Non-web stub: no-op cleanup.
void disposeWebEmbeddedVideo(String viewId) {}
