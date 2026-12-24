import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../constants/colors.dart';
import '../utils/video_source_resolver.dart';
import 'embedded_video_platform_stub.dart'
    if (dart.library.js_interop) 'embedded_video_platform_web.dart';

/// Multi-source embedded education video player.
///
/// Supports YouTube, direct video URLs (`.mp4`, `.webm`, `.ogg`, `.mov`,
/// `.m4v`, `.m3u8`, relative backend `/uploads/...` paths), Vimeo, Google
/// Drive, Dailymotion, Loom, and generic HTTP(S) video/embed URLs on both
/// mobile (via `webview_flutter`) and Flutter Web (via native HTML5 `<video>`
/// or `<iframe>`).
class YouTubeEmbeddedPlayer extends StatefulWidget {
  static const int defaultSeekStepSeconds = 10;

  final String videoUrl;
  final String? videoId;
  final String? mediaType;
  final String? title;
  final String? fallbackThumbnail;
  final bool startPlaying;
  final int seekStepSeconds;
  final VoidCallback? onPlaybackStarted;
  final ValueChanged<int>? onSeekRequested;

  const YouTubeEmbeddedPlayer({
    super.key,
    required this.videoUrl,
    this.videoId,
    this.mediaType,
    this.title,
    this.fallbackThumbnail,
    this.startPlaying = false,
    this.seekStepSeconds = defaultSeekStepSeconds,
    this.onPlaybackStarted,
    this.onSeekRequested,
  });

  /// Builds the HTML document used in mobile WebViews for direct HTML5 videos,
  /// exposing `window.siCehatSeekBy(deltaSeconds)` for forward/backward seek.
  @visibleForTesting
  static String buildDirectVideoHtml({
    required String playbackUrl,
    String? thumbnailUrl,
  }) {
    final escapedUrl = const HtmlEscape().convert(playbackUrl);
    final escapedPoster = thumbnailUrl != null && thumbnailUrl.isNotEmpty
        ? ' poster="${const HtmlEscape().convert(thumbnailUrl)}"'
        : '';
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; background-color: #000; }
    html, body { width: 100%; height: 100%; overflow: hidden; display: flex; justify-content: center; align-items: center; }
    video { width: 100%; height: 100%; object-fit: contain; background-color: #000; }
  </style>
</head>
<body>
  <video id="sicehat-video" src="$escapedUrl"$escapedPoster controls autoplay playsinline preload="metadata"></video>
  <script>
    window.siCehatSeekBy = function(delta) {
      var video = document.getElementById('sicehat-video') || document.querySelector('video');
      if (!video) return false;
      var current = Number(video.currentTime) || 0;
      var target = current + delta;
      if (target < 0) target = 0;
      if (isFinite(video.duration) && video.duration > 0 && target > video.duration) {
        target = video.duration;
      }
      video.currentTime = target;
      return true;
    };
  </script>
</body>
</html>
''';
  }

  /// Builds the HTML document used in mobile WebViews for iframe embeds
  /// (YouTube, Vimeo, etc.), exposing `window.siCehatSeekBy(deltaSeconds)`.
  @visibleForTesting
  static String buildEmbedIframeHtml({
    required String playbackUrl,
    required VideoSourceKind kind,
  }) {
    final escapedEmbed = const HtmlEscape().convert(playbackUrl);
    final provider = kind == VideoSourceKind.youtube
        ? 'youtube'
        : (kind == VideoSourceKind.vimeo ? 'vimeo' : 'other');
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; background-color: #000; }
    html, body { width: 100%; height: 100%; overflow: hidden; display: flex; justify-content: center; align-items: center; }
    iframe { width: 100%; height: 100%; border: none; }
  </style>
</head>
<body>
  <iframe
    id="sicehat-embed"
    src="$escapedEmbed"
    frameborder="0"
    allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share; fullscreen"
    allowfullscreen>
  </iframe>
  <script>
    (function() {
      var provider = '$provider';
      var iframe = document.getElementById('sicehat-embed');
      var currentTime = 0;
      var duration = 0;
      var subscribed = false;

      function postToIframe(payload) {
        if (!iframe || !iframe.contentWindow) return;
        iframe.contentWindow.postMessage(JSON.stringify(payload), '*');
      }

      function subscribe() {
        if (provider === 'youtube') {
          postToIframe({ event: 'listening', id: 1, channel: 'widget' });
        } else if (provider === 'vimeo') {
          postToIframe({ method: 'addEventListener', value: 'timeupdate' });
        }
      }

      window.addEventListener('message', function(event) {
        var data = event.data;
        if (typeof data === 'string') {
          try { data = JSON.parse(data); } catch (e) { return; }
        }
        if (!data || typeof data !== 'object') return;
        if (provider === 'youtube') {
          if (data.info && typeof data.info.currentTime === 'number') {
            currentTime = data.info.currentTime;
            subscribed = true;
          }
          if (data.info && typeof data.info.duration === 'number') {
            duration = data.info.duration;
          }
        } else if (provider === 'vimeo') {
          if (data.event === 'ready') {
            subscribe();
          } else if (data.event === 'timeupdate' && data.data) {
            if (typeof data.data.seconds === 'number') {
              currentTime = data.data.seconds;
              subscribed = true;
            }
            if (typeof data.data.duration === 'number') {
              duration = data.data.duration;
            }
          }
        }
      });

      if (iframe) {
        iframe.addEventListener('load', function() {
          subscribe();
          setTimeout(function() { if (!subscribed) subscribe(); }, 600);
          setTimeout(function() { if (!subscribed) subscribe(); }, 1500);
        });
      }

      window.siCehatSeekBy = function(delta) {
        var target = currentTime + delta;
        if (target < 0) target = 0;
        if (duration > 0 && target > duration) target = duration;
        currentTime = target;
        if (provider === 'youtube') {
          postToIframe({ event: 'command', func: 'seekTo', args: [target, true] });
          return true;
        } else if (provider === 'vimeo') {
          postToIframe({ method: 'setCurrentTime', value: target });
          return true;
        }
        return false;
      };
    })();
  </script>
</body>
</html>
''';
  }

  @override
  State<YouTubeEmbeddedPlayer> createState() => _YouTubeEmbeddedPlayerState();
}

class _YouTubeEmbeddedPlayerState extends State<YouTubeEmbeddedPlayer> {
  static int _webViewCounter = 0;

