import 'package:flutter/material.dart';
import '../data/models/country_model.dart';
import '../data/repositories/country_repository.dart';

class HomeViewModel extends ChangeNotifier {
  final _repo = CountryRepository();

  List<Country> _countries = [];
  List<Country> get countries => _countries;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isOffline = false;
  bool get isOffline => _isOffline;

  String? _error;
  String? get error => _error;

  Future<void> loadCountries() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _repo.getAllCountries();
      _countries = result.countries;
      _isOffline = result.isOffline;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}