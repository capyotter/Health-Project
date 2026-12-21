import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'data_classes.dart';

class DataBaseHelper {
  static final DataBaseHelper instance = DataBaseHelper();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'food_diary.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE food_diary (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        imagePath TEXT,
        foodName TEXT,
        calories REAL,
        entryDateTime TEXT,
        comment TEXT
      )
    ''');
  }

  Future<void> insertFoodEntry(FoodDiaryEntry entry) async {
    final db = await database;
    await db.insert(
      'food_diary', // Corrected table name
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<FoodDiaryEntry>> getAllFoodEntries() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('food_diary');
    return List.generate(maps.length, (i) {
      return FoodDiaryEntry.fromMap(maps[i]);
    });
  }

  Future<int> updateFoodEntry(int id, FoodDiaryEntry entry) async {
    final db = await database;
    return await db.update(
      'food_diary',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteFoodEntry(int id) async {
    final db = await database;
    return await db.delete(
      'food_diary',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
