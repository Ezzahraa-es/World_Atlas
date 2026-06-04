import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/country_model.dart';
import '../../core/constants/api_constants.dart';

class ApiService {
  // ─── Tous les pays ────────────────────────
  Future<List<Country>> fetchAllCountries() async {
    final url = Uri.parse('${ApiConstants.all}?${ApiConstants.fields}');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      final countries = data.map((e) => Country.fromJson(e)).toList();
      countries.sort((a, b) => a.commonName.compareTo(b.commonName));
      return countries;
    }
    throw Exception('Erreur API: ${response.statusCode}');
  }

  // ─── Recherche par nom ────────────────────
  Future<List<Country>> searchByName(String name) async {
    final url = Uri.parse(
      '${ApiConstants.byName(name)}?${ApiConstants.fields}',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => Country.fromJson(e)).toList();
    }
    if (response.statusCode == 404) return [];
    throw Exception('Erreur recherche: ${response.statusCode}');
  }

  // ─── Par région ───────────────────────────
  Future<List<Country>> fetchByRegion(String region) async {
    final url = Uri.parse(
      '${ApiConstants.byRegion(region)}?${ApiConstants.fields}',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      final countries = data.map((e) => Country.fromJson(e)).toList();
      countries.sort((a, b) => a.commonName.compareTo(b.commonName));
      return countries;
    }
    throw Exception('Erreur région: ${response.statusCode}');
  }

  // ─── Par code alpha ───────────────────────
  Future<Country?> fetchByCode(String code) async {
    // ✅ Sans filtre ?fields= pour éviter les données manquantes
    final url = Uri.parse('${ApiConstants.baseUrl}/alpha/$code');
    debugPrint('fetchByCode URL: $url');
    final response = await http.get(url);
    debugPrint('fetchByCode status: ${response.statusCode}');

    if (response.statusCode == 200) {
      final dynamic data = json.decode(response.body);

      // l'API ymkn liha retourner lina liste ou un objet direct
      if (data is List && data.isNotEmpty) {
        debugPrint('fetchByCode: list response');
        return Country.fromJson(data[0] as Map<String, dynamic>);
      } else if (data is Map<String, dynamic>) {
        debugPrint('fetchByCode: object response');
        return Country.fromJson(data);
      }
    }
    debugPrint('fetchByCode: null returned for $code');
    return null;
  }

  // pays voisins (liste de codes) 
  Future<List<Country>> fetchNeighbors(List<String> codes) async {
    if (codes.isEmpty) return [];
    final url = Uri.parse(
      '${ApiConstants.byCodes(codes)}?${ApiConstants.fields}',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => Country.fromJson(e)).toList();
    }
    return [];
  }
}