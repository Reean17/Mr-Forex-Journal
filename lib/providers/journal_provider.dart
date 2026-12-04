import 'package:flutter/foundation.dart';

import '../data/models/journal_entry.dart';
import '../data/repositories/firestore_journal_repository.dart';

/// Sumber data untuk psychology journal berbasis Firestore.
class JournalProvider extends ChangeNotifier {
  final FirestoreJournalRepository _repo = FirestoreJournalRepository();

  List<JournalEntry> _entries = [];
  bool _loading = true;

  List<JournalEntry> get entries => _entries;
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();

    try {
      _entries = await _repo.getAll();
      _sort();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> save(JournalEntry entry) async {
    if (entry.firestoreId == null || entry.firestoreId!.isEmpty) {
      final firestoreId = await _repo.insert(entry);

      _entries.insert(
        0,
        entry.copyWith(firestoreId: firestoreId),
      );
    } else {
      await _repo.update(entry);

      final index = _entries.indexWhere(
        (e) => e.firestoreId == entry.firestoreId,
      );

      if (index != -1) {
        _entries[index] = entry;
      }
    }

    _sort();
    notifyListeners();
  }

  Future<void> remove(String firestoreId) async {
    await _repo.delete(firestoreId);

    _entries.removeWhere(
      (e) => e.firestoreId == firestoreId,
    );

    notifyListeners();
  }

  void _sort() {
    _entries.sort(
      (a, b) => b.date.compareTo(a.date),
    );
  }
}
