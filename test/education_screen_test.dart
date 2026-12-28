import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:si_cehat_mobile/core/theme/app_theme.dart';
import 'package:si_cehat_mobile/providers/app_providers.dart';
import 'package:si_cehat_mobile/screens/education/education_screen.dart';

void main() {
  testWidgets(
    'EducationScreen in Parent Mode omits Quiz and Piring Sehat Nimbo banner',
    (tester) async {
      final eduProv = EducationProvider(autoLoad: false);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            educationProvider.overrideWith((ref) => eduProv),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const EducationScreen(showBackButton: false),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Edukasi'), findsOneWidget);
      expect(find.text('Video'), findsOneWidget);
      expect(find.text('Podcast'), findsOneWidget);
      expect(find.text('Pustaka'), findsOneWidget);

      expect(find.text('Quiz'), findsNothing);
      expect(find.text('Mulai Kuis Sekarang'), findsNothing);
      expect(find.text('Piring Sehat Nimbo'), findsNothing);
      expect(find.text('PlayLab Game'), findsNothing);
      expect(find.text('Main Sekarang'), findsNothing);
    },
  );
}
