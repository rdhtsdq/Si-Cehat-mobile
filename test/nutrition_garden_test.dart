import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:si_cehat_mobile/core/database/database_helper.dart';
import 'package:si_cehat_mobile/core/theme/child_theme.dart';
import 'package:si_cehat_mobile/providers/app_providers.dart';
import 'package:si_cehat_mobile/screens/child/nutrition_garden_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Kebun Gizi: plant, water, sunlight, harvest, nutrition fact & quiz updates XP and Buku Panen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseHelper.instance.resetDemoData();
    final eduProv = ChildEducationProvider();
    await eduProv.loadForChild('child-1');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [childEducationProvider.overrideWith((ref) => eduProv)],
        child: MaterialApp(
          theme: ChildTheme.themeData,
          home: const NutritionGardenScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap first empty plot "Tanam Benih"
    await tester.tap(find.text('Tanam Benih').first);
    await tester.pumpAndSettle();

    // Pick Wortel
    await tester.tap(find.text('Wortel'));
    await tester.pumpAndSettle();

    // Water the plot
    await tester.tap(find.text('Siram Air'));
    await tester.pumpAndSettle();

    // Give sunlight
    await tester.tap(find.text('Sinar Matahari'));
    await tester.pumpAndSettle();

    // Harvest
    await tester.tap(find.text('Panen!'));
    await tester.pumpAndSettle();

    // Nutrition Fact Card & Quiz should appear
    expect(find.textContaining('Vitamin A'), findsWidgets);
    await tester.tap(find.text('Vitamin A'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Simpan ke Buku Panen'));
    await tester.tap(find.text('Simpan ke Buku Panen'));
    await tester.pumpAndSettle();

    expect(eduProv.xp, 25);
    expect(eduProv.harvestedPlantIds, contains('wortel'));

    // Switch to Buku Panen tab
    await tester.tap(find.text('Buku Panen (1/8)'));
    await tester.pumpAndSettle();

    expect(find.text('Wortel'), findsOneWidget);
    expect(find.textContaining('Vitamin A (Beta-karoten)'), findsOneWidget);
  });
}
