
import 'package:flutter/foundation.dart';

import '../data/models/trade.dart';
import '../data/repositories/firestore_trade_repository.dart';

/// Sumber data transaksi menggunakan Cloud Firestore.
class TradeProvider extends ChangeNotifier {
  final FirestoreTradeRepository _repo = FirestoreTradeRepository();

  List<Trade> _trades = [];
  bool _loading = true;

  List<Trade> get trades => _trades;
  bool get loading => _loading;

  List<Trade> get openTrades =>
      _trades.where((t) => t.isOpen).toList(growable: false);

  List<Trade> get closedTrades =>
      _trades.where((t) => !t.isOpen).toList(growable: false);

  /// Memuat transaksi dari Firestore.
  Future<void> load() async {
    _loading = true;
    notifyListeners();

    try {
      _trades = await _repo.getAll();
      _sort();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Menambahkan atau memperbarui transaksi.
  Future<void> save(Trade trade) async {
    if (trade.firestoreId == null || trade.firestoreId!.isEmpty) {
      final firestoreId = await _repo.insert(trade);

      _trades.add(
        trade.copyWith(firestoreId: firestoreId),
      );
    } else {
      await _repo.update(trade);

      final index = _trades.indexWhere(
        (t) => t.firestoreId == trade.firestoreId,
      );

      if (index != -1) {
        _trades[index] = trade;
      }
    }

    _sort();
    notifyListeners();
  }

  /// Menghapus transaksi berdasarkan ID dokumen Firestore.
  Future<void> remove(String firestoreId) async {
    await _repo.delete(firestoreId);

    _trades.removeWhere(
      (t) => t.firestoreId == firestoreId,
    );

    notifyListeners();
  }

  /// Mengimpor beberapa transaksi ke Firestore.
  Future<int> importMany(List<Trade> trades) async {
    await _repo.insertMany(trades);
    await load();

    return trades.length;
  }

  /// Menghapus seluruh transaksi akun aktif.
  Future<void> clearAll() async {
    await _repo.deleteAll();

    _trades = [];
    notifyListeners();
  }

  void _sort() {
    _trades.sort(
      (a, b) => b.entryTime.compareTo(a.entryTime),
    );
  }

  /// Trade pada tanggal tertentu.
  List<Trade> tradesOn(DateTime day) {
    return _trades.where((t) {
      final d = t.exitTime ?? t.entryTime;

      return d.year == day.year &&
          d.month == day.month &&
          d.day == day.day;
    }).toList(growable: false);
  }

  /// Semua simbol unik yang pernah ditradingkan.
  List<String> get symbols {
    final set = _trades.map((t) => t.symbol).toSet().toList()
      ..sort();

    return set;
  }
}
