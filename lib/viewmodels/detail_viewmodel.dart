import 'package:flutter/material.dart';
import '../data/models/country_model.dart';
import '../data/repositories/country_repository.dart';

class DetailViewModel extends ChangeNotifier {
  final _repo = CountryRepository();

  Country? _country;
  Country? get country => _country;

  List<Country> _neighbors = [];
  List<Country> get neighbors => _neighbors;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> load(String cca3) async {
    _isLoading = true;
    notifyListeners();
    try {
      _country = await _repo.getDetail(cca3);
      if (_country != null && _country!.borders.isNotEmpty) {
        _neighbors = await _repo.getNeighbors(_country!.borders);
      }
    } catch (_) {} finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite() async {
    if (_country == null) return;
    _country!.isFavorite = !_country!.isFavorite;
    await _repo.toggleFavorite(_country!.cca3, _country!.isFavorite);
    notifyListeners();
  }
}