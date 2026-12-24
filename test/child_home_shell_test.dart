import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:si_cehat_mobile/core/database/database_helper.dart';
import 'package:si_cehat_mobile/providers/app_providers.dart';
import 'package:si_cehat_mobile/screens/child/child_play_hub_screen.dart';
import 'package:si_cehat_mobile/screens/child/child_shell_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ChildShellScreen renders 4 tabs, Parent Gate trigger, and no overflow at 360x640 1.5x textScale', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseHelper.instance.resetDemoData();

    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: Size(360, 640),
              disableAnimations: true,
              textScaler: TextScaler.linear(1.5),
            ),
            child: ChildShellScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Belajar'), findsOneWidget);
    expect(find.text('Kegiatanku'), findsOneWidget);
    expect(find.text('Bintangku'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Mode Orang Tua'));
    await tester.pumpAndSettle();

    expect(find.text('Verifikasi Orang Tua'), findsOneWidget);
  });

  testWidgets('ChildPlayHubScreen displays 5 interactive modes and existing games', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: ChildPlayHubScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kebun Gizi'), findsOneWidget);
    expect(find.text('Buku Cerita'), findsOneWidget);
    expect(find.text('Gerak Yuk!'), findsOneWidget);
    expect(find.text('Detektif Gula'), findsOneWidget);
    expect(find.text('Piring Sehat Nimbo'), findsOneWidget);
    expect(find.text('Mini Market'), findsOneWidget);
  });
}
