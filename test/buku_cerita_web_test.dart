import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:si_cehat_mobile/core/api/api_constants.dart';
import 'package:si_cehat_mobile/screens/child/buku_cerita_web_screen.dart';

void main() {
  test('BukuCeritaWebScreen.buildGameUri points to /buku-cerita/index.html', () {
    final uri = BukuCeritaWebScreen.buildGameUri();
    final baseUri = Uri.parse(ApiConstants.gameWebUrl);

    expect(uri.scheme, baseUri.scheme);
    expect(uri.host, baseUri.host);
    expect(uri.port, baseUri.port);
    expect(uri.path, '/buku-cerita/index.html');
  });

  testWidgets(
    'BukuCeritaWebScreen renders browser launch fallback cleanly without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: BukuCeritaWebScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Buku Cerita Detektif Gizi 📖'), findsOneWidget);
      expect(find.text('Buku Cerita Interaktif (Web)'), findsOneWidget);
      expect(find.text('Buka Buku Cerita'), findsOneWidget);
      expect(find.byTooltip('Buka di Browser'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant(<TargetPlatform>{TargetPlatform.linux}),
  );
}
