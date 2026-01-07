import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static final PreferencesService instance = PreferencesService._init();
  SharedPreferences? _prefs;

  PreferencesService._init();

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  String? getLastUsedCategory() {
    return _prefs?.getString('last_used_category');
  }

  Future<void> setLastUsedCategory(String categoryId) async {
    await _prefs?.setString('last_used_category', categoryId);
  }

  bool? getAutoMoveCheckedItems() {
    return _prefs?.getBool('auto_move_checked_items');
  }

  Future<void> setAutoMoveCheckedItems(bool value) async {
    await _prefs?.setBool('auto_move_checked_items', value);
  }
}
