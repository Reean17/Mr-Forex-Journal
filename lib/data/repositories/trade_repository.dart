import 'package:sqflite/sqflite.dart';

import '../database_helper.dart';
import '../models/trade.dart';

/// Akses data trade ke database lokal.
class TradeRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  Future<List<Trade>> getAll() async {
    final db = await _db;
    final rows = await db.query('trades', orderBy: 'entryTime DESC');
    return rows.map(Trade.fromMap).toList();
  }

  Future<Trade?> getById(int id) async {
    final db = await _db;
    final rows = await db.query('trades', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return Trade.fromMap(rows.first);
  }

  Future<int> insert(Trade trade) async {
    final db = await _db;
    final map = trade.toMap()..remove('id');
    return db.insert('trades', map);
  }

  Future<void> insertMany(List<Trade> trades) async {
    final db = await _db;
    final batch = db.batch();
    for (final t in trades) {
      batch.insert('trades', t.toMap()..remove('id'));
    }
    await batch.commit(noResult: true);
  }

  Future<void> update(Trade trade) async {
    final db = await _db;
    await db.update(
      'trades',
      trade.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [trade.id],
    );
  }

  Future<void> delete(int id) async {
    final db = await _db;
    await db.delete('trades', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAll() async {
    final db = await _db;
    await db.delete('trades');
  }

  Future<int> count() async {
    final db = await _db;
    final result = await db.rawQuery('SELECT COUNT(*) AS c FROM trades');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
