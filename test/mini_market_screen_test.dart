import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:si_cehat_mobile/core/theme/app_theme.dart';
import 'package:si_cehat_mobile/providers/app_providers.dart';
import 'package:si_cehat_mobile/screens/market/mini_market_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'MiniMarketScreen shows simulator popup on first visit and persists Jangan tampilkan lagi',
    (tester) async {
      final eduProv = EducationProvider(autoLoad: false);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [educationProvider.overrideWith((ref) => eduProv)],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MiniMarketScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Simulator notice popup appears automatically on first visit.
      expect(find.text('Info Simulator Belanja'), findsOneWidget);
      expect(find.text('Jangan tampilkan lagi'), findsOneWidget);

      await tester.tap(find.text('Jangan tampilkan lagi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mengerti, Mulai Simulasi'));
      await tester.pumpAndSettle();

      expect(find.text('Info Simulator Belanja'), findsNothing);

      // Reopen via header Info Simulator button anytime.
      await tester.tap(find.byTooltip('Info Simulator'));
      await tester.pumpAndSettle();
      expect(find.text('Info Simulator Belanja'), findsOneWidget);
      await tester.tap(find.text('Mengerti, Mulai Simulasi'));
      await tester.pumpAndSettle();

      // New provider instance reads persisted dismissal.
      final reloaded = MarketProvider();
      await reloaded.load();
      expect(reloaded.isSimulatorNoticeDismissed, isTrue);
    },
  );

  testWidgets('MiniMarketScreen renders cleanly at 360dp with 1.3 text scale and recipe catalog link', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'mini_market_simulator_notice_dismissed': true,
    });
    final eduProv = EducationProvider(autoLoad: false);

    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [educationProvider.overrideWith((ref) => eduProv)],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
            child: const MiniMarketScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mini Market'), findsOneWidget);
    expect(find.text('Anggaran Aktif'), findsOneWidget);
    expect(find.text('Belanja dari Resep Sehat'), findsOneWidget);
    expect(find.text('Paket Belanja Cepat'), findsOneWidget);
    expect(find.text('Wortel'), findsOneWidget);

    // Filter Etalase by first linked recipe (Sayur Asem).
    await tester.ensureVisible(find.text('Filter Bahan').first);
    await tester.tap(find.text('Filter Bahan').first);
    await tester.pumpAndSettle();

    expect(find.textContaining('Filter Resep:'), findsOneWidget);
    expect(find.text('Labu Siam'), findsOneWidget);

    // Clear recipe filter.
    await tester.ensureVisible(find.text('Reset'));
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    // Switch to Dapur Saya tab and verify no overflow.
    await tester.tap(find.text('Dapur Saya'));
    await tester.pumpAndSettle();

    expect(find.text('Dapur Pintar Keluarga'), findsOneWidget);
    expect(find.text('Stok dapur masih kosong'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'MiniMarketScreen supports add to cart, 1-tap recipe add, checkout into Dapur Saya, and reorder',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'mini_market_simulator_notice_dismissed': true,
      });
      final eduProv = EducationProvider(autoLoad: false);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [educationProvider.overrideWith((ref) => eduProv)],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MiniMarketScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Add first visible item (Wortel) to cart.
      await tester.ensureVisible(find.text('Tambah').first);
      await tester.tap(find.text('Tambah').first);
      await tester.pumpAndSettle();

      expect(find.text('1 item di keranjang'), findsOneWidget);
      expect(find.text('Keranjang'), findsOneWidget);

      // Open cart sheet and complete simulated checkout into Dapur Saya.
      await tester.tap(find.text('Keranjang'));
      await tester.pumpAndSettle();

      expect(find.text('Keranjang Belanja'), findsOneWidget);
      await tester.tap(find.text('Simpan ke Dapur'));
      await tester.pumpAndSettle();

      expect(
        find.text('Belanja berhasil disimpan ke Dapur Saya & riwayat.'),
        findsOneWidget,
      );

      // Verify Dapur tab reflects stocked ingredient.
      await tester.tap(find.text('Dapur (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Wortel'), findsOneWidget);

      // Open history sheet, verify order appears, and test Belanja Lagi.
      await tester.tap(find.byTooltip('Riwayat Belanja'));
      await tester.pumpAndSettle();

      expect(find.text('Riwayat Simulasi Belanja'), findsOneWidget);
      expect(find.text('Wortel ×1'), findsOneWidget);

      await tester.tap(find.text('Belanja Lagi'));
      await tester.pumpAndSettle();

      expect(find.text('1 item di keranjang'), findsOneWidget);
    },
  );
}
