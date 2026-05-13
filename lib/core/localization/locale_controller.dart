import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleController extends ChangeNotifier {
  static const String _prefsLanguageCodeKey = 'app_language_code';

  Locale? _locale;
  Locale? get locale => _locale;

  Future<void> loadSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_prefsLanguageCodeKey);
    if (code == null || code.isEmpty) {
      _locale = null;
      return;
    }
    if (code != 'en' && code != 'ja') {
      _locale = null;
      return;
    }
    _locale = Locale(code);
  }

  Future<void> setLocale(Locale? locale) async {
    _locale = locale;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    if (locale == null) {
      await prefs.remove(_prefsLanguageCodeKey);
      return;
    }
    await prefs.setString(_prefsLanguageCodeKey, locale.languageCode);
  }
}