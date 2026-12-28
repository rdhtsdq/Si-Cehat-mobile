import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:si_cehat_mobile/core/database/database_helper.dart';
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

  testWidgets('ChildHomeScreen surfaces daily progress, quick +1 Gelas action, and bento adventures', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseHelper.instance.resetDemoData();

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: ChildShellScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Petualangan Sehat'), findsOneWidget);
    expect(find.textContaining('Bintang XP'), findsOneWidget);
    expect(find.textContaining('Lencana'), findsOneWidget);
    expect(find.text('0/8 gelas hari ini'), findsOneWidget);
    expect(find.text('Misi Hari Ini'), findsOneWidget);
    expect(find.text('Catat Kegiatanku'), findsOneWidget);
    expect(find.text('Petualangan Seru'), findsOneWidget);
    expect(find.text('Kebun Gizi Pixel'), findsOneWidget);
    expect(find.text('Buku Cerita'), findsOneWidget);
    expect(find.text('Gerak Yuk!'), findsOneWidget);
    expect(find.text('Detektif Gula'), findsOneWidget);
    expect(find.text('Piring Sehat Nimbo'), findsOneWidget);

    await tester.tap(find.text('+1 Gelas'));
    await tester.pumpAndSettle();

    expect(find.text('1/8 gelas hari ini'), findsOneWidget);

    await tester.ensureVisible(find.text('Lihat semua'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat semua'));
    await tester.pumpAndSettle();

    expect(find.text('Belajar & Bermain'), findsOneWidget);

    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Catat Kegiatanku'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Catat Kegiatanku'));
    await tester.pumpAndSettle();

    expect(find.text('Makan Sayur / Buah'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ChildPlayHubScreen displays interactive modes, category filters, and no overflow at 360x640 1.5x', (tester) async {
    SharedPreferences.setMockInitialValues({});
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
            child: ChildPlayHubScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kebun Gizi Pixel'), findsOneWidget);
    expect(find.text('Buku Cerita'), findsOneWidget);
    expect(find.text('Gerak Yuk!'), findsOneWidget);
    expect(find.text('Detektif Gula'), findsOneWidget);
    expect(find.text('Piring Sehat Nimbo'), findsOneWidget);
    expect(find.text('Mini Market'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Cerita & Gerak'));
    await tester.pumpAndSettle();
    expect(find.text('Buku Cerita'), findsOneWidget);
    expect(find.text('Gerak Yuk!'), findsOneWidget);
    expect(find.text('Kebun Gizi Pixel'), findsNothing);

    await tester.tap(find.text('Permainan'));
    await tester.pumpAndSettle();
    expect(find.text('Kebun Gizi Pixel'), findsOneWidget);
    expect(find.text('Detektif Gula'), findsOneWidget);
    expect(find.text('Buku Cerita'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
