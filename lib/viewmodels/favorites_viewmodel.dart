import 'package:flutter/material.dart';
import '../data/models/country_model.dart';
import '../data/repositories/country_repository.dart';

class FavoritesViewModel extends ChangeNotifier {
  final _repo = CountryRepository();

  List<Country> _favorites = [];
  List<Country> get favorites => _favorites;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadFavorites() async {
    _isLoading = true;
    notifyListeners();
    _favorites = await _repo.getFavorites();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> remove(String cca3) async {
    await _repo.toggleFavorite(cca3, false);
    _favorites.removeWhere((c) => c.cca3 == cca3);
    notifyListeners();
  }
}