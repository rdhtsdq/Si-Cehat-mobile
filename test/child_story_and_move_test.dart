import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:si_cehat_mobile/core/database/database_helper.dart';
import 'package:si_cehat_mobile/core/theme/child_theme.dart';
import 'package:si_cehat_mobile/data/child_stories_catalog.dart';
import 'package:si_cehat_mobile/providers/app_providers.dart';
import 'package:si_cehat_mobile/screens/child/move_active_screen.dart';
import 'package:si_cehat_mobile/screens/child/story_library_screen.dart';
import 'package:si_cehat_mobile/screens/child/story_reader_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('50 Buku Cerita Interaktif', () {
    testWidgets('filters stories by topic & search and completes 3-step story reader', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await DatabaseHelper.instance.resetDemoData();
      final eduProv = ChildEducationProvider();
      await eduProv.loadForChild('child-1');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [childEducationProvider.overrideWith((ref) => eduProv)],
          child: MaterialApp(
            theme: ChildTheme.themeData,
            home: const StoryLibraryScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('★ 0 / 50 selesai'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Misteri Gula');
      await tester.pumpAndSettle();

      expect(find.text('Misteri Gula di Dalam Minumanku'), findsOneWidget);

      await tester.tap(find.text('Misteri Gula di Dalam Minumanku'));
      await tester.pumpAndSettle();

      // Step 1: open 2 hints
      final story = ChildStoriesCatalog.stories.first;
      await tester.tap(find.text(story.hints[0][0]));
      await tester.pumpAndSettle();
      await tester.tap(find.text(story.hints[1][0]));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Ambil Keputusan'));
      await tester.tap(find.text('Ambil Keputusan'));
      await tester.pumpAndSettle();

      // Step 2: pick correct answer
      await tester.tap(find.text(story.answers[story.goodIndex]));
      await tester.pumpAndSettle();

      // Step 3: finish reading
      expect(find.text('Misteri Terpecahkan! 🎉'), findsOneWidget);
      await tester.ensureVisible(find.text('Selesai Membaca (+15 XP)'));
      await tester.tap(find.text('Selesai Membaca (+15 XP)'));
      await tester.pumpAndSettle();

      expect(eduProv.completedStoryIds, contains(0));
      expect(eduProv.xp, 15);
    });
  });

  group('Gerak Yuk!', () {
    testWidgets('checking move done logs Aktivitas Fisik with loggedBy child', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await DatabaseHelper.instance.resetDemoData();
      final eduProv = ChildEducationProvider();
      await eduProv.loadForChild('1');
      final trackerProv = TrackerProvider();
      await trackerProv.loadActivities(1);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            childEducationProvider.overrideWith((ref) => eduProv),
            trackerProvider.overrideWith((ref) => trackerProv),
          ],
          child: MaterialApp(
            theme: ChildTheme.themeData,
            home: const MoveActiveScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Sudah kulakukan hari ini'));
      await tester.tap(find.text('Sudah kulakukan hari ini'));
      await tester.pumpAndSettle();

      expect(eduProv.completedMoveIds, contains(0));
      expect(
        trackerProv.childActivities.any(
          (a) =>
              a.category == 'Aktivitas Fisik' &&
              a.isFromChild &&
              a.durationMinutes == 15,
        ),
        isTrue,
      );
    });
  });
}
