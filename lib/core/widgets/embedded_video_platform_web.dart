import 'dart:ui_web' as ui_web;
import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;
import '../utils/video_source_resolver.dart';

final Set<String> _registeredViewTypes = <String>{};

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
