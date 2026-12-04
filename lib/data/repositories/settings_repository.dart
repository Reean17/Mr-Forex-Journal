import 'package:sqflite/sqflite.dart';

import '../../core/constants.dart';
import '../database_helper.dart';

/// Penyimpanan pengaturan aplikasi (key-value) di tabel settings.
class SettingsRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  Future<Map<String, String>> getAll() async {
    final db = await _db;
    final rows = await db.query('settings');
    return {
      for (final row in rows)
        (row['key'] as String): (row['value'] as String? ?? ''),
    };
  }

  Future<String?> get(String key) async {
    final db = await _db;
    final rows = await db.query('settings',
        where: 'key = ?', whereArgs: [key], limit: 1);
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  Future<void> set(String key, String value) async {
    final db = await _db;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---- Helper terketik ----

  Future<double> getDouble(String key, double fallback) async {
    final v = await get(key);
    if (v == null) return fallback;
    return double.tryParse(v) ?? fallback;
  }

  Future<void> setDouble(String key, double value) =>
      set(key, value.toString());

  Future<String> getString(String key, String fallback) async =>
      (await get(key)) ?? fallback;

  // Konstanta kunci pengaturan.
  static const kAccountBalance = 'account_balance';
  static const kCurrency = 'currency';
  static const kContractSize = 'contract_size';
  static const kRiskPercent = 'risk_percent';
  static const kThemeMode = 'theme_mode';

  double get defaultBalance => kDefaultAccountBalance;
}
