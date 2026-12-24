import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:si_cehat_mobile/core/database/database_helper.dart';
import 'package:si_cehat_mobile/data/models/activity_log_model.dart';
import 'package:si_cehat_mobile/providers/tracker_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ActivityLogModel loggedBy', () {
    test('round-trips loggedBy child and defaults to parent', () {
      final childAct = ActivityLogModel(
        childId: 1,
        date: '2026-12-24',
        title: 'Makan Sayur Bayam',
        category: 'Gizi Seimbang',
        durationMinutes: 0,
        loggedBy: 'child',
      );
      expect(childAct.isFromChild, isTrue);
      expect(childAct.toMap()['logged_by'], 'child');
      expect(childAct.toJson()['loggedBy'], 'child');

      final parsedChild = ActivityLogModel.fromJson(childAct.toJson());
      expect(parsedChild.loggedBy, 'child');
      expect(parsedChild.isFromChild, isTrue);

      final parentAct = ActivityLogModel.fromMap({
        'child_id': 1,
        'date': '2026-12-24',
        'title': 'Jalan Sore',
      });
      expect(parentAct.loggedBy, 'parent');
      expect(parentAct.isFromChild, isFalse);
    });
  });

  group('TrackerProvider.logChildHabit & SQLite v5', () {
    test('persists zero-minute child habit offline without inflating active minutes', () async {
      SharedPreferences.setMockInitialValues({});
      await DatabaseHelper.instance.resetDemoData();
      final tracker = TrackerProvider();
      final today = DateTime(2026, 12, 24);

      await tracker.loadActivities(1, date: today);
      expect(tracker.childActivityCount, 0);

      await tracker.logChildHabit(
        childId: 1,
        title: 'Makan Sayur & Buah',
        category: 'Gizi Seimbang',
        durationMinutes: 0,
        date: today,
      );

      expect(tracker.childActivityCount, 1);
      expect(tracker.childActivities.first.title, 'Makan Sayur & Buah');
      expect(tracker.childActivities.first.isFromChild, isTrue);
      expect(tracker.totalActiveMinutes, 0);
    });

    test('increments waterGlasses when incrementWaterIfHydration is true', () async {
      SharedPreferences.setMockInitialValues({});
      await DatabaseHelper.instance.resetDemoData();
      final tracker = TrackerProvider();
      final today = DateTime(2026, 12, 24);

      await tracker.loadActivities(1, date: today);
      final beforeWater = tracker.waterGlasses;

      await tracker.logChildHabit(
        childId: 1,
        title: 'Minum Air Putih',
        category: 'Hidrasi Sehat',
        durationMinutes: 0,
        incrementWaterIfHydration: true,
        date: today,
      );

      expect(tracker.waterGlasses, beforeWater + 1);
      expect(tracker.childActivities.any((a) => a.title == 'Minum Air Putih'), isTrue);
    });

    test('persists and loads child_education_progress per childId', () async {
      await DatabaseHelper.instance.resetDemoData();
      await DatabaseHelper.instance.saveChildEducationProgress('child-A', {
        'xp': 120,
        'completed_story_ids': '[0,1]',
        'harvested_plant_ids': '["wortel"]',
        'garden_plots_json': '{}',
        'solved_sugar_ids': '["s1"]',
        'completed_moves_date': '2026-12-24',
        'completed_move_ids': '[0]',
        'unlocked_badge_ids': '["b1"]',
        'updated_at': '2026-12-24T10:00:00.000Z',
      });

      final loadedA =
          await DatabaseHelper.instance.getChildEducationProgress('child-A');
      final loadedB =
          await DatabaseHelper.instance.getChildEducationProgress('child-B');

      expect(loadedA, isNotNull);
      expect(loadedA!['xp'], 120);
      expect(loadedB, isNull);
    });
  });
}
