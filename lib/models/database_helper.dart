import 'package:gozila_user/models/menu_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  factory DatabaseHelper() => instance;

  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    return _database ??= await _initDatabase();
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'gozila_project.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE menus (
            id INTEGER PRIMARY KEY,
            name TEXT,
            description TEXT,
            price INTEGER,
            image TEXT
          );
        ''');
      },
    );
  }

  Future<MenuModel?> getMenuById(int id) async {
    final db = await database;
    final maps = await db.query('menus', where: 'id = ?', whereArgs: [id]);

    if (maps.isNotEmpty) {
      return MenuModel.fromMap(maps.first);
    }
    return null;
  }
}