  WebViewController? _webViewController;
  String? _webElementViewId;
  Timer? _webLoadFallbackTimer;
  Timer? _seekFeedbackTimer;
  int _accumulatedSeekDelta = 0;
  String? _seekFeedbackText;
  bool _isPlaying = false;
  bool _isLoading = true;
  bool _hasError = false;
  String? _errorMessage;

  ResolvedVideoSource get _source => VideoSourceResolver.resolve(
        videoUrl: widget.videoUrl,
        explicitYouTubeId: widget.videoId,
        mediaType: widget.mediaType,
        fallbackThumbnail: widget.fallbackThumbnail,
      );

  @override
  void initState() {
    super.initState();
    if (widget.startPlaying) {
      _startEmbeddedPlayer();
    }
  }

  @override
  void didUpdateWidget(covariant YouTubeEmbeddedPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl ||
        oldWidget.videoId != widget.videoId ||
        oldWidget.mediaType != widget.mediaType) {
      _stopEmbeddedPlayer();
    }
  }

  @override
  void dispose() {
    _webLoadFallbackTimer?.cancel();
    _seekFeedbackTimer?.cancel();
    if (_webElementViewId != null) {
      disposeWebEmbeddedVideo(_webElementViewId!);
    }
    super.dispose();
  }

  void _startEmbeddedPlayer() {
    final source = _source;
    if (!source.isValid) {
      setState(() {
        _hasError = true;
        _isPlaying = false;
        _isLoading = false;
        _errorMessage = 'Tautan video tidak valid atau belum tersedia.';
      });
      return;
    }

    _webLoadFallbackTimer?.cancel();
    setState(() {
      _isPlaying = true;
      _isLoading = true;
      _hasError = false;
      _errorMessage = null;
    });

    widget.onPlaybackStarted?.call();

    if (kIsWeb) {
      _webElementViewId =
          'sicehat-edu-video-${++_webViewCounter}-${source.kind.name}';
      // Some cross-origin iframes take a moment or don't propagate load events;
      // hide the loading overlay shortly so the native player stays interactive.
      _webLoadFallbackTimer = Timer(const Duration(seconds: 2), () {
        if (mounted && _isLoading) {
          setState(() => _isLoading = false);
        }
      });
      return;
    }

    try {
      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(Colors.black)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (_) {
              if (mounted) setState(() => _isLoading = true);
            },
            onPageFinished: (_) {
              if (mounted) setState(() => _isLoading = false);
            },
            onWebResourceError: (error) {
              debugPrint(
                '[EduVideoPlayer] WebResourceError: ${error.description}',
              );
              if (mounted && (error.isForMainFrame ?? true)) {
                setState(() {
                  _isLoading = false;
                  _hasError = true;
                  _errorMessage =
                      'Gagal memuat pemutar video (${error.description}).';
                });
              }
            },
          ),
        );

