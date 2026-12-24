import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../core/api/api_constants.dart';
import '../../core/theme/child_theme.dart';

/// Reusable child-mode web module host that renders [path] inside a WebView
/// on Android/iOS and falls back to launching an external browser on Web/Desktop.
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
  late final Uri _moduleUri;

  bool get _supportsWebView =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    _moduleUri = ChildWebModuleScreen.buildModuleUri(widget.path);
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
        ..loadRequest(_moduleUri);
    } else {
      _isLoading = false;
    }
  }

  Future<void> _openExternal() async {
    await launchUrl(_moduleUri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ChildTheme.themeData,
      child: Scaffold(
        backgroundColor: ChildColors.cream,
        appBar: AppBar(
          title: Text(widget.appBarTitle),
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
              ),
      ),
    );
  }
}
