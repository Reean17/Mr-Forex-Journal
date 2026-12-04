import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/journal_entry.dart';

/// Repository psychology journal menggunakan Cloud Firestore.
class FirestoreJournalRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Koleksi jurnal milik pengguna yang sedang login.
  CollectionReference<Map<String, dynamic>> get _collection {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('Pengguna belum login.');
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('journal_entries');
  }

  /// Mengambil seluruh catatan jurnal.
  Future<List<JournalEntry>> getAll() async {
    final snapshot = await _collection.orderBy('date', descending: true).get();

    return snapshot.docs
        .map(
          (doc) => JournalEntry.fromFirestore(
            doc.id,
            doc.data(),
          ),
        )
        .toList();
  }

  /// Mengambil jurnal berdasarkan ID dokumen.
  Future<JournalEntry?> getById(String firestoreId) async {
    final doc = await _collection.doc(firestoreId).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return JournalEntry.fromFirestore(
      doc.id,
      doc.data()!,
    );
  }

  /// Menambahkan jurnal baru.
  Future<String> insert(JournalEntry entry) async {
    final doc = await _collection.add(entry.toFirestore());
    return doc.id;
  }

  /// Memperbarui jurnal.
  Future<void> update(JournalEntry entry) async {
    final id = entry.firestoreId;

    if (id == null || id.isEmpty) {
      throw ArgumentError('ID dokumen Firestore tidak ditemukan.');
    }

    await _collection.doc(id).update(entry.toFirestore());
  }

  /// Menghapus satu catatan jurnal.
  Future<void> delete(String firestoreId) async {
    await _collection.doc(firestoreId).delete();
  }

  /// Menghapus seluruh jurnal pengguna aktif.
  Future<void> deleteAll() async {
    const batchLimit = 450;

    while (true) {
      final snapshot = await _collection.limit(batchLimit).get();

      if (snapshot.docs.isEmpty) break;

      final batch = _firestore.batch();

      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    }
  }

  /// Menghitung jumlah catatan jurnal.
  Future<int> count() async {
    final snapshot = await _collection.count().get();
    return snapshot.count ?? 0;
  }
}
