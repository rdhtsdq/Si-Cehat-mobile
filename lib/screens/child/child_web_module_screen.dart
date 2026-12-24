import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../core/api/api_constants.dart';
import '../../core/theme/child_theme.dart';
import 'child_web_embed_stub.dart'
    if (dart.library.js_interop) 'child_web_embed_web.dart';

/// Reusable child-mode web module host that renders [path] inside an in-app
/// WebView on Android/iOS, an embedded iframe on Flutter Web, and falls back
/// to launching an external browser only on unsupported desktop platforms.
class ChildWebModuleScreen extends StatefulWidget {
  final String appBarTitle;
  final String path;
  final String fallbackEmoji;
  final String fallbackHeading;
  final String fallbackDescription;
  final String fallbackButtonLabel;

  const ChildWebModuleScreen({
    super.key,
    required this.appBarTitle,
    required this.path,
    required this.fallbackEmoji,
    required this.fallbackHeading,
    required this.fallbackDescription,
    required this.fallbackButtonLabel,
  });

  static Uri buildModuleUri(String path) {
    final baseUri = Uri.parse(ApiConstants.gameWebUrl);
    return baseUri.replace(path: path);
  }

  @override
  State<ChildWebModuleScreen> createState() => _ChildWebModuleScreenState();
}

class _ChildWebModuleScreenState extends State<ChildWebModuleScreen> {
  WebViewController? _controller;
  bool _isLoading = true;
  bool _hasError = false;
  String? _errorDescription;
  late final Uri _moduleUri;

  bool get _supportsWebView =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS) &&
      WebViewPlatform.instance != null;

  @override
  void initState() {
    super.initState();
    _moduleUri = ChildWebModuleScreen.buildModuleUri(widget.path);
    if (_supportsWebView) {
      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(ChildColors.cream)
        ..setNavigationDelegate(
          NavigationDelegate(
            onNavigationRequest: (NavigationRequest request) {
              final reqUri = Uri.tryParse(request.url);
              final apiUri = Uri.tryParse(ApiConstants.baseUrl);
              final isLocalDevHost = kDebugMode &&
                  (reqUri?.host == 'localhost' || reqUri?.host == '10.0.2.2');
              if (reqUri != null &&
                  (reqUri.host == _moduleUri.host ||
                      reqUri.host == apiUri?.host ||
                      isLocalDevHost ||
                      request.url.startsWith('about:blank'))) {
                return NavigationDecision.navigate;
              }
              debugPrint(
                '[ChildWebModule] Blocked external navigation: ${request.url}',
              );
              return NavigationDecision.prevent;
            },
            onPageStarted: (_) {
              if (mounted) {
                setState(() {
                  _isLoading = true;
                  _hasError = false;
                  _errorDescription = null;
                });
              }
            },
            onPageFinished: (_) {
              if (mounted) setState(() => _isLoading = false);
            },
            onWebResourceError: (WebResourceError error) {
              debugPrint(
                '[ChildWebModule] ResourceError (mainFrame=${error.isForMainFrame}): ${error.description}',
              );
              if (mounted && (error.isForMainFrame ?? true)) {
                setState(() {
                  _isLoading = false;
                  _hasError = true;
                  _errorDescription = error.description;
                });
              }
            },
          ),
        )
        ..loadRequest(_moduleUri);
    } else {
      _isLoading = false;
    }
  }

  @override
  void dispose() {
    _controller?.loadRequest(Uri.parse('about:blank'));
    _controller = null;
    super.dispose();
  }

  void _reload() {
    if (_controller == null) return;
    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorDescription = null;
    });
    _controller!.loadRequest(_moduleUri);
  }

  Future<void> _openExternal() async {
    await launchUrl(_moduleUri, mode: LaunchMode.externalApplication);
  }

  Widget _buildErrorView() {
    final detail = _errorDescription?.trim();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              size: 56,
              color: ChildColors.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'Gagal Memuat Permainan',
              style: ChildTypography.sectionTitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              detail != null && detail.isNotEmpty
                  ? 'Tidak dapat memuat halaman di dalam aplikasi ($detail). Periksa koneksi internetmu lalu coba lagi.'
                  : 'Tidak dapat memuat halaman di dalam aplikasi. Periksa koneksi internetmu lalu coba lagi.',
              style: ChildTypography.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _reload,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _openExternal,
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: const Text('Buka di Browser'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnsupportedFallback() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.fallbackEmoji,
              style: const TextStyle(fontSize: 56),
            ),
            const SizedBox(height: 12),
            Text(
              widget.fallbackHeading,
              style: ChildTypography.sectionTitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              widget.fallbackDescription,
              style: ChildTypography.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _openExternal,
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(widget.fallbackButtonLabel),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget bodyContent;
    if (_supportsWebView && _controller != null) {
      bodyContent = _hasError
          ? _buildErrorView()
          : Stack(
              children: [
                WebViewWidget(controller: _controller!),
                if (_isLoading)
                  const Center(child: CircularProgressIndicator()),
              ],
            );
    } else if (kIsWeb) {
      bodyContent = buildEmbeddedWebModuleIframe(
            uri: _moduleUri,
            viewKey: '${widget.path}-${_moduleUri.hashCode}',
          ) ??
          _buildUnsupportedFallback();
    } else {
      bodyContent = _buildUnsupportedFallback();
    }

    return Theme(
      data: ChildTheme.themeData,
      child: Scaffold(
        backgroundColor: ChildColors.cream,
        appBar: AppBar(
          title: Text(widget.appBarTitle),
          actions: [
            if (_supportsWebView)
              IconButton(
                tooltip: 'Muat Ulang',
                onPressed: _reload,
                icon: const Icon(Icons.refresh_rounded),
              )
            else
              IconButton(
                tooltip: 'Buka di Browser',
                onPressed: _openExternal,
                icon: const Icon(Icons.open_in_new_rounded),
              ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: bodyContent,
        ),
      ),
    );
  }
}
