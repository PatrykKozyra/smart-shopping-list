import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/preferences_service.dart';

class LanguageProvider extends ChangeNotifier {
  static const String _languageKey = 'selected_language';
  Locale _locale = const Locale('pl'); // Default to Polish

  Locale get locale => _locale;
  bool get isPolish => _locale.languageCode == 'pl';
  bool get isEnglish => _locale.languageCode == 'en';

  LanguageProvider() {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final languageCode = PreferencesService.instance.getLanguage();
    if (languageCode != null) {
      _locale = Locale(languageCode);
      notifyListeners();
    }
  }

  Future<void> setLanguage(String languageCode) async {
    if (_locale.languageCode == languageCode) return;
    
    _locale = Locale(languageCode);
    await PreferencesService.instance.setLanguage(languageCode);
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    final newLanguage = _locale.languageCode == 'pl' ? 'en' : 'pl';
    await setLanguage(newLanguage);
  }
}
