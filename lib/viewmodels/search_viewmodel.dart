import 'package:flutter/material.dart';
import '../data/models/country_model.dart';
import '../data/repositories/country_repository.dart';

class SearchViewModel extends ChangeNotifier {
  final _repo = CountryRepository();

  List<Country> _results = [];
  List<Country> get results => _results;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _query = '';
  String get query => _query;

  Future<void> search(String query) async {
    _query = query;
    if (query.trim().isEmpty) {
      _results = [];
      notifyListeners();
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      _results = await _repo.search(query);
    } catch (_) {
      _results = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _results = [];
    _query   = '';
    notifyListeners();
  }
}