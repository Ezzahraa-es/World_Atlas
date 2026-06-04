import 'dart:io';
import 'package:flutter/material.dart';
import '../models/country_model.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';

class CountryRepository {
  final ApiService      _api = ApiService();
  final DatabaseService _db  = DatabaseService();

  //nverifier la connexion internet
  Future<bool> hasInternet() async {
    try {
      final result = await InternetAddress.lookup('restcountries.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  // all countries
  Future<({List<Country> countries, bool isOffline})> getAllCountries() async {
    if (await hasInternet()) {
      try {
        final countries = await _api.fetchAllCountries();
        await _db.insertAllCountries(countries);
        // Restaurer les favoris depuis le cache
        final favs      = await _db.getFavorites();
        final favCodes  = favs.map((f) => f.cca3).toSet();
        for (final c in countries) {
          c.isFavorite = favCodes.contains(c.cca3);
        }
        return (countries: countries, isOffline: false);
      } catch (e) {
        debugPrint('getAllCountries error: $e');
        return _loadFromCache();
      }
    }
    return _loadFromCache();
  }

  Future<({List<Country> countries, bool isOffline})> _loadFromCache() async {
    final cached = await _db.getAllCountries();
    return (countries: cached, isOffline: true);
  }

  // search
  Future<List<Country>> search(String query) async {
    if (await hasInternet()) {
      try {
        return await _api.searchByName(query);
      } catch (e) {
        debugPrint('search error: $e');
        return _db.searchLocal(query);
      }
    }
    return _db.searchLocal(query);
  }

  // par région
  Future<List<Country>> byRegion(String region) async {
    if (await hasInternet()) {
      try {
        return await _api.fetchByRegion(region);
      } catch (e) {
        debugPrint('byRegion error: $e');
        return _db.getByRegion(region);
      }
    }
    return _db.getByRegion(region);
  }

  //details
  Future<Country?> getDetail(String cca3) async {
    debugPrint('getDetail called for: $cca3');

    if (await hasInternet()) {
      try {
        final country = await _api.fetchByCode(cca3);
        if (country != null) {
          await _db.insertCountry(country);
          country.isFavorite = await _db.isFavorite(cca3);
          debugPrint('getDetail: loaded from API → ${country.commonName}');
          return country;
        }
      } catch (e) {
        debugPrint('getDetail API error: $e');
      }
    }

    // fallback depuis le cache SQLite
    debugPrint('getDetail: fallback to cache for $cca3');
    final cached = await _db.getCountryByCode(cca3);
    debugPrint('getDetail cache result: ${cached?.commonName ?? "null"}');
    return cached;
  }

  // pays voisins
  Future<List<Country>> getNeighbors(List<String> codes) async {
    if (codes.isEmpty) return [];

    if (await hasInternet()) {
      try {
        final neighbors = await _api.fetchNeighbors(codes);
        if (neighbors.isNotEmpty) return neighbors;
      } catch (e) {
        debugPrint('getNeighbors error: $e');
      }
    }

    // Fallback cache
    final neighbors = <Country>[];
    for (final code in codes) {
      final c = await _db.getCountryByCode(code);
      if (c != null) neighbors.add(c);
    }
    return neighbors;
  }

  //favoris
  Future<List<Country>> getFavorites() => _db.getFavorites();

  Future<void> toggleFavorite(String cca3, bool value) =>
      _db.toggleFavorite(cca3, value);
}