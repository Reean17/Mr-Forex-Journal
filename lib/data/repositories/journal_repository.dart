import 'package:sqflite/sqflite.dart';

import '../database_helper.dart';
import '../models/journal_entry.dart';

/// Akses data psychology journal ke database lokal.
class JournalRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  Future<List<JournalEntry>> getAll() async {
    final db = await _db;
    final rows = await db.query('journal_entries', orderBy: 'date DESC');
    return rows.map(JournalEntry.fromMap).toList();
  }

  Future<JournalEntry?> getById(int id) async {
    final db = await _db;
    final rows = await db.query('journal_entries',
        where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return JournalEntry.fromMap(rows.first);
  }

  Future<int> insert(JournalEntry entry) async {
    final db = await _db;
    return db.insert('journal_entries', entry.toMap()..remove('id'));
  }

  Future<void> update(JournalEntry entry) async {
    final db = await _db;
    await db.update(
      'journal_entries',
      entry.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  Future<void> delete(int id) async {
    final db = await _db;
    await db.delete('journal_entries', where: 'id = ?', whereArgs: [id]);
  }
}
