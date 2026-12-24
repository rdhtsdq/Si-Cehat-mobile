import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:si_cehat_mobile/core/database/database_helper.dart';
import 'package:si_cehat_mobile/core/theme/child_theme.dart';
import 'package:si_cehat_mobile/providers/app_providers.dart';
import 'package:si_cehat_mobile/screens/child/child_activity_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ChildActivityScreen logs water, 1-tap habits, and renders cleanly at 360x640 1.5x', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseHelper.instance.resetDemoData();
    final trackerProv = TrackerProvider();
    await trackerProv.loadActivities(1);
    final eduProv = ChildEducationProvider();
    await eduProv.loadForChild('1');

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
        overrides: [
          trackerProvider.overrideWith((ref) => trackerProv),
          childEducationProvider.overrideWith((ref) => eduProv),
        ],
        child: MaterialApp(
          theme: ChildTheme.themeData,
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(360, 640),
              textScaler: TextScaler.linear(1.5),
            ),
            child: ChildActivityScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    await tester.tap(find.text('+1 Gelas Air'));
    await tester.pumpAndSettle();
    expect(trackerProv.waterGlasses, 1);

    await tester.drag(find.byType(ListView).first, const Offset(0, -800));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Makan Sayur / Buah'));
    await tester.pumpAndSettle();

    expect(
      trackerProv.childActivities.any(
        (a) =>
            a.title == 'Makan Sayur / Buah' &&
            a.category == 'Gizi Seimbang' &&
            a.isFromChild &&
            a.durationMinutes == 0,
      ),
      isTrue,
    );
    expect(find.text('Makan Sayur / Buah'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
