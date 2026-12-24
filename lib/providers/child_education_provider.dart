import 'dart:convert';
import 'package:flutter/material.dart';
import '../core/api/api_client.dart';
import '../core/api/api_constants.dart';
import '../core/database/database_helper.dart';
import '../data/child_garden_catalog.dart';
import '../data/models/child_education_models.dart';

class ChildEducationProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final ApiClient _apiClient = ApiClient.instance;

  String? _activeChildId;
  int _xp = 0;
  final Set<int> _completedStoryIds = {};
  final Set<String> _harvestedPlantIds = {};
  final Set<String> _solvedSugarIds = {};
  final Set<int> _completedMoveIds = {};
  final Set<String> _unlockedBadgeIds = {};
  String _completedMovesDate = '';
  List<GardenPlotState> _plots = List.generate(
    4,
    (i) => GardenPlotState(plotIndex: i),
  );

  String? get activeChildId => _activeChildId;
  int get xp => _xp;
  Set<int> get completedStoryIds => Set.unmodifiable(_completedStoryIds);
  Set<String> get harvestedPlantIds => Set.unmodifiable(_harvestedPlantIds);
  Set<String> get solvedSugarIds => Set.unmodifiable(_solvedSugarIds);
  Set<int> get completedMoveIds => Set.unmodifiable(_completedMoveIds);
  Set<String> get unlockedBadgeIds => Set.unmodifiable(_unlockedBadgeIds);
  List<GardenPlotState> get plots => List.unmodifiable(_plots);

  GardenPlotState plotAt(int index) {
    if (index < 0 || index >= _plots.length) {
      return GardenPlotState(plotIndex: index);
    }
    return _plots[index];
  }

  static String _dateStr(DateTime dt) =>
      dt.toIso8601String().substring(0, 10);

  Future<void> loadForChild(String childId, {DateTime? today}) async {
    _activeChildId = childId;
    final todayStr = _dateStr(today ?? DateTime.now());

    _xp = 0;
    _completedStoryIds.clear();
    _harvestedPlantIds.clear();
    _solvedSugarIds.clear();
    _completedMoveIds.clear();
    _unlockedBadgeIds.clear();
    _completedMovesDate = todayStr;
    _plots = List.generate(4, (i) => GardenPlotState(plotIndex: i));

    final saved = await _dbHelper.getChildEducationProgress(childId);
    if (saved != null) {
      _xp = (saved['xp'] as num?)?.toInt() ?? 0;

      try {
        final stories =
            jsonDecode(saved['completed_story_ids'] as String? ?? '[]') as List;
        _completedStoryIds.addAll(stories.map((e) => (e as num).toInt()));
      } catch (_) {}

      try {
        final plants =
            jsonDecode(saved['harvested_plant_ids'] as String? ?? '[]') as List;
        _harvestedPlantIds.addAll(plants.map((e) => e.toString()));
      } catch (_) {}

      try {
        final sugars =
            jsonDecode(saved['solved_sugar_ids'] as String? ?? '[]') as List;
        _solvedSugarIds.addAll(sugars.map((e) => e.toString()));
      } catch (_) {}

      try {
        final badges =
            jsonDecode(saved['unlocked_badge_ids'] as String? ?? '[]') as List;
        _unlockedBadgeIds.addAll(badges.map((e) => e.toString()));
      } catch (_) {}

      final savedMovesDate = saved['completed_moves_date'] as String? ?? '';
      if (savedMovesDate == todayStr) {
        try {
          final moves =
              jsonDecode(saved['completed_move_ids'] as String? ?? '[]') as List;
          _completedMoveIds.addAll(moves.map((e) => (e as num).toInt()));
        } catch (_) {}
      } else {
        // Daily reset for Gerak Yuk! checklist when the calendar day changes.
        _completedMoveIds.clear();
        _completedMovesDate = todayStr;
      }

      try {
        final rawPlots =
            jsonDecode(saved['garden_plots_json'] as String? ?? '{}')
                as Map<String, dynamic>;
        _plots = List.generate(4, (i) {
          final raw = rawPlots['$i'];
          return GardenPlotState.fromJson(
            i,
            raw is Map ? Map<String, dynamic>.from(raw) : null,
          );
        });
      } catch (_) {}
    }

    notifyListeners();
  }

  Future<void> _persist({bool syncXp = false}) async {
    final childId = _activeChildId;
    if (childId == null) return;

    final plotsMap = <String, dynamic>{
      for (final plot in _plots) '${plot.plotIndex}': plot.toJson(),
    };

    await _dbHelper.saveChildEducationProgress(childId, {
      'xp': _xp,
      'completed_story_ids': jsonEncode(_completedStoryIds.toList()),
      'harvested_plant_ids': jsonEncode(_harvestedPlantIds.toList()),
      'garden_plots_json': jsonEncode(plotsMap),
      'solved_sugar_ids': jsonEncode(_solvedSugarIds.toList()),
      'completed_moves_date': _completedMovesDate,
      'completed_move_ids': jsonEncode(_completedMoveIds.toList()),
      'unlocked_badge_ids': jsonEncode(_unlockedBadgeIds.toList()),
      'updated_at': DateTime.now().toIso8601String(),
    });

    if (syncXp) {
      try {
        final token = await _apiClient.getToken();
        if (token != null && token.isNotEmpty) {
          await _apiClient.post(
            ApiConstants.progress,
            body: {
              'childId': childId,
              'date': _dateStr(DateTime.now()),
              'xpEarned': _xp,
            },
          );
        }
      } catch (_) {}
    }
  }

  void _evaluateBadges({int waterGlasses = 0, int childActivityCount = 0}) {
    if (_harvestedPlantIds.isNotEmpty) {
      _unlockedBadgeIds.add('petani_cilik');
    }
    if (_harvestedPlantIds.length >= 4) {
      _unlockedBadgeIds.add('ahli_kebun');
    }
    if (_completedStoryIds.isNotEmpty) {
      _unlockedBadgeIds.add('kutu_buku');
    }
    if (_completedStoryIds.length >= 10) {
      _unlockedBadgeIds.add('kolektor_cerita');
    }
    if (_completedMoveIds.length >= 3) {
      _unlockedBadgeIds.add('bintang_gerak');
    }
    if (_solvedSugarIds.length >= 3) {
      _unlockedBadgeIds.add('detektif_gula');
    }
    if (_solvedSugarIds.length >= 12) {
      _unlockedBadgeIds.add('master_gula');
    }
    if (waterGlasses >= 4) {
      _unlockedBadgeIds.add('sahabat_air');
    }
    if (childActivityCount >= 3) {
      _unlockedBadgeIds.add('anak_rajin');
    }
    if (_xp >= 150) {
      _unlockedBadgeIds.add('pahlawan_sehat');
    }
  }

  Future<void> syncActivityBadges({
    required int waterGlasses,
    required int childActivityCount,
  }) async {
    final before = _unlockedBadgeIds.length;
    _evaluateBadges(
      waterGlasses: waterGlasses,
      childActivityCount: childActivityCount,
    );
    if (_unlockedBadgeIds.length != before) {
      await _persist();
      notifyListeners();
    }
  }

  Future<void> plantSeed(int plotIndex, String plantId) async {
    if (plotIndex < 0 || plotIndex >= _plots.length) return;
    if (ChildGardenCatalog.byId(plantId) == null) return;
    _plots[plotIndex] = GardenPlotState(
      plotIndex: plotIndex,
      plantId: plantId,
      stage: 1,
    );
    await _persist();
    notifyListeners();
  }

  Future<void> waterPlot(int plotIndex) async {
    if (plotIndex < 0 || plotIndex >= _plots.length) return;
    final current = _plots[plotIndex];
    if (current.isEmpty || current.stage >= 2) return;
    _plots[plotIndex] = current.copyWith(stage: 2);
    await _persist();
    notifyListeners();
  }

  Future<void> giveSunlight(int plotIndex) async {
    if (plotIndex < 0 || plotIndex >= _plots.length) return;
    final current = _plots[plotIndex];
    if (current.isEmpty || current.stage < 2 || current.stage >= 3) return;
    _plots[plotIndex] = current.copyWith(stage: 3);
    await _persist();
    notifyListeners();
  }

  Future<int> harvestPlot(int plotIndex, {required bool quizCorrect}) async {
    if (plotIndex < 0 || plotIndex >= _plots.length) return 0;
    final current = _plots[plotIndex];
    if (!current.isReadyToHarvest || current.plantId == null) return 0;

    final earned = quizCorrect ? 25 : 15;
    _harvestedPlantIds.add(current.plantId!);
    _xp += earned;
    _plots[plotIndex] = GardenPlotState(plotIndex: plotIndex);
    _evaluateBadges();
    await _persist(syncXp: true);
    notifyListeners();
    return earned;
  }

  Future<int> completeStory(int storyId) async {
    final alreadyRead = _completedStoryIds.contains(storyId);
    _completedStoryIds.add(storyId);
    final earned = alreadyRead ? 5 : 15;
    _xp += earned;
    _evaluateBadges();
    await _persist(syncXp: true);
    notifyListeners();
    return earned;
  }

  Future<bool> toggleMoveDone(int moveId, DateTime today) async {
    final todayStr = _dateStr(today);
    if (_completedMovesDate != todayStr) {
      _completedMoveIds.clear();
      _completedMovesDate = todayStr;
    }

    bool added = false;
    if (_completedMoveIds.contains(moveId)) {
      _completedMoveIds.remove(moveId);
    } else {
      _completedMoveIds.add(moveId);
      _xp += 10;
      added = true;
    }
    _evaluateBadges();
    await _persist(syncXp: added);
    notifyListeners();
    return added;
  }

  Future<int> solveSugarChallenge(String challengeId) async {
    final alreadySolved = _solvedSugarIds.contains(challengeId);
    _solvedSugarIds.add(challengeId);
    final earned = alreadySolved ? 2 : 10;
    _xp += earned;
    _evaluateBadges();
    await _persist(syncXp: true);
    notifyListeners();
    return earned;
  }

  List<DailyMission> dailyMissions({
    required int waterGlasses,
    required int childActivityCount,
  }) {
    return [
      DailyMission(
        id: 'mission_water',
        title: 'Minum 4 gelas air putih',
        emoji: '💧',
        current: waterGlasses,
        target: 4,
      ),
      DailyMission(
        id: 'mission_move',
        title: 'Selesaikan 1 gerakan di Gerak Yuk!',
        emoji: '🤸',
        current: _completedMoveIds.length,
        target: 1,
      ),
      DailyMission(
        id: 'mission_habit',
        title: 'Catat 2 kegiatan di Kegiatanku',
        emoji: '⭐',
        current: childActivityCount,
        target: 2,
      ),
      DailyMission(
        id: 'mission_learn',
        title: 'Panen sayur atau baca cerita sehat',
        emoji: '🌱',
        current: _harvestedPlantIds.length + _completedStoryIds.length,
        target: 1,
      ),
    ];
  }
}
