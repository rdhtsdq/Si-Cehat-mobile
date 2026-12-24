import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:si_cehat_mobile/core/api/api_constants.dart';
import 'package:si_cehat_mobile/screens/child/kebun_gizi_web_screen.dart';

void main() {
  test('KebunGiziWebScreen.buildGameUri points to /kebun-gizi/index.html', () {
    final uri = KebunGiziWebScreen.buildGameUri();
    final baseUri = Uri.parse(ApiConstants.gameWebUrl);

    expect(uri.scheme, baseUri.scheme);
    expect(uri.host, baseUri.host);
    expect(uri.port, baseUri.port);
    expect(uri.path, '/kebun-gizi/index.html');
  });

  testWidgets(
    'KebunGiziWebScreen renders browser launch fallback cleanly without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: KebunGiziWebScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kebun Gizi Pixel 🌱'), findsOneWidget);
      expect(find.text('Kebun Gizi Pixel (Web)'), findsOneWidget);
      expect(find.text('Buka Kebun Gizi Pixel'), findsOneWidget);
      expect(find.byTooltip('Buka di Browser'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant(<TargetPlatform>{TargetPlatform.linux}),
  );
}
