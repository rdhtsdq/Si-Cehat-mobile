import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../core/api/api_constants.dart';
import '../../core/theme/child_theme.dart';

/// Launches the web-based 16-bit "Kebun Gizi Pixel" HTML5 Canvas game
/// hosted at `${ApiConstants.gameWebUrl}/kebun-gizi/index.html`, mirroring
/// how Piring Sehat Nimbo opens the web game inside mobile WebView or browser.
class KebunGiziWebScreen extends StatefulWidget {
  const KebunGiziWebScreen({super.key});

  static Uri buildGameUri() {
    final baseUri = Uri.parse(ApiConstants.gameWebUrl);
    return baseUri.replace(path: '/kebun-gizi/index.html');
  }

  @override
  State<KebunGiziWebScreen> createState() => _KebunGiziWebScreenState();
}

class _KebunGiziWebScreenState extends State<KebunGiziWebScreen> {
  WebViewController? _controller;
  bool _isLoading = true;
  bool _hasError = false;
  late final Uri _gameUri;

  bool get _supportsWebView =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    _gameUri = KebunGiziWebScreen.buildGameUri();
    if (_supportsWebView) {
      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (_) {
              if (mounted) {
                setState(() {
                  _isLoading = true;
                  _hasError = false;
                });
              }
            },
            onPageFinished: (_) {
              if (mounted) setState(() => _isLoading = false);
            },
            onWebResourceError: (_) {
              if (mounted) {
                setState(() {
                  _isLoading = false;
                  _hasError = true;
                });
              }
            },
          ),
        )
        ..loadRequest(_gameUri);
    } else {
      _isLoading = false;
    }
  }

  Future<void> _openExternal() async {
    await launchUrl(_gameUri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ChildTheme.themeData,
      child: Scaffold(
        backgroundColor: ChildColors.cream,
        appBar: AppBar(
          title: const Text('Kebun Gizi Pixel 🌱'),
          actions: [
            IconButton(
              tooltip: 'Buka di Browser',
              onPressed: _openExternal,
              icon: const Icon(Icons.open_in_new_rounded),
            ),
          ],
        ),
        body: _supportsWebView && _controller != null && !_hasError
            ? Stack(
                children: [
                  WebViewWidget(controller: _controller!),
                  if (_isLoading)
                    const Center(child: CircularProgressIndicator()),
                ],
              )
            : Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🌱', style: TextStyle(fontSize: 56)),
                      const SizedBox(height: 12),
                      Text(
                        'Kebun Gizi Pixel (Web)',
                        style: ChildTypography.sectionTitle,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Mainkan game berkebun pixel art 16-bit untuk mengenal 10 sayur bergizi!',
                        style: ChildTypography.body,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: _openExternal,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Buka Kebun Gizi Pixel'),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
