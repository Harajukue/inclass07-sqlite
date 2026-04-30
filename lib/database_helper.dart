// In-Class Activity #07 — Flutter SQLite (Local Storage Part 1)
// CSC 4360 — Mobile App Development — Spring 2026
// Luci Liu

import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import 'dart:io';

class DatabaseHelper {
  // Singleton: only one instance ever exists
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static const String _tableName = 'my_table';
  static const String _columnId = '_id';
  static const String _columnName = 'name';
  static const String _columnAge = 'age';

  Database? _database;

  // Lazy-init: open DB on first access, reuse after
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory docsDir = await getApplicationDocumentsDirectory();
    String path = join(docsDir.path, 'flutter_database.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        $_columnId   INTEGER PRIMARY KEY AUTOINCREMENT,
        $_columnName TEXT    NOT NULL,
        $_columnAge  INTEGER NOT NULL
      )
    ''');
  }

  // ── CRUD ────────────────────────────────────────────────────

  Future<int> insert(Map<String, dynamic> row) async {
    Database db = await database;
    int id = await db.insert(_tableName, row);
    debugLog('INSERT → row id: $id');
    return id;
  }

  Future<List<Map<String, dynamic>>> queryAll() async {
    Database db = await database;
    List<Map<String, dynamic>> rows = await db.query(_tableName);
    for (var row in rows) {
      debugLog('QUERY → $row');
    }
    return rows;
  }

  // Part 2: query a single record by ID
  Future<Map<String, dynamic>?> queryById(int id) async {
    Database db = await database;
    List<Map<String, dynamic>> results = await db.query(
      _tableName,
      where: '$_columnId = ?',
      whereArgs: [id],
    );
    if (results.isNotEmpty) {
      debugLog('QUERY BY ID → ${results.first}');
      return results.first;
    }
    debugLog('QUERY BY ID → no record found for id=$id');
    return null;
  }

  Future<int> update(Map<String, dynamic> row) async {
    Database db = await database;
    int id = row[_columnId] as int;
    int count = await db.update(
      _tableName,
      row,
      where: '$_columnId = ?',
      whereArgs: [id],
    );
    debugLog('UPDATE → $count row(s) affected');
    return count;
  }

  Future<int> delete(int id) async {
    Database db = await database;
    int count = await db.delete(
      _tableName,
      where: '$_columnId = ?',
      whereArgs: [id],
    );
    debugLog('DELETE → $count row(s) removed (id=$id)');
    return count;
  }

  // Part 2: clear entire table
  Future<int> deleteAll() async {
    Database db = await database;
    int count = await db.delete(_tableName);
    debugLog('DELETE ALL → $count row(s) removed');
    return count;
  }

  void debugLog(String msg) {
    // ignore: avoid_print
    print('[DB] $msg');
  }
}
