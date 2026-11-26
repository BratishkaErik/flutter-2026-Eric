import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs, {required this.dark, this.city, this.debugHost});

  final SharedPreferencesAsync? _prefs;
  bool dark;
  String? city;
  String? debugHost;

  Future<void> setDark(bool value) async {
    if (dark == value) return;
    dark = value;
    notifyListeners();
    await _prefs?.setBool('darkMode', value);
  }

  Future<void> setCity(String? value) async {
    if (city == value) return;
    city = value;
    notifyListeners();
    if (value == null) {
      await _prefs?.remove('cityFilter');
    } else {
      await _prefs?.setString('cityFilter', value);
    }
  }

  Future<void> setDebugHost(String? value) async {
    final trimmed = value?.trim();
    final normalized = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    if (debugHost == normalized) return;
    debugHost = normalized;
    notifyListeners();
    if (normalized == null) {
      await _prefs?.remove('debugApiHost');
    } else {
      await _prefs?.setString('debugApiHost', normalized);
    }
  }
}
