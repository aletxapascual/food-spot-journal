import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/category.dart';
import '../models/food_spot.dart';
import '../models/visit.dart';

/// Singleton that owns the single SQLite connection of the app.
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  static const List<String> _defaultCategories = [
    'Tacos', 'Seafood', 'Snacks', 'Desserts', 'Drinks', 'Other',
  ];

  /// Returns the open database, opening it on first use.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('food_spots.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE food_spots (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        review TEXT NOT NULL,
        image_path TEXT,
        latitude REAL,
        longitude REAL,
        created_at TEXT NOT NULL
      )
    ''');
    await _upgradeDB(db, 1, version);
  }

  /// Version 2 adds categories, visits and the link to the web service.
  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE categories (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL UNIQUE
        )
      ''');
      await db.execute('''
        CREATE TABLE visits (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          spot_id INTEGER NOT NULL,
          visit_date TEXT NOT NULL,
          price REAL NOT NULL,
          would_return INTEGER NOT NULL,
          FOREIGN KEY (spot_id) REFERENCES food_spots (id)
        )
      ''');
      await db.execute('ALTER TABLE food_spots ADD COLUMN category_id INTEGER REFERENCES categories (id)');
      await db.execute('ALTER TABLE food_spots ADD COLUMN remote_id INTEGER');
      final batch = db.batch();
      for (final name in _defaultCategories) {
        batch.insert('categories', {'name': name});
      }
      await batch.commit(noResult: true);
    }
  }

  /// Returns every category, ordered by id.
  Future<List<Category>> getCategories() async {
    final db = await instance.database;
    final rows = await db.query('categories', orderBy: 'id');
    return rows.map((row) => Category.fromMap(row)).toList();
  }

  /// Saves a category created by the user and returns its id.
  /// Throws an Exception if a category with that name already exists.
  Future<int> insertCategory(String name) async {
    final db = await instance.database;
    final existing = await db.query('categories', where: 'LOWER(name) = LOWER(?)', whereArgs: [name]);
    if (existing.isNotEmpty) {
      throw Exception('The category "$name" already exists.');
    }
    return await db.insert('categories', {'name': name});
  }

  /// Saves a new spot and its first visit in one transaction. Returns the spot id.
  Future<int> insertSpotWithVisit(FoodSpot spot, Visit firstVisit) async {
    final db = await instance.database;
    return await db.transaction((txn) async {
      final spotId = await txn.insert('food_spots', spot.toMap());
      final visit = firstVisit.toMap()..['spot_id'] = spotId;
      await txn.insert('visits', visit);
      return spotId;
    });
  }

  /// Returns all food spots with their category name, newest first.
  Future<List<FoodSpot>> getSpots() async {
    final db = await instance.database;
    final rows = await db.rawQuery('''
      SELECT s.*, c.name AS category_name
      FROM food_spots s
      LEFT JOIN categories c ON c.id = s.category_id
      ORDER BY s.id DESC
    ''');
    return rows.map((row) => FoodSpot.fromMap(row)).toList();
  }

  /// Returns the visits of one spot, newest first.
  Future<List<Visit>> getVisits(int spotId) async {
    final db = await instance.database;
    final rows = await db.query('visits', where: 'spot_id = ?', whereArgs: [spotId], orderBy: 'visit_date DESC');
    return rows.map((row) => Visit.fromMap(row)).toList();
  }

  /// Saves a new visit for an existing spot.
  Future<int> insertVisit(Visit visit) async {
    final db = await instance.database;
    return await db.insert('visits', visit.toMap());
  }

  /// Stores the id the web service gave to a spot after uploading it.
  Future<void> setRemoteId(int spotId, int remoteId) async {
    final db = await instance.database;
    await db.update('food_spots', {'remote_id': remoteId}, where: 'id = ?', whereArgs: [spotId]);
  }
}
