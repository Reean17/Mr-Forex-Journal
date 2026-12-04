import 'package:cloud_firestore/cloud_firestore.dart';

/// Entri psychology journal.
class JournalEntry {
  final int? id;
  final String? firestoreId;
  final DateTime date;
  final String title;
  final String content;
  final String? mood;
  final int discipline; // 1 - 5
  final String? lessons;
  final DateTime createdAt;

  JournalEntry({
    this.id,
    this.firestoreId,
    required this.date,
    required this.title,
    required this.content,
    this.mood,
    this.discipline = 3,
    this.lessons,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  JournalEntry copyWith({
    int? id,
    String? firestoreId,
    DateTime? date,
    String? title,
    String? content,
    String? mood,
    int? discipline,
    String? lessons,
    DateTime? createdAt,
  }) {
    return JournalEntry(
      firestoreId: firestoreId ?? this.firestoreId,
      id: id ?? this.id,
      date: date ?? this.date,
      title: title ?? this.title,
      content: content ?? this.content,
      mood: mood ?? this.mood,
      discipline: discipline ?? this.discipline,
      lessons: lessons ?? this.lessons,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Mengubah entri jurnal menjadi format Firestore.
  Map<String, dynamic> toFirestore() {
    return {
      'date': Timestamp.fromDate(date),
      'title': title,
      'content': content,
      'mood': mood,
      'discipline': discipline,
      'lessons': lessons,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Membaca dokumen jurnal dari Firestore.
  factory JournalEntry.fromFirestore(
    String documentId,
    Map<String, dynamic> data,
  ) {
    DateTime readDate(Object? value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }
      return DateTime.now();
    }

    return JournalEntry(
      firestoreId: documentId,
      date: readDate(data['date']),
      title: data['title'] as String? ?? '',
      content: data['content'] as String? ?? '',
      mood: data['mood'] as String?,
      discipline: (data['discipline'] as num?)?.toInt() ?? 3,
      lessons: data['lessons'] as String?,
      createdAt: readDate(data['createdAt']),
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'date': date.toIso8601String(),
        'title': title,
        'content': content,
        'mood': mood,
        'discipline': discipline,
        'lessons': lessons,
        'createdAt': createdAt.toIso8601String(),
      };

  factory JournalEntry.fromMap(Map<String, Object?> map) {
    return JournalEntry(
      id: map['id'] as int?,
      date: DateTime.tryParse((map['date'] as String?) ?? '') ?? DateTime.now(),
      title: (map['title'] as String?) ?? '',
      content: (map['content'] as String?) ?? '',
      mood: map['mood'] as String?,
      discipline: (map['discipline'] as num?)?.toInt() ?? 3,
      lessons: map['lessons'] as String?,
      createdAt: DateTime.tryParse((map['createdAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
