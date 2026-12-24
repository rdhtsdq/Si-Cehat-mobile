import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:si_cehat_mobile/core/database/database_helper.dart';
import 'package:si_cehat_mobile/core/theme/app_theme.dart';
import 'package:si_cehat_mobile/data/models/activity_log_model.dart';
import 'package:si_cehat_mobile/providers/app_providers.dart';
import 'package:si_cehat_mobile/screens/home/widgets/child_activity_summary_card.dart';
import 'package:si_cehat_mobile/screens/tracker/habit_log_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('HabitLogView displays Dicatat Anak badge and filters by source', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseHelper.instance.resetDemoData();
    final profileProv = ProfileProvider();
    await profileProv.loadProfiles();
    final trackerProv = TrackerProvider();
    final today = DateTime.now();

    await trackerProv.addActivity(
      ActivityLogModel(
        childId: profileProv.activeChild!.id,
        date: today.toIso8601String().substring(0, 10),
        title: 'Jalan Pagi Ibu',
        category: 'Aktivitas Fisik',
        durationMinutes: 20,
        loggedBy: 'parent',
      ),
    );
    await trackerProv.logChildHabit(
      childId: profileProv.activeChild!.id,
      title: 'Minum Air Putih Anak',
      category: 'Hidrasi Sehat',
      durationMinutes: 0,
      date: today,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileProvider.overrideWith((ref) => profileProv),
          trackerProvider.overrideWith((ref) => trackerProv),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: SingleChildScrollView(child: HabitLogView()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jalan Pagi Ibu'), findsOneWidget);
    expect(find.text('Minum Air Putih Anak'), findsOneWidget);
    expect(find.text('Dicatat Anak'), findsWidgets);

    // Filter to child-logged only
    await tester.tap(find.widgetWithText(ChoiceChip, 'Dicatat Anak'));
    await tester.pumpAndSettle();

    expect(find.text('Minum Air Putih Anak'), findsOneWidget);
    expect(find.text('Jalan Pagi Ibu'), findsNothing);
  });

  testWidgets('ChildActivitySummaryCard displays today stats and callbacks', (tester) async {
    var openedChildMode = false;
    var openedTracker = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: ChildActivitySummaryCard(
            childName: 'Ahmad',
            childActivityCount: 3,
            waterGlasses: 5,
            onOpenChildMode: () => openedChildMode = true,
            onOpenTracker: () => openedTracker = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('3 kegiatan'), findsOneWidget);
    expect(find.textContaining('5/8 gelas'), findsOneWidget);

    await tester.tap(find.text('Buka Mode Anak'));
    expect(openedChildMode, isTrue);

    await tester.tap(find.text('Lihat Riwayat'));
    expect(openedTracker, isTrue);
  });
}
