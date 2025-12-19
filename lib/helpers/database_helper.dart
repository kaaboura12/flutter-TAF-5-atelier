import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gstore_esprit.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.transaction((Transaction txn) async {
          await txn.execute(
            "CREATE TABLE users (_id TEXT PRIMARY KEY, username TEXT, address TEXT, wallet INTEGER)"
          );
          await txn.execute(
            "CREATE TABLE basket (_id TEXT PRIMARY KEY, title TEXT, description TEXT, image TEXT, price INTEGER, quantity INTEGER)"
          );
          await txn.execute(
            "CREATE TABLE library (_id TEXT PRIMARY KEY, title TEXT, description TEXT, image TEXT, price INTEGER, quantity INTEGER)"
          );
        });
      },
    );
  }

  // Méthodes pour le panier (basket)
  Future<int> insertBasketItem(Map<String, dynamic> item) async {
    final db = await database;
    return await db.insert('basket', item, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getAllBasketItems() async {
    final db = await database;
    return await db.query('basket');
  }

  Future<int> deleteBasketItem(String id) async {
    final db = await database;
    return await db.delete('basket', where: '_id = ?', whereArgs: [id]);
  }

  Future<int> clearBasket() async {
    final db = await database;
    return await db.delete('basket');
  }

  // Méthodes pour la bibliothèque (library)
  Future<int> insertLibraryItem(Map<String, dynamic> item) async {
    final db = await database;
    return await db.insert('library', item, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getAllLibraryItems() async {
    final db = await database;
    return await db.query('library');
  }

  Future<int> deleteLibraryItem(String id) async {
    final db = await database;
    return await db.delete('library', where: '_id = ?', whereArgs: [id]);
  }

  // Méthodes pour les utilisateurs
  Future<int> insertUser(Map<String, dynamic> user) async {
    final db = await database;
    return await db.insert('users', user, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;
    return await db.query('users');
  }

  Future<Map<String, dynamic>?> getUserById(String userId) async {
    final db = await database;
    List<Map<String, dynamic>> results = await db.query(
      'users',
      where: '_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (results.isNotEmpty) {
      return results.first;
    }
    return null;
  }

  Future<Map<String, dynamic>?> getUserByUsername(String username) async {
    final db = await database;
    List<Map<String, dynamic>> results = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
      limit: 1,
    );
    if (results.isNotEmpty) {
      return results.first;
    }
    return null;
  }

  Future<int> deleteUser(String userId) async {
    final db = await database;
    return await db.delete('users', where: '_id = ?', whereArgs: [userId]);
  }

  Future<int> clearAllUserData(String userId) async {
    final db = await database;
    // Nettoyer le panier et la bibliothèque de l'utilisateur
    // Note: Pour une vraie application, il faudrait lier basket et library à userId
    await db.delete('basket');
    await db.delete('library');
    return await db.delete('users', where: '_id = ?', whereArgs: [userId]);
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

