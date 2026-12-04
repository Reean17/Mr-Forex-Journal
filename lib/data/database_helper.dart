import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Pengelola koneksi database lokal (SQLite).
///
/// Android/iOS memakai sqflite bawaan, desktop (Windows/Linux/macOS)
/// memakai sqflite_common_ffi (diinisialisasi di main.dart).
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _dbName = 'forex_journal.db';
  static const int _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<String> dbPath() async {
    if (Platform.isAndroid || Platform.isIOS) {
      final dir = await getDatabasesPath();
      return p.join(dir, _dbName);
    }
    final dir = await getApplicationDocumentsDirectory();
    return p.join(dir.path, _dbName);
  }

  Future<Database> _open() async {
    final path = await dbPath();
    return databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _dbVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE trades (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        symbol TEXT NOT NULL,
        direction TEXT NOT NULL,
        entryPrice REAL NOT NULL,
        exitPrice REAL,
        stopLoss REAL,
        takeProfit REAL,
        lotSize REAL NOT NULL DEFAULT 0.01,
        contractSize REAL NOT NULL DEFAULT 100000,
        entryTime TEXT NOT NULL,
        exitTime TEXT,
        commission REAL NOT NULL DEFAULT 0,
        swap REAL NOT NULL DEFAULT 0,
        strategy TEXT,
        emotion TEXT,
        notes TEXT,
        screenshotBefore TEXT,
        screenshotAfter TEXT,
        tags TEXT,
        status TEXT NOT NULL DEFAULT 'open',
        pnl REAL NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE journal_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        mood TEXT,
        discipline INTEGER NOT NULL DEFAULT 3,
        lessons TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Migrasi versi berikutnya ditambahkan di sini.
  }

  /// Menutup koneksi (dipakai saat restore database).
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  Future<void> reopen() async {
    await close();
    await database;
  }
}
