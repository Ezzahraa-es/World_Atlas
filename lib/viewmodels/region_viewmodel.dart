import 'package:flutter/material.dart';
import '../data/models/country_model.dart';
import '../data/repositories/country_repository.dart';

class RegionViewModel extends ChangeNotifier {
  final _repo = CountryRepository();

  static const regions = ['Africa', 'Americas', 'Asia', 'Europe', 'Oceania'];

  List<Country> _countries = [];
  List<Country> get countries => _countries;

  String _selected = 'Africa';
  String get selected => _selected;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> selectRegion(String region) async {
    _selected  = region;
    _isLoading = true;
    notifyListeners();
    try {
      _countries = await _repo.byRegion(region);
    } catch (_) {
      _countries = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}