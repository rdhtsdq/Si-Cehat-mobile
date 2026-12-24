import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:si_cehat_mobile/screens/child/kebun_gizi_web_screen.dart';
// ignore: depend_on_referenced_packages
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

class _FakeWebViewPlatform extends WebViewPlatform {
  _FakePlatformNavigationDelegate? lastNavigationDelegate;
  final List<Uri> loadedUris = <Uri>[];

  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) {
    return _FakePlatformWebViewController(params, this);
  }

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) {
    final delegate = _FakePlatformNavigationDelegate(params);
    lastNavigationDelegate = delegate;
    return delegate;
  }

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) {
    return _FakePlatformWebViewWidget(params);
  }
}

class _FakePlatformWebViewController extends PlatformWebViewController {
  _FakePlatformWebViewController(super.params, this.platform)
      : super.implementation();

  final _FakeWebViewPlatform platform;

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> setBackgroundColor(Color color) async {}

  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate handler,
  ) async {}

  @override
  Future<void> loadRequest(LoadRequestParams params) async {
    platform.loadedUris.add(params.uri);
  }
}

class _FakePlatformNavigationDelegate extends PlatformNavigationDelegate {
  _FakePlatformNavigationDelegate(super.params) : super.implementation();

  NavigationRequestCallback? navigationRequestCallback;
  PageEventCallback? pageStartedCallback;
  PageEventCallback? pageFinishedCallback;
  WebResourceErrorCallback? webResourceErrorCallback;

  @override
  Future<void> setOnNavigationRequest(
    NavigationRequestCallback onNavigationRequest,
  ) async {
    navigationRequestCallback = onNavigationRequest;
  }

  @override
  Future<void> setOnPageStarted(PageEventCallback onPageStarted) async {
    pageStartedCallback = onPageStarted;
  }

  @override
  Future<void> setOnPageFinished(PageEventCallback onPageFinished) async {
    pageFinishedCallback = onPageFinished;
  }

  @override
  Future<void> setOnWebResourceError(
    WebResourceErrorCallback onWebResourceError,
  ) async {
    webResourceErrorCallback = onWebResourceError;
  }
}

class _FakePlatformWebViewWidget extends PlatformWebViewWidget {
  _FakePlatformWebViewWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.expand(
      key: ValueKey('fake-webview-surface'),
    );
  }
}

void main() {
  late WebViewPlatform? previousPlatform;
  late _FakeWebViewPlatform fakePlatform;

  setUp(() {
    previousPlatform = WebViewPlatform.instance;
    fakePlatform = _FakeWebViewPlatform();
    WebViewPlatform.instance = fakePlatform;
  });

  tearDown(() {
    if (previousPlatform != null) {
      WebViewPlatform.instance = previousPlatform;
    }
  });

  testWidgets(
    'Android WebView renders game in-app and ignores sub-resource errors',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: KebunGiziWebScreen()),
      );
      await tester.pump();

      expect(find.byKey(const ValueKey('fake-webview-surface')), findsOneWidget);
      expect(find.byTooltip('Muat Ulang'), findsOneWidget);
      expect(find.text('Kebun Gizi Pixel (Web)'), findsNothing);
      expect(fakePlatform.loadedUris, [KebunGiziWebScreen.buildGameUri()]);

      final delegate = fakePlatform.lastNavigationDelegate!;
      delegate.pageFinishedCallback?.call(
        KebunGiziWebScreen.buildGameUri().toString(),
      );
      await tester.pump();

      // Simulate a sub-resource error (e.g. favicon.ico 404).
      delegate.webResourceErrorCallback?.call(
        const WebResourceError(
          errorCode: 404,
          description: 'net::ERR_HTTP_RESPONSE_CODE_FAILURE',
          isForMainFrame: false,
        ),
      );
      await tester.pump();

      // WebView must remain active in-app and not switch to error/browser view.
      expect(find.byKey(const ValueKey('fake-webview-surface')), findsOneWidget);
      expect(find.text('Gagal Memuat Permainan'), findsNothing);
      expect(find.text('Kebun Gizi Pixel (Web)'), findsNothing);
    },
    variant: const TargetPlatformVariant(<TargetPlatform>{
      TargetPlatform.android,
    }),
  );

  testWidgets(
    'Android main-frame error shows in-app retry and reloads inside WebView',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: KebunGiziWebScreen()),
      );
      await tester.pump();

      final delegate = fakePlatform.lastNavigationDelegate!;
      delegate.webResourceErrorCallback?.call(
        const WebResourceError(
          errorCode: -2,
          description: 'net::ERR_INTERNET_DISCONNECTED',
          isForMainFrame: true,
        ),
      );
      await tester.pump();

      expect(find.text('Gagal Memuat Permainan'), findsOneWidget);
      expect(find.textContaining('ERR_INTERNET_DISCONNECTED'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);
      expect(find.byKey(const ValueKey('fake-webview-surface')), findsNothing);

      await tester.tap(find.text('Coba Lagi'));
      await tester.pump();

      expect(find.byKey(const ValueKey('fake-webview-surface')), findsOneWidget);
      expect(
        fakePlatform.loadedUris,
        [
          KebunGiziWebScreen.buildGameUri(),
          KebunGiziWebScreen.buildGameUri(),
        ],
      );
    },
    variant: const TargetPlatformVariant(<TargetPlatform>{
      TargetPlatform.android,
    }),
  );

  testWidgets(
    'Navigation delegate allows same-host game URLs and blocks external hosts',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: KebunGiziWebScreen()),
      );
      await tester.pump();

      final delegate = fakePlatform.lastNavigationDelegate!;
      final onNav = delegate.navigationRequestCallback!;

      final sameHost = await onNav(
        NavigationRequest(
          url: KebunGiziWebScreen.buildGameUri().toString(),
          isMainFrame: true,
        ),
      );
      final externalHost = await onNav(
        const NavigationRequest(
          url: 'https://example.com/outside',
          isMainFrame: true,
        ),
      );

      expect(sameHost, NavigationDecision.navigate);
      expect(externalHost, NavigationDecision.prevent);
    },
    variant: const TargetPlatformVariant(<TargetPlatform>{
      TargetPlatform.android,
    }),
  );
}
