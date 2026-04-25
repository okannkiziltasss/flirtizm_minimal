import 'package:shared_preferences/shared_preferences.dart';

class FavoritesStore {
  static const String _kPrefsKey = 'favorite_keys_v1';

  /// Kaydet
  Future<void> save(Set<String> keys) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kPrefsKey, keys.toList());
  }

  /// Yükle
  Future<Set<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kPrefsKey) ?? <String>[];
    return list.toSet();
  }

  /// Temizle (istersen kullanırsın)
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kPrefsKey);
  }
}
