import 'package:flutter_test/flutter_test.dart';
import 'package:si_cehat_mobile/core/database/database_helper.dart';
import 'package:si_cehat_mobile/data/child_garden_catalog.dart';
import 'package:si_cehat_mobile/data/child_moves_catalog.dart';
import 'package:si_cehat_mobile/data/child_stories_catalog.dart';
import 'package:si_cehat_mobile/data/child_sugar_catalog.dart';
import 'package:si_cehat_mobile/providers/child_education_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Child education catalogs', () {
    test('contains expected counts for stories, plants, moves, sugar challenges, and badges', () {
      expect(ChildStoriesCatalog.stories.length, 50);
      expect(ChildStoriesCatalog.topics.length, 5);
      expect(ChildGardenCatalog.plants.length, 8);
      expect(ChildMovesCatalog.moves.length, 12);
      expect(ChildSugarCatalog.challenges.length, 12);
      expect(ChildSugarCatalog.badges.length, 10);
    });
  });

  group('ChildEducationProvider', () {
    setUp(() async {
      await DatabaseHelper.instance.resetDemoData();
    });

    test('completes Kebun Gizi cycle, awards XP, and unlocks Petani Cilik badge', () async {
      final prov = ChildEducationProvider();
      await prov.loadForChild('child-1');

      expect(prov.xp, 0);
      expect(prov.harvestedPlantIds, isEmpty);

      await prov.plantSeed(0, 'wortel');
      expect(prov.plotAt(0).stage, 1);

      await prov.waterPlot(0);
      expect(prov.plotAt(0).stage, 2);

      await prov.giveSunlight(0);
      expect(prov.plotAt(0).stage, 3);

      await prov.harvestPlot(0, quizCorrect: true);
      expect(prov.plotAt(0).stage, 0);
      expect(prov.harvestedPlantIds, contains('wortel'));
      expect(prov.xp, greaterThanOrEqualTo(20));
      expect(prov.unlockedBadgeIds, contains('petani_cilik'));
    });

    test('isolates progress across different childIds', () async {
      final provA = ChildEducationProvider();
      await provA.loadForChild('child-A');
      await provA.completeStory(0);
      await provA.solveSugarChallenge(ChildSugarCatalog.challenges.first.id);

      final provB = ChildEducationProvider();
      await provB.loadForChild('child-B');

      expect(provB.completedStoryIds, isEmpty);
      expect(provB.solvedSugarIds, isEmpty);
      expect(provB.xp, 0);
    });

    test('resets daily moves on new day while preserving permanent progress', () async {
      final prov = ChildEducationProvider();
      await prov.loadForChild('child-1', today: DateTime(2026, 12, 24));
      await prov.completeStory(3);
      await prov.toggleMoveDone(0, DateTime(2026, 12, 24));

      expect(prov.completedMoveIds, contains(0));
      expect(prov.completedStoryIds, contains(3));

      final reloaded = ChildEducationProvider();
      await reloaded.loadForChild('child-1', today: DateTime(2026, 12, 25));

      expect(reloaded.completedMoveIds, isEmpty);
      expect(reloaded.completedStoryIds, contains(3));
    });
  });
}
