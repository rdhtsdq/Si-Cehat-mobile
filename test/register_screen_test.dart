import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:si_cehat_mobile/core/theme/app_theme.dart';
import 'package:si_cehat_mobile/core/utils/password_validator.dart';
import 'package:si_cehat_mobile/screens/auth/register_screen.dart';

void main() {
  group('PasswordValidator', () {
    test('rejects empty password', () {
      expect(PasswordValidator.validate(''), 'Password wajib diisi');
      expect(PasswordValidator.validate('   '), 'Password wajib diisi');
    });

    test('rejects password shorter than 6 characters even with digit and symbol', () {
      final req = PasswordValidator.evaluate('a1!bc');
      expect(req.hasMinLength, isFalse);
      expect(req.hasDigit, isTrue);
      expect(req.hasSymbol, isTrue);
      expect(req.isValid, isFalse);
      expect(
        PasswordValidator.validate('a1!bc'),
        'Password minimal 6 karakter',
      );
    });

    test('rejects password without digit or symbol', () {
      final req = PasswordValidator.evaluate('abcdef');
      expect(req.hasMinLength, isTrue);
      expect(req.hasDigit, isFalse);
      expect(req.hasSymbol, isFalse);
      expect(req.isValid, isFalse);
      expect(
        PasswordValidator.validate('abcdef'),
        'Password harus mengandung angka (0-9) dan simbol (!@#\$% dll.)',
      );
    });

    test('rejects password without symbol', () {
      expect(
        PasswordValidator.validate('abcde1'),
        'Password harus mengandung simbol (!@#\$% dll.)',
      );
    });

    test('rejects password without digit', () {
      expect(
        PasswordValidator.validate('abcde!'),
        'Password harus mengandung angka (0-9)',
      );
    });

    test('does not treat whitespace as a symbol', () {
      final req = PasswordValidator.evaluate('abc 12');
      expect(req.hasSymbol, isFalse);
      expect(req.isValid, isFalse);
    });

    test('accepts valid passwords with >= 6 chars, digit, and symbol', () {
      for (final valid in ['abcd1!', '12345@', 'Bunda#2026', 'pass_9', 'a1-bcd']) {
        final req = PasswordValidator.evaluate(valid);
        expect(req.isValid, isTrue, reason: 'Expected "$valid" to be valid');
        expect(PasswordValidator.validate(valid), isNull);
      }
    });
  });

  group('RegisterScreen password checklist & validation', () {
    Widget buildTestApp() {
      return ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const RegisterScreen(),
        ),
      );
    }

    testWidgets('updates live checklist as user types and blocks invalid submit', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Checklist items are initially visible and unmet.
      expect(find.text('Minimal 6 karakter'), findsOneWidget);
      expect(find.text('Mengandung angka (0-9)'), findsOneWidget);
      expect(find.text('Mengandung simbol (!@#\$% dll.)'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
      expect(find.byIcon(Icons.radio_button_unchecked_rounded), findsNWidgets(3));

      // Fill required fields except valid password.
      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'Ibu Sari');
      await tester.enterText(textFields.at(2), 'sari@example.com');
      await tester.enterText(textFields.at(3), 'abcdef');
      await tester.enterText(textFields.at(4), 'Budi');
      await tester.pump();

      // Only length requirement should be checked while typing (non-blocking).
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.byIcon(Icons.radio_button_unchecked_rounded), findsNWidgets(2));
      expect(
        find.text('Password harus mengandung angka (0-9) dan simbol (!@#\$% dll.)'),
        findsNothing,
      );

      // Submit should show inline error for missing digit & symbol.
      await tester.ensureVisible(find.text('Daftar & Mulai Skrining'));
      await tester.tap(find.text('Daftar & Mulai Skrining'));
      await tester.pump();

      expect(
        find.text('Password harus mengandung angka (0-9) dan simbol (!@#\$% dll.)'),
        findsOneWidget,
      );

      // Add a digit: 2 checks met, error cleared on change.
      await tester.enterText(textFields.at(3), 'abcde1');
      await tester.pump();

      expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(2));
      expect(find.byIcon(Icons.radio_button_unchecked_rounded), findsOneWidget);
      expect(
        find.text('Password harus mengandung angka (0-9) dan simbol (!@#\$% dll.)'),
        findsNothing,
      );

      // Add a symbol: all 3 checks met.
      await tester.enterText(textFields.at(3), 'abcde1!');
      await tester.pump();

      expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(3));
      expect(find.byIcon(Icons.radio_button_unchecked_rounded), findsNothing);
    });

    testWidgets('does not overflow on small screen with 1.3x text scale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
