import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:si_cehat_mobile/core/database/database_helper.dart';
import 'package:si_cehat_mobile/core/theme/child_theme.dart';
import 'package:si_cehat_mobile/providers/app_providers.dart';
import 'package:si_cehat_mobile/screens/child/child_rewards_screen.dart';
import 'package:si_cehat_mobile/screens/child/sugar_detective_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SugarDetectiveScreen shows spoon comparison, non-shaming feedback & awards XP', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseHelper.instance.resetDemoData();
    final eduProv = ChildEducationProvider();
    await eduProv.loadForChild('child-1');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [childEducationProvider.overrideWith((ref) => eduProv)],
        child: MaterialApp(
          theme: ChildTheme.themeData,
          home: const SugarDetectiveScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Pick higher-sugar option first ("Soda Manis Kaleng")
    await tester.tap(find.text('Soda Manis Kaleng'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Coba periksa lagi'), findsOneWidget);
    expect(eduProv.xp, 0);

    // Pick healthier option ("Air Putih Dingin")
    await tester.tap(find.text('Air Putih Dingin'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Pilihan Tepat!'), findsOneWidget);
    expect(find.textContaining('sendok teh gula'), findsWidgets);
    expect(eduProv.xp, 10);
    expect(eduProv.solvedSugarIds, contains('s1'));
  });

  testWidgets('ChildRewardsScreen shows rank, missions, badges, Parent Gate, and no overflow at 360x640 1.5x', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseHelper.instance.resetDemoData();
    final eduProv = ChildEducationProvider();
    await eduProv.loadForChild('1');
    await eduProv.completeStory(0); // unlocks kutu_buku + 15 XP

    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [childEducationProvider.overrideWith((ref) => eduProv)],
        child: MaterialApp(
          theme: ChildTheme.themeData,
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(360, 640),
              disableAnimations: true,
              textScaler: TextScaler.linear(1.5),
            ),
            child: ChildRewardsScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('15 Bintang XP'), findsOneWidget);
    expect(find.text('Penjelajah Pemula'), findsOneWidget);
    expect(find.text('Misi Harian'), findsOneWidget);
    expect(find.text('Koleksi Lencana'), findsOneWidget);
    expect(find.text('Pembaca Hebat'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Kembali ke Mode Orang Tua'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kembali ke Mode Orang Tua'));
    await tester.pumpAndSettle();

    expect(find.text('Verifikasi Orang Tua'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
