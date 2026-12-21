import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'profiledata_class.dart';

class DataBaseHelper {
  static final DataBaseHelper instance = DataBaseHelper();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'profile.db'); // Change the database name
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE profile (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        gender TEXT,
        age INTEGER,
        height REAL,
        weight REAL
      )
    ''');
  }

  Future<void> insertProfileEntry(ProfileEntry entry) async {
    final db = await database;
    await db.insert(
      'profile',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ProfileEntry>> getAllProfileEntries() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('profile');
    return List.generate(maps.length, (i) {
      return ProfileEntry.fromMap(maps[i]);
    });
  }

  Future<int> updateProfileEntry(int id, ProfileEntry entry) async {
    final db = await database;
    return await db.update(
      'profile',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [id],
      // Exclude the 'id' column from the update
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> deleteProfileEntry(int id) async {
    final db = await database;
    return await db.delete(
      'profile',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
