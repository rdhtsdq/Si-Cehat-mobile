import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:si_cehat_mobile/core/database/database_helper.dart';
import 'package:si_cehat_mobile/core/theme/app_theme.dart';
import 'package:si_cehat_mobile/providers/app_providers.dart';
import 'package:si_cehat_mobile/screens/child/child_shell_screen.dart';
import 'package:si_cehat_mobile/screens/role/role_selection_screen.dart';
import 'package:si_cehat_mobile/screens/shell/main_shell_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('RoleSelectionScreen renders both mode cards cleanly at 360x640 1.5x textScale', (tester) async {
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
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(360, 640),
              disableAnimations: true,
              textScaler: TextScaler.linear(1.5),
            ),
            child: RoleSelectionScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SI CEHAT'), findsOneWidget);
    expect(find.text('Mau masuk sebagai siapa?'), findsOneWidget);
    expect(find.text('Mode Anak'), findsOneWidget);
    expect(find.text('Mode Orang Tua'), findsOneWidget);
    expect(find.text('Masuk Mode Anak'), findsOneWidget);
    expect(find.text('Masuk Mode Orang Tua'), findsOneWidget);
    expect(find.text('Keluar Akun'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('RoleSelectionScreen enters Child Mode and updates AppModeProvider', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseHelper.instance.resetDemoData();
    final modeProv = AppModeProvider();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appModeProvider.overrideWith((ref) => modeProv)],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const RoleSelectionScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Masuk Mode Anak'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masuk Mode Anak'));
    await tester.pumpAndSettle();

    expect(modeProv.activeMode, AppMode.child);
    expect(find.byType(ChildShellScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('RoleSelectionScreen enters Parent Mode and updates AppModeProvider', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseHelper.instance.resetDemoData();
    final modeProv = AppModeProvider();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appModeProvider.overrideWith((ref) => modeProv)],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const RoleSelectionScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Masuk Mode Orang Tua'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masuk Mode Orang Tua'));
    await tester.pumpAndSettle();

    expect(modeProv.activeMode, AppMode.parent);
    expect(find.byType(MainShellScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
