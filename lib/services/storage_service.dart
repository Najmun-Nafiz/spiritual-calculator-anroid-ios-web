import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/calculation_entry.dart';
import '../models/religion_theme.dart';

/// Persists theme selection, preferences, and calculation history.
class StorageService {
  static const String _keyReligion = 'selected_religion';
  static const String _keyAutoTheme = 'auto_theme_enabled';
  static const String _keyHaptics = 'haptics_enabled';
  static const String _keyScientific = 'scientific_mode_enabled';
  static const String _keyHistory = 'calculation_history';
  static const int _maxHistoryItems = 100;

  Future<ReligionType> loadReligion() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_keyReligion);
    return ReligionType.values.firstWhere(
      (e) => e.name == name,
      orElse: () => ReligionType.islamic,
    );
  }

  Future<void> saveReligion(ReligionType religion) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyReligion, religion.name);
  }

  Future<bool> loadAutoTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyAutoTheme) ?? true;
  }

  Future<void> saveAutoTheme(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyAutoTheme, enabled);
  }

  Future<bool> loadHapticsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyHaptics) ?? true;
  }

  Future<void> saveHapticsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyHaptics, enabled);
  }

  Future<bool> loadScientificMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyScientific) ?? false;
  }

  Future<void> saveScientificMode(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyScientific, enabled);
  }

  Future<List<CalculationEntry>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyHistory);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CalculationEntry.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveHistory(List<CalculationEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final trimmed = entries.take(_maxHistoryItems).toList();
    final encoded = jsonEncode(trimmed.map((e) => e.toJson()).toList());
    await prefs.setString(_keyHistory, encoded);
  }
}
