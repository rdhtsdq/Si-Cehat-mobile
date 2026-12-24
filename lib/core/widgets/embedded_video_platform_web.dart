import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;
import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;
import '../utils/video_source_resolver.dart';

final Set<String> _registeredViewTypes = <String>{};
final Map<String, _WebVideoController> _activeControllers =
    <String, _WebVideoController>{};

class _WebVideoController {
  final ResolvedVideoSource source;
  web.HTMLVideoElement? videoElement;
  web.HTMLIFrameElement? iframeElement;
  StreamSubscription<web.MessageEvent>? _messageSub;
  Timer? _retrySubTimer;
  double _currentTime = 0;
  double _duration = 0;
  bool _subscribed = false;

  _WebVideoController(this.source);

  void attachVideo(web.HTMLVideoElement video) {
    videoElement = video;
  }

  void attachIframe(web.HTMLIFrameElement iframe) {
    iframeElement = iframe;
    if (!source.isYouTube && source.kind != VideoSourceKind.vimeo) return;

    _messageSub?.cancel();
    _messageSub = web.window.onMessage.listen(_handleMessage);
    iframe.onLoad.listen((_) {
      _subscribe();
      _retrySubTimer?.cancel();
      _retrySubTimer = Timer(const Duration(milliseconds: 600), () {
        if (!_subscribed) _subscribe();
      });
    });
  }

  void _postToIframe(Map<String, dynamic> payload) {
    final contentWindow = iframeElement?.contentWindow;
    if (contentWindow == null) return;
    contentWindow.postMessage(jsonEncode(payload).toJS, '*'.toJS);
  }

  void _subscribe() {
    if (source.isYouTube) {
      _postToIframe({
        'event': 'listening',
        'id': 1,
        'channel': 'widget',
      });
    } else if (source.kind == VideoSourceKind.vimeo) {
      _postToIframe({
        'method': 'addEventListener',
        'value': 'timeupdate',
      });
    }
  }

  void _handleMessage(web.MessageEvent event) {
    final raw = event.data.dartify();
    Map<String, dynamic>? data;
    if (raw is String) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          data = decoded;
        }
      } catch (_) {
        return;
      }
    } else if (raw is Map) {
      data = raw.map((k, v) => MapEntry(k.toString(), v));
    }
    if (data == null) return;

    if (source.isYouTube) {
      final info = data['info'];
      if (info is Map) {
        final time = info['currentTime'];
        final dur = info['duration'];
        if (time is num) {
          _currentTime = time.toDouble();
          _subscribed = true;
        }
        if (dur is num) {
          _duration = dur.toDouble();
        }
      }
    } else if (source.kind == VideoSourceKind.vimeo) {
      if (data['event'] == 'ready') {
        _subscribe();
      } else if (data['event'] == 'timeupdate' && data['data'] is Map) {
        final info = data['data'] as Map;
        final time = info['seconds'];
        final dur = info['duration'];
        if (time is num) {
          _currentTime = time.toDouble();
          _subscribed = true;
        }
        if (dur is num) {
          _duration = dur.toDouble();
        }
      }
    }
  }

  bool seekBy(int deltaSeconds) {
    if (videoElement != null) {
      final video = videoElement!;
      final current = video.currentTime.isFinite ? video.currentTime : 0.0;
      var target = current + deltaSeconds;
      if (target < 0) target = 0;
      final duration = video.duration;
      if (duration.isFinite && duration > 0 && target > duration) {
        target = duration;
      }
      video.currentTime = target;
      return true;
    }

    if (iframeElement != null) {
      var target = _currentTime + deltaSeconds;
      if (target < 0) target = 0;
      if (_duration > 0 && target > _duration) {
        target = _duration;
      }
      _currentTime = target;

      if (source.isYouTube) {
        _postToIframe({
          'event': 'command',
          'func': 'seekTo',
          'args': [target, true],
        });
        return true;
      }
      if (source.kind == VideoSourceKind.vimeo) {
        _postToIframe({
          'method': 'setCurrentTime',
          'value': target,
        });
        return true;
      }
    }
    return false;
  }

  void dispose() {
    _retrySubTimer?.cancel();
    _messageSub?.cancel();
    videoElement = null;
    iframeElement = null;
  }
}

/// Builds a native HTML5 `<video>` (for direct video files) or `<iframe>`
/// (for YouTube, Vimeo, Google Drive, Dailymotion, Loom, or generic embed URLs)
/// on Flutter Web.
Widget? buildWebEmbeddedVideo({
  required ResolvedVideoSource source,
  required String viewId,
  required VoidCallback onLoaded,
  required ValueChanged<String> onError,
}) {
  if (!_registeredViewTypes.contains(viewId)) {
    _registeredViewTypes.add(viewId);
    final controller = _WebVideoController(source);
    _activeControllers[viewId] = controller;

    ui_web.platformViewRegistry.registerViewFactory(viewId, (int _) {
      if (source.isDirectVideo) {
        final video = web.HTMLVideoElement()
          ..src = source.playbackUrl
          ..controls = true
          ..autoplay = true
          ..playsInline = true
          ..preload = 'metadata';
        video.style
          ..width = '100%'
          ..height = '100%'
          ..backgroundColor = '#000'
          ..objectFit = 'contain'
          ..border = 'none';

        if (source.thumbnailUrl != null && source.thumbnailUrl!.isNotEmpty) {
          video.poster = source.thumbnailUrl!;
        }

        controller.attachVideo(video);
        video.onLoadedData.listen((_) => onLoaded());
        video.onCanPlay.listen((_) => onLoaded());
        video.onError.listen((_) {
          onError(
            'Video tidak dapat diputar di browser. Coba buka langsung di tab baru.',
          );
        });
        return video;
      }

      final iframe = web.HTMLIFrameElement()
        ..src = source.playbackUrl
        ..allowFullscreen = true
        ..allow =
            'accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share; fullscreen';
      iframe.style
        ..width = '100%'
        ..height = '100%'
        ..border = 'none'
        ..backgroundColor = '#000';

      controller.attachIframe(iframe);
      iframe.onLoad.listen((_) => onLoaded());
      iframe.onError.listen((_) {
        onError(
          'Gagal memuat pemutar video. Coba buka langsung di tab baru.',
        );
      });
      return iframe;
    });
  }

  return HtmlElementView(viewType: viewId);
}

/// Seeks the active web video or iframe player by [deltaSeconds] (negative for
/// backward, positive for forward).
bool seekWebEmbeddedVideo(String viewId, int deltaSeconds) {
  return _activeControllers[viewId]?.seekBy(deltaSeconds) ?? false;
}

/// Cleans up message listeners and element references for [viewId].
void disposeWebEmbeddedVideo(String viewId) {
  _activeControllers.remove(viewId)?.dispose();
}
