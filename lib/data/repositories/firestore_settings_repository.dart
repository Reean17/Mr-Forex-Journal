import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/constants.dart';

/// Penyimpanan pengaturan pengguna menggunakan Firestore.
class FirestoreSettingsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Dokumen pengaturan khusus untuk setiap pengguna.
  DocumentReference<Map<String, dynamic>> get _document {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError(
        'Pengguna belum login. Tidak dapat mengakses pengaturan.',
      );
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('settings')
        .doc('preferences');
  }

  /// Mengambil seluruh pengaturan.
  Future<Map<String, String>> getAll() async {
    final snapshot = await _document.get();
    final data = snapshot.data();

    if (data == null) return {};

    return data.map(
      (key, value) => MapEntry(key, value.toString()),
    );
  }

  /// Mengambil satu pengaturan berdasarkan key.
  Future<String?> get(String key) async {
    final snapshot = await _document.get();
    final data = snapshot.data();

    if (data == null || !data.containsKey(key)) {
      return null;
    }

    return data[key]?.toString();
  }

  /// Menyimpan atau memperbarui satu pengaturan.
  Future<void> set(String key, String value) async {
    await _document.set(
      {key: value},
      SetOptions(merge: true),
    );
  }

  // ---- Helper terketik ----

  Future<double> getDouble(String key, double fallback) async {
    final value = await get(key);

    if (value == null) return fallback;

    return double.tryParse(value) ?? fallback;
  }

  Future<void> setDouble(String key, double value) {
    return set(key, value.toString());
  }

  Future<String> getString(String key, String fallback) async {
    return (await get(key)) ?? fallback;
  }

  // ---- Konstanta kunci pengaturan ----

  static const kAccountBalance = 'account_balance';
  static const kCurrency = 'currency';
  static const kContractSize = 'contract_size';
  static const kRiskPercent = 'risk_percent';
  static const kThemeMode = 'theme_mode';

  double get defaultBalance => kDefaultAccountBalance;
}
