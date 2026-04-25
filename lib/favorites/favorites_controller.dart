import 'package:flutter/foundation.dart';
import 'favorites_store.dart';

class FavoritesController extends ChangeNotifier {
  final FavoritesStore _store;

  final Set<String> _keys = {};
  Set<String> get keys => _keys;

  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;

  FavoritesController(this._store) {
    _init();
  }

  Future<void> _init() async {
    try {
      final loaded = await _store.load();
      _keys
        ..clear()
        ..addAll(loaded);
    } catch (_) {}

    _isLoaded = true;
    notifyListeners();
  }

  bool isFavoriteKey(String key) => _keys.contains(key);

  Future<void> toggleKey(String key) async {
    if (_keys.contains(key)) {
      _keys.remove(key);
    } else {
      _keys.add(key);
    }
    notifyListeners();

    try {
      await _store.save(_keys);
    } catch (_) {}
  }

  Future<void> clearAll() async {
    _keys.clear();
    notifyListeners();
    try {
      await _store.save(_keys);
    } catch (_) {}
  }
}