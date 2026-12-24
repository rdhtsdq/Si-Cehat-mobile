import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:si_cehat_mobile/core/theme/app_theme.dart';
import 'package:si_cehat_mobile/providers/app_mode_provider.dart';
import 'package:si_cehat_mobile/providers/app_providers.dart';
import 'package:si_cehat_mobile/screens/child/widgets/parent_gate_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppModeProvider', () {
    test('generates math challenge with valid integer product', () {
      SharedPreferences.setMockInitialValues({});
      final prov = AppModeProvider();
      final challenge = prov.generateMathChallenge();

      expect(challenge.a, inInclusiveRange(6, 9));
      expect(challenge.b, inInclusiveRange(3, 9));
      expect(challenge.expectedAnswer, challenge.a * challenge.b);
      expect(challenge.checkAnswer('${challenge.expectedAnswer}'), isTrue);
      expect(challenge.checkAnswer('${challenge.expectedAnswer + 1}'), isFalse);
      expect(challenge.checkAnswer('abc'), isFalse);
    });

    test('persists 4-digit PIN as hash (not plaintext) and verifies/clears it', () async {
      SharedPreferences.setMockInitialValues({});
      final prov = AppModeProvider();
      await prov.ensureInitialized();
      expect(prov.hasPin, isFalse);

      await prov.setPin('2580');
      expect(prov.hasPin, isTrue);

      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString('parent_gate_pin_hash');
      expect(stored, isNotNull);
      expect(stored, isNot('2580'));

      expect(await prov.verifyPin('2580'), isTrue);
      expect(await prov.verifyPin('1111'), isFalse);

      await prov.clearPin();
      expect(prov.hasPin, isFalse);
    });
  });

  group('ParentGateSheet', () {
    testWidgets('unlocks via math challenge when no PIN is configured', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final modeProv = AppModeProvider();
      await modeProv.ensureInitialized();

      bool? result;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appModeProvider.overrideWith((ref) => modeProv)],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      result = await ParentGateSheet.show(
                        context,
                        challengeOverride: const MathChallenge(a: 7, b: 8),
                      );
                    },
                    child: const Text('Buka Gate'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka Gate'));
      await tester.pumpAndSettle();

      expect(find.textContaining('7 × 8'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '50');
      await tester.tap(find.text('Buka Mode Orang Tua'));
      await tester.pump();
      expect(find.textContaining('belum tepat'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '56');
      await tester.tap(find.text('Buka Mode Orang Tua'));
      await tester.pumpAndSettle();

      expect(result, isTrue);
    });

    testWidgets('supports PIN entry and Lupa PIN escape hatch in demo mode', (tester) async {
      SharedPreferences.setMockInitialValues({'is_logged_in': true, 'is_demo_mode': true});
      final modeProv = AppModeProvider();
      await modeProv.ensureInitialized();
      await modeProv.setPin('1234');

      bool? result;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appModeProvider.overrideWith((ref) => modeProv)],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      result = await ParentGateSheet.show(
                        context,
                        challengeOverride: const MathChallenge(a: 6, b: 7),
                      );
                    },
                    child: const Text('Buka Gate'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka Gate'));
      await tester.pumpAndSettle();

      expect(find.text('Masukkan PIN Orang Tua'), findsOneWidget);

      await tester.tap(find.text('Lupa PIN?'));
      await tester.pumpAndSettle();

      expect(find.textContaining('6 × 7'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '42');
      await tester.tap(find.text('Buka & Hapus PIN'));
      await tester.pumpAndSettle();

      expect(result, isTrue);
      expect(modeProv.hasPin, isFalse);
    });
  });
}
