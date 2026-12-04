import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/trade.dart';

/// Repository transaksi trading menggunakan Cloud Firestore.
class FirestoreTradeRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Mengambil koleksi transaksi milik pengguna yang sedang login.
  CollectionReference<Map<String, dynamic>> get _collection {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('Pengguna belum login.');
    }

    return _firestore.collection('users').doc(user.uid).collection('trades');
  }

  /// Mengambil seluruh transaksi.
  Future<List<Trade>> getAll() async {
    final snapshot =
        await _collection.orderBy('entryTime', descending: true).get();

    return snapshot.docs
        .map((doc) => Trade.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  /// Mengambil transaksi berdasarkan ID dokumen Firestore.
  Future<Trade?> getById(String firestoreId) async {
    final doc = await _collection.doc(firestoreId).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return Trade.fromFirestore(doc.id, doc.data()!);
  }

  /// Menambahkan transaksi baru.
  Future<String> insert(Trade trade) async {
    final doc = await _collection.add(trade.toFirestore());
    return doc.id;
  }

  /// Menambahkan beberapa transaksi sekaligus.
  Future<void> insertMany(List<Trade> trades) async {
    const batchLimit = 450;

    for (var i = 0; i < trades.length; i += batchLimit) {
      final batch = _firestore.batch();
      final chunk = trades.skip(i).take(batchLimit);

      for (final trade in chunk) {
        final doc = _collection.doc();
        batch.set(doc, trade.toFirestore());
      }

      await batch.commit();
    }
  }

  /// Memperbarui transaksi.
  Future<void> update(Trade trade) async {
    final id = trade.firestoreId;

    if (id == null || id.isEmpty) {
      throw ArgumentError('ID dokumen Firestore tidak ditemukan.');
    }

    await _collection.doc(id).update(trade.toFirestore());
  }

  /// Menghapus satu transaksi.
  Future<void> delete(String firestoreId) async {
    await _collection.doc(firestoreId).delete();
  }

  /// Menghapus seluruh transaksi milik pengguna aktif.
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

  /// Menghitung jumlah transaksi.
  Future<int> count() async {
    final snapshot = await _collection.count().get();
    return snapshot.count ?? 0;
  }
}
