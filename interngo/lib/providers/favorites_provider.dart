import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
// import '../models/internship_model.dart';

class FavoritesProvider extends ChangeNotifier {
  Set<String> _favoriteIds = {};

  Set<String> get favoriteIds => _favoriteIds;

  bool isFavorite(String id) => _favoriteIds.contains(id);

  int get count => _favoriteIds.length;

  // ─────────────────────────────────────────────
  // LOAD FAVORITES (LOCAL STORAGE)
  // ─────────────────────────────────────────────
  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('favorites') ?? [];
    _favoriteIds = list.toSet();
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // SAVE FAVORITES
  // ─────────────────────────────────────────────
  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', _favoriteIds.toList());
  }

  // ─────────────────────────────────────────────
  // TOGGLE FAVORITE
  // ─────────────────────────────────────────────
  Future<void> toggleFavorite(String id) async {
    if (_favoriteIds.contains(id)) {
      _favoriteIds.remove(id);
    } else {
      _favoriteIds.add(id);
    }

    await _saveToStorage();
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // REMOVE FAVORITE
  // ─────────────────────────────────────────────
  Future<void> removeFavorite(String id) async {
    _favoriteIds.remove(id);
    await _saveToStorage();
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // ADD FAVORITE
  // ─────────────────────────────────────────────
  Future<void> addFavorite(String id) async {
    _favoriteIds.add(id);
    await _saveToStorage();
    notifyListeners();
  }
}