      if (source.isDirectVideo) {
        final videoHtml = YouTubeEmbeddedPlayer.buildDirectVideoHtml(
          playbackUrl: source.playbackUrl,
          thumbnailUrl: source.thumbnailUrl,
        );
        final origin = _originForUrl(source.playbackUrl);
        controller.loadHtmlString(videoHtml, baseUrl: origin);
      } else if (source.kind == VideoSourceKind.webEmbed) {
        controller.loadRequest(Uri.parse(source.playbackUrl));
      } else {
        final embedHtml = YouTubeEmbeddedPlayer.buildEmbedIframeHtml(
          playbackUrl: source.playbackUrl,
          kind: source.kind,
        );
        controller.loadHtmlString(
          embedHtml,
          baseUrl: _originForUrl(source.playbackUrl),
        );
      }

      _webViewController = controller;
    } catch (e) {
      setState(() {
        _hasError = true;
        _isLoading = false;
        _errorMessage = 'Terjadi kesalahan pemutar: $e';
      });
    }
  }

  String? _originForUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) return null;
    final port = uri.hasPort ? ':${uri.port}' : '';
    return '${uri.scheme}://${uri.host}$port';
  }

  void _stopEmbeddedPlayer() {
    _webLoadFallbackTimer?.cancel();
    _seekFeedbackTimer?.cancel();
    if (_webElementViewId != null) {
      disposeWebEmbeddedVideo(_webElementViewId!);
    }
    setState(() {
      _isPlaying = false;
      _isLoading = false;
      _hasError = false;
      _webViewController = null;
      _webElementViewId = null;
      _accumulatedSeekDelta = 0;
      _seekFeedbackText = null;
    });
  }

  Future<void> _seekBy(int deltaSeconds) async {
    widget.onSeekRequested?.call(deltaSeconds);

    if (kIsWeb) {
      if (_webElementViewId != null) {
        seekWebEmbeddedVideo(_webElementViewId!, deltaSeconds);
      }
    } else {
      try {
        await _webViewController?.runJavaScript(
          'if (window.siCehatSeekBy) { window.siCehatSeekBy($deltaSeconds); }',
        );
      } catch (e) {
        debugPrint('[EduVideoPlayer] Seek error: $e');
      }
    }

    if (!mounted) return;
    _seekFeedbackTimer?.cancel();
    final sameDirection =
        (_accumulatedSeekDelta > 0 && deltaSeconds > 0) ||
            (_accumulatedSeekDelta < 0 && deltaSeconds < 0);
    final nextDelta = sameDirection
        ? _accumulatedSeekDelta + deltaSeconds
        : deltaSeconds;
    final prefix = nextDelta > 0 ? '+' : '';
    setState(() {
      _accumulatedSeekDelta = nextDelta;
      _seekFeedbackText = '$prefix$nextDelta detik';
    });
    _seekFeedbackTimer = Timer(const Duration(milliseconds: 1100), () {
      if (mounted) {
        setState(() {
          _accumulatedSeekDelta = 0;
          _seekFeedbackText = null;
        });
      }
    });
  }

  Future<void> _openExternalVideo() async {
    final source = _source;
    final targetUrl =
        source.externalUrl.isNotEmpty ? source.externalUrl : widget.videoUrl;
    final uri = Uri.tryParse(targetUrl);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              source.isYouTube
                  ? 'Tidak dapat membuka aplikasi YouTube.'
                  : 'Tidak dapat membuka tautan video.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final source = _source;
    final thumbnailUrl = source.thumbnailUrl ?? '';
    final accentColor =
        source.isYouTube ? Colors.red.shade600 : AppColors.primaryGreen;
    final badgeIconColor =
        source.isYouTube ? Colors.redAccent : AppColors.primarySoft;

    Widget? webPlayerWidget;
    if (kIsWeb && _isPlaying && !_hasError && _webElementViewId != null) {
      webPlayerWidget = buildWebEmbeddedVideo(
        source: source,
        viewId: _webElementViewId!,
        onLoaded: () {
          _webLoadFallbackTimer?.cancel();
          if (mounted && _isLoading) {
            setState(() => _isLoading = false);
          }
        },
        onError: (msg) {
          _webLoadFallbackTimer?.cancel();
          if (mounted) {
            setState(() {
              _isLoading = false;
              _hasError = true;
              _errorMessage = msg;
            });
          }
        },
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(40),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
          alignment: Alignment.center,
          children: [
            // 1A. ACTIVE WEB NATIVE PLAYER (HTML5 <video> / <iframe>)
            if (webPlayerWidget != null) Positioned.fill(child: webPlayerWidget),

            // 1B. ACTIVE MOBILE WEBVIEW PLAYER
            if (!kIsWeb &&
                _isPlaying &&
                _webViewController != null &&
                !_hasError)
              Positioned.fill(
                child: WebViewWidget(controller: _webViewController!),
              ),

            // 2. LOADING STATE OVERLAY
            if (_isPlaying && _isLoading && !_hasError)
              IgnorePointer(
                child: Container(
                  color: Colors.black.withAlpha(180),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                          color: source.isYouTube
                              ? Colors.redAccent
                              : AppColors.primaryGreen,
                          strokeWidth: 3,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          source.loadingLabel,
                          style: TextStyle(
                            color: Colors.white.withAlpha(220),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // 3. ERROR STATE
            if (_hasError)
              Container(
                color: Colors.black87,
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.orangeAccent,
                        size: 36,
                      ),
                      const SizedBox(height: 8),
                      Flexible(
                        child: Text(
                          _errorMessage ?? 'Gagal memuat video preview.',
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _startEmbeddedPlayer,
                              icon: const Icon(
                                Icons.refresh,
                                size: 16,
                                color: Colors.white,
                              ),
                              label: const Text(
                                'Coba Lagi',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.white30),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                            ),
                            if (source.externalUrl.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              ElevatedButton.icon(
                                onPressed: _openExternalVideo,
                                icon: const Icon(
                                  Icons.open_in_new,
                                  size: 16,
                                  color: Colors.white,
                                ),
                                label: Text(
                                  source.externalErrorActionLabel,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: source.isYouTube
                                      ? Colors.red.shade700
                                      : AppColors.primaryGreenDark,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // 4. COVER PREVIEW MODE (When not yet playing)
            if (!_isPlaying && !_hasError) ...[
              // Thumbnail
              if (thumbnailUrl.isNotEmpty)
                Image.network(
                  thumbnailUrl,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: const Color(0xFF1E293B),
                    child: const Center(
                      child: Icon(
                        Icons.movie_outlined,
                        size: 54,
                        color: Colors.white38,
                      ),
                    ),
                  ),
                )
              else
                Container(
                  color: const Color(0xFF1E293B),
                  child: const Center(
                    child: Icon(
                      Icons.movie_outlined,
                      size: 54,
                      color: Colors.white38,
                    ),
                  ),
                ),

              // Gradient Overlay for readability
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withAlpha(50),
                      Colors.black.withAlpha(120),
                    ],
                  ),
                ),
              ),

              // Big Play Button
              Semantics(
                button: true,
                label: 'Putar video ${widget.title ?? ''}'.trim(),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _startEmbeddedPlayer,
                    borderRadius: BorderRadius.circular(50),
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: accentColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withAlpha(120),
                            blurRadius: 18,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        size: 44,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),

              // Top Right Badge: Source label
              Positioned(
                top: 10,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(180),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.white24, width: 0.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        source.isDirectVideo
                            ? Icons.video_file_outlined
                            : Icons.ondemand_video,
                        color: badgeIconColor,
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        source.badgeLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom Banner with quick actions
              Positioned(
                left: 12,
                right: 12,
                bottom: 10,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Putar Langsung CTA
                    Flexible(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: _startEmbeddedPlayer,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryGreen,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryGreen.withAlpha(100),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.play_circle_fill,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Putar Video',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (source.externalUrl.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      // External video launcher button
                      Flexible(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: _openExternalVideo,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withAlpha(190),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.white30,
                                  width: 0.8,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.open_in_new,
                                    color: Colors.white70,
                                    size: 13,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      source.externalActionLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],

            // 5. Active Controls Overlay (When playing)
            if (_isPlaying && !_hasError)
              Positioned(
                top: 8,
                right: 8,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: _stopEmbeddedPlayer,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(200),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.white24, width: 0.5),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.stop_circle_outlined,
                              color: Colors.white,
                              size: 14,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Tutup Player',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (source.externalUrl.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: _openExternalVideo,
                        child: Tooltip(
                          message: source.externalActionLabel,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: Colors.black.withAlpha(200),
                              borderRadius: BorderRadius.circular(6),
                              border:
                                  Border.all(color: Colors.white24, width: 0.5),
                            ),
                            child: const Icon(
                              Icons.open_in_new,
                              color: Colors.white,
                              size: 15,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        if (_isPlaying && !_hasError && source.supportsSeek)
          VideoSeekControlBar(
            stepSeconds: widget.seekStepSeconds,
            feedbackText: _seekFeedbackText,
            onBackward: () => _seekBy(-widget.seekStepSeconds),
            onForward: () => _seekBy(widget.seekStepSeconds),
          ),
      ],
    ),
  );
  }
}

class VideoSeekControlBar extends StatelessWidget {
  final int stepSeconds;
  final String? feedbackText;
  final VoidCallback onBackward;
  final VoidCallback onForward;

  const VideoSeekControlBar({
    super.key,
    required this.stepSeconds,
    required this.feedbackText,
    required this.onBackward,
    required this.onForward,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: const BoxDecoration(
        color: Color(0xFF141E1C),
        border: Border(
          top: BorderSide(color: Colors.white12, width: 1),
        ),
      ),
      child: Row(
        children: [
          _SeekActionButton(
            icon: stepSeconds == 10
                ? Icons.replay_10_rounded
                : Icons.fast_rewind_rounded,
            label: '-${stepSeconds}d',
            tooltip: 'Mundur $stepSeconds Detik',
            onTap: onBackward,
          ),
          Expanded(
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: feedbackText != null
                    ? Container(
                        key: ValueKey(feedbackText),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.primarySoft.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          feedbackText!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.primarySoft,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : Text(
                        'Kontrol durasi',
                        key: const ValueKey('idle'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.65),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
              ),
            ),
          ),
          _SeekActionButton(
            icon: stepSeconds == 10
                ? Icons.forward_10_rounded
                : Icons.fast_forward_rounded,
            label: '+${stepSeconds}d',
            tooltip: 'Maju $stepSeconds Detik',
            iconAfterLabel: true,
            onTap: onForward,
          ),
        ],
      ),
    );
  }
}

class _SeekActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String tooltip;
  final bool iconAfterLabel;
  final VoidCallback onTap;

  const _SeekActionButton({
    required this.icon,
    required this.label,
    required this.tooltip,
    this.iconAfterLabel = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, size: 20, color: Colors.white);
    final labelWidget = Text(
      label,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    );

    return Semantics(
      button: true,
      label: tooltip,
      excludeSemantics: true,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.white.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(999),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 38, minWidth: 74),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: iconAfterLabel
                      ? [labelWidget, const SizedBox(width: 4), iconWidget]
                      : [iconWidget, const SizedBox(width: 4), labelWidget],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
