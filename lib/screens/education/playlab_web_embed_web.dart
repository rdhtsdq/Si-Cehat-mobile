import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;
import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// Embeds the PlayLab HTML5 game in an iframe on Flutter Web (including iOS
/// Safari / PWA) and bridges `window.postMessage` events back to Flutter.
Widget? buildPlayLabWebEmbed({
  required String gameUrl,
  required String allowedOrigin,
  required ValueChanged<String> onBridgeMessage,
  required VoidCallback onLoaded,
}) {
  return _PlayLabWebIframe(
    gameUrl: gameUrl,
    allowedOrigin: allowedOrigin,
    onBridgeMessage: onBridgeMessage,
    onLoaded: onLoaded,
  );
}

class _PlayLabWebIframe extends StatefulWidget {
  final String gameUrl;
  final String allowedOrigin;
  final ValueChanged<String> onBridgeMessage;
  final VoidCallback onLoaded;

  const _PlayLabWebIframe({
    required this.gameUrl,
    required this.allowedOrigin,
    required this.onBridgeMessage,
    required this.onLoaded,
  });

  @override
  State<_PlayLabWebIframe> createState() => _PlayLabWebIframeState();
}

class _PlayLabWebIframeState extends State<_PlayLabWebIframe> {
  static int _viewCounter = 0;
  late final String _viewType;
  StreamSubscription<web.MessageEvent>? _messageSub;
  StreamSubscription<web.Event>? _loadSub;

  @override
  void initState() {
    super.initState();
    _viewCounter++;
    _viewType = 'si-cehat-playlab-iframe-$_viewCounter';

    final allowedHost = Uri.tryParse(widget.allowedOrigin)?.host;
    _messageSub = web.window.onMessage.listen((web.MessageEvent event) {
      final eventHost = Uri.tryParse(event.origin)?.host;
      if (allowedHost != null &&
          allowedHost.isNotEmpty &&
          eventHost != allowedHost) {
        return;
      }
      final raw = event.data.dartify();
      if (raw is String && raw.isNotEmpty) {
        widget.onBridgeMessage(raw);
      } else if (raw is Map) {
        try {
          widget.onBridgeMessage(jsonEncode(raw));
        } catch (_) {}
      }
    });

    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int _) {
      final iframe = web.HTMLIFrameElement()
        ..src = widget.gameUrl
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..allow = 'autoplay; fullscreen'
        ..allowFullscreen = true;
      _loadSub?.cancel();
      _loadSub = iframe.onLoad.listen((_) {
        if (mounted) widget.onLoaded();
      });
      return iframe;
    });
  }

  @override
  void dispose() {
    _messageSub?.cancel();
    _loadSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: _viewType);
  }
}
