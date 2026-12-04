import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/database_helper.dart';

/// Backup & restore database lokal (file .db).
class BackupService {
  static const String _backupDirName = 'forex_journal_backups';

  /// Menyalin database ke direktori backup internal.
  /// Mengembalikan path file backup.
  static Future<String> createBackup() async {
    final src = File(await DatabaseHelper.instance.dbPath());
    if (!await src.exists()) {
      throw Exception('Database belum tersedia.');
    }
    final dir = await getApplicationDocumentsDirectory();
    final backupDir = Directory(p.join(dir.path, _backupDirName));
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }
    final stamp = _timestamp();
    final target = p.join(backupDir.path, 'forex_journal_$stamp.db');
    await src.copy(target);
    return target;
  }

  /// Membuat file backup di [targetPath] (dipilih pengguna).
  static Future<void> exportTo(String targetPath) async {
    final src = File(await DatabaseHelper.instance.dbPath());
    if (!await src.exists()) {
      throw Exception('Database belum tersedia.');
    }
    await src.copy(targetPath);
  }

  /// Mengembalikan daftar file backup internal (terbaru dulu).
  static Future<List<FileSystemEntity>> listBackups() async {
    final dir = await getApplicationDocumentsDirectory();
    final backupDir = Directory(p.join(dir.path, _backupDirName));
    if (!await backupDir.exists()) return [];
    final files = await backupDir.list().toList();
    return files.whereType<File>().toList()
      ..sort((a, b) => b.path.compareTo(a.path));
  }

  /// Memulihkan database dari file [sourcePath].
  static Future<void> restoreFrom(String sourcePath) async {
    final src = File(sourcePath);
    if (!await src.exists()) {
      throw Exception('File backup tidak ditemukan.');
    }
    await DatabaseHelper.instance.close();
    final dest = File(await DatabaseHelper.instance.dbPath());
    await src.copy(dest.path);
    await DatabaseHelper.instance.reopen();
  }

  static String _timestamp() {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${now.year}${two(now.month)}${two(now.day)}_'
        '${two(now.hour)}${two(now.minute)}${two(now.second)}';
  }
}
