import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppMode { parent, child }

class MathChallenge {
  final int a;
  final int b;

  const MathChallenge({required this.a, required this.b});

  int get expectedAnswer => a * b;

  String get question => 'Berapa hasil dari $a × $b?';

  bool checkAnswer(String raw) {
    final parsed = int.tryParse(raw.trim());
    return parsed != null && parsed == expectedAnswer;
  }
}

class AppModeProvider extends ChangeNotifier {
  static const String _pinHashKey = 'parent_gate_pin_hash';
  static const String _lastModeKey = 'active_app_mode';
  static const String _pinSalt = 'si_cehat_parent_gate_v1';

  final Random _random = Random();

  AppMode _activeMode = AppMode.parent;
  String? _pinHash;
  bool _initialized = false;
  Future<void>? _initFuture;

  AppMode get activeMode => _activeMode;
  bool get isChildMode => _activeMode == AppMode.child;
  bool get hasPin => _pinHash != null && _pinHash!.isNotEmpty;

  AppModeProvider() {
    _initFuture = _load();
  }

  Future<void> ensureInitialized() async {
    _initFuture ??= _load();
    await _initFuture;
  }

  Future<void> _load() async {
    if (_initialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _pinHash = prefs.getString(_pinHashKey);
      final savedMode = prefs.getString(_lastModeKey);
      _activeMode = savedMode == 'child' ? AppMode.child : AppMode.parent;
    } catch (_) {}
    _initialized = true;
    notifyListeners();
  }

  Future<void> setMode(AppMode mode) async {
    _activeMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _lastModeKey,
        mode == AppMode.child ? 'child' : 'parent',
      );
    } catch (_) {}
  }

  /// Deterministic 64-bit salted hash so PINs are never stored in plaintext.
  static String _hashPin(String pin) {
    final bytes = utf8.encode('$_pinSalt:${pin.trim()}');
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    for (final b in bytes) {
      h1 ^= b;
      h1 = (h1 * 0x01000193) & 0xffffffff;
      h2 ^= (b + 0x51);
      h2 = (h2 * 0x85ebca6b) & 0xffffffff;
    }
    return '${h1.toRadixString(16).padLeft(8, '0')}${h2.toRadixString(16).padLeft(8, '0')}';
  }

  Future<void> setPin(String pin) async {
    final trimmed = pin.trim();
    if (trimmed.length != 4 || int.tryParse(trimmed) == null) {
      throw ArgumentError('PIN harus 4 digit angka');
    }
    final hash = _hashPin(trimmed);
    _pinHash = hash;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_pinHashKey, hash);
    } catch (_) {}
  }

  Future<bool> verifyPin(String pin) async {
    await ensureInitialized();
    if (!hasPin) return false;
    return _pinHash == _hashPin(pin);
  }

  Future<void> clearPin() async {
    _pinHash = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_pinHashKey);
    } catch (_) {}
  }

  MathChallenge generateMathChallenge() {
    final a = 6 + _random.nextInt(4); // 6..9
    final b = 3 + _random.nextInt(7); // 3..9
    return MathChallenge(a: a, b: b);
  }
}
