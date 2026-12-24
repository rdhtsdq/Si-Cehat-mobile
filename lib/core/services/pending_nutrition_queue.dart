import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Append-only queue for nutrition batches that could not be saved while
/// offline. Entries are retried when the nutrition screen loads.
/// Falls back to an in-memory buffer if browser localStorage is unavailable
/// (e.g. iOS Safari Private Browsing or storage quota exceeded).
class PendingNutritionQueue {
  static const String storageKey = 'pending_nutrition_batches';
  final List<String> _memoryFallback = <String>[];

  Future<List<String>> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final items = prefs.getStringList(storageKey);
      if (items != null) {
        _memoryFallback
          ..clear()
          ..addAll(items);
        return List<String>.from(items);
      }
      return List<String>.from(_memoryFallback);
    } catch (e) {
      debugPrint('[PendingNutritionQueue] Storage read fallback: $e');
      return List<String>.from(_memoryFallback);
    }
  }

  Future<int> count() async => (await read()).length;

  Future<void> add(String encodedPayload) async {
    final items = await read();
    items.add(encodedPayload);
    await replace(items);
  }

  Future<void> replace(List<String> items) async {
    _memoryFallback
      ..clear()
      ..addAll(items);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(storageKey, items);
    } catch (e) {
      debugPrint('[PendingNutritionQueue] Storage write fallback: $e');
    }
  }
}
