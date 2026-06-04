import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/country_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  // ─── Init DB ──────────────────────────────
  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path   = join(dbPath, 'world_atlas.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    // Table cache (tous les pays)
    await db.execute('''
      CREATE TABLE countries (
        cca3         TEXT PRIMARY KEY,
        commonName   TEXT NOT NULL,
        officialName TEXT NOT NULL,
        capital      TEXT NOT NULL,
        region       TEXT NOT NULL,
        subregion    TEXT NOT NULL,
        population   INTEGER NOT NULL,
        area         REAL NOT NULL,
        flagUrl      TEXT NOT NULL,
        languages    TEXT NOT NULL,
        currencies   TEXT NOT NULL,
        borders      TEXT NOT NULL,
        timezones    TEXT NOT NULL,
        isFavorite   INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // ─── INSERT / UPDATE ──────────────────────
  Future<void> insertCountry(Country country) async {
    final db = await database;
    await db.insert(
      'countries',
      country.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertAllCountries(List<Country> countries) async {
    final db = await database;
    final batch = db.batch();
    for (final c in countries) {
      batch.insert(
        'countries',
        c.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  // ─── SELECT ───────────────────────────────
  Future<List<Country>> getAllCountries() async {
    final db   = await database;
    final maps = await db.query('countries', orderBy: 'commonName ASC');
    return maps.map(Country.fromMap).toList();
  }

  Future<List<Country>> getFavorites() async {
    final db   = await database;
    final maps = await db.query(
      'countries',
      where:     'isFavorite = ?',
      whereArgs: [1],
      orderBy:   'commonName ASC',
    );
    return maps.map(Country.fromMap).toList();
  }

  Future<Country?> getCountryByCode(String cca3) async {
    final db   = await database;
    final maps = await db.query(
      'countries',
      where:     'cca3 = ?',
      whereArgs: [cca3],
      limit:     1,
    );
    if (maps.isNotEmpty) return Country.fromMap(maps.first);
    return null;
  }

  Future<List<Country>> searchLocal(String query) async {
    final db   = await database;
    final maps = await db.query(
      'countries',
      where:     'commonName LIKE ? OR capital LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy:   'commonName ASC',
    );
    return maps.map(Country.fromMap).toList();
  }

  Future<List<Country>> getByRegion(String region) async {
    final db   = await database;
    final maps = await db.query(
      'countries',
      where:     'region = ?',
      whereArgs: [region],
      orderBy:   'commonName ASC',
    );
    return maps.map(Country.fromMap).toList();
  }

  // ─── UPDATE Favori ────────────────────────
  Future<void> toggleFavorite(String cca3, bool value) async {
    final db = await database;
    await db.update(
      'countries',
      {'isFavorite': value ? 1 : 0},
      where:     'cca3 = ?',
      whereArgs: [cca3],
    );
  }

  // extra: vérifier si un pays est favori
  Future<bool> isFavorite(String cca3) async {
    final db   = await database;
    final maps = await db.query(
      'countries',
      columns:   ['isFavorite'],
      where:     'cca3 = ?',
      whereArgs: [cca3],
      limit:     1,
    );
    if (maps.isEmpty) return false;
    return (maps.first['isFavorite'] as int) == 1;
  }

  Future<bool> hasCache() async {
    final db     = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM countries');
    return (result.first['count'] as int) > 0;
  }

  // delete les pays non favoris du cache 3la 9bl espace
  Future<void> clearCache() async {
    final db = await database;
    await db.delete('countries', where: 'isFavorite = ?', whereArgs: [0]);
  }
}