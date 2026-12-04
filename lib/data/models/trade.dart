import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';

/// Model satu posisi trading.
class Trade {
  final int? id;
  final String? firestoreId;
  final String symbol;
  final String direction; // BUY / SELL
  final double entryPrice;
  final double? exitPrice;
  final double? stopLoss;
  final double? takeProfit;
  final double lotSize;
  final double contractSize;
  final DateTime entryTime;
  final DateTime? exitTime;
  final double commission;
  final double swap;
  final String? strategy;
  final String? emotion;
  final String? notes;
  final String? screenshotBefore;
  final String? screenshotAfter;
  final String? tags;
  final String status; // open / closed
  final double pnl; // profit/loss bersih

  Trade({
    this.id,
    this.firestoreId,
    required this.symbol,
    required this.direction,
    required this.entryPrice,
    this.exitPrice,
    this.stopLoss,
    this.takeProfit,
    this.lotSize = 0.01,
    this.contractSize = kDefaultContractSize,
    required this.entryTime,
    this.exitTime,
    this.commission = 0,
    this.swap = 0,
    this.strategy,
    this.emotion,
    this.notes,
    this.screenshotBefore,
    this.screenshotAfter,
    this.tags,
    this.status = TradeStatus.open,
    this.pnl = 0,
  });

  bool get isOpen => status == TradeStatus.open || exitPrice == null;
  bool get isBuy => direction == TradeDirection.buy;
  bool get isWin => pnl > 0;

  /// Nilai risiko (jarak harga entry -> stop loss dikali ukuran posisi).
  double? get riskAmount {
    if (stopLoss == null) return null;
    return (entryPrice - stopLoss!).abs() * lotSize * contractSize;
  }

  /// Nilai potensi reward (entry -> take profit).
  double? get rewardAmount {
    if (takeProfit == null) return null;
    return (takeProfit! - entryPrice).abs() * lotSize * contractSize;
  }

  /// Rasio reward/risk.
  double? get riskReward {
    final r = riskAmount;
    final rw = rewardAmount;
    if (r == null || rw == null || r == 0) return null;
    return rw / r;
  }

  /// Hasil dalam kelipatan risiko (R multiple).
  double? get rMultiple {
    final r = riskAmount;
    if (r == null || r == 0) return null;
    return pnl / r;
  }

  /// Durasi posisi.
  Duration? get duration {
    if (exitTime == null) return null;
    return exitTime!.difference(entryTime);
  }

  /// Menghitung P/L bersih dari komponen trade.
  static double computePnl({
    required String direction,
    required double entryPrice,
    double? exitPrice,
    required double lotSize,
    required double contractSize,
    double commission = 0,
    double swap = 0,
  }) {
    if (exitPrice == null) return 0;
    final diff = direction == TradeDirection.buy
        ? (exitPrice - entryPrice)
        : (entryPrice - exitPrice);
    final gross = diff * lotSize * contractSize;
    return gross - commission - swap;
  }

  Trade copyWith({
    int? id,
    String? firestoreId,
    String? symbol,
    String? direction,
    double? entryPrice,
    double? exitPrice,
    double? stopLoss,
    double? takeProfit,
    double? lotSize,
    double? contractSize,
    DateTime? entryTime,
    DateTime? exitTime,
    double? commission,
    double? swap,
    String? strategy,
    String? emotion,
    String? notes,
    String? screenshotBefore,
    String? screenshotAfter,
    String? tags,
    String? status,
    double? pnl,
  }) {
    return Trade(
      firestoreId: firestoreId ?? this.firestoreId,
      id: id ?? this.id,
      symbol: symbol ?? this.symbol,
      direction: direction ?? this.direction,
      entryPrice: entryPrice ?? this.entryPrice,
      exitPrice: exitPrice ?? this.exitPrice,
      stopLoss: stopLoss ?? this.stopLoss,
      takeProfit: takeProfit ?? this.takeProfit,
      lotSize: lotSize ?? this.lotSize,
      contractSize: contractSize ?? this.contractSize,
      entryTime: entryTime ?? this.entryTime,
      exitTime: exitTime ?? this.exitTime,
      commission: commission ?? this.commission,
      swap: swap ?? this.swap,
      strategy: strategy ?? this.strategy,
      emotion: emotion ?? this.emotion,
      notes: notes ?? this.notes,
      screenshotBefore: screenshotBefore ?? this.screenshotBefore,
      screenshotAfter: screenshotAfter ?? this.screenshotAfter,
      tags: tags ?? this.tags,
      status: status ?? this.status,
      pnl: pnl ?? this.pnl,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'symbol': symbol,
      'direction': direction,
      'entryPrice': entryPrice,
      'exitPrice': exitPrice,
      'stopLoss': stopLoss,
      'takeProfit': takeProfit,
      'lotSize': lotSize,
      'contractSize': contractSize,
      'entryTime': entryTime.toIso8601String(),
      'exitTime': exitTime?.toIso8601String(),
      'commission': commission,
      'swap': swap,
      'strategy': strategy,
      'emotion': emotion,
      'notes': notes,
      'screenshotBefore': screenshotBefore,
      'screenshotAfter': screenshotAfter,
      'tags': tags,
      'status': status,
      'pnl': pnl,
    };
  }

  factory Trade.fromMap(Map<String, Object?> map) {
    return Trade(
      id: map['id'] as int?,
      symbol: (map['symbol'] as String?) ?? '',
      direction: (map['direction'] as String?) ?? TradeDirection.buy,
      entryPrice: _toDouble(map['entryPrice']),
      exitPrice: _toNullableDouble(map['exitPrice']),
      stopLoss: _toNullableDouble(map['stopLoss']),
      takeProfit: _toNullableDouble(map['takeProfit']),
      lotSize: _toDouble(map['lotSize']),
      contractSize:
          _toDouble(map['contractSize'], fallback: kDefaultContractSize),
      entryTime: DateTime.tryParse((map['entryTime'] as String?) ?? '') ??
          DateTime.now(),
      exitTime: DateTime.tryParse((map['exitTime'] as String?) ?? ''),
      commission: _toDouble(map['commission']),
      swap: _toDouble(map['swap']),
      strategy: map['strategy'] as String?,
      emotion: map['emotion'] as String?,
      notes: map['notes'] as String?,
      screenshotBefore: map['screenshotBefore'] as String?,
      screenshotAfter: map['screenshotAfter'] as String?,
      tags: map['tags'] as String?,
      status: (map['status'] as String?) ?? TradeStatus.open,
      pnl: _toDouble(map['pnl']),
    );
  }

  /// Mengubah data trade menjadi format Firestore.
  Map<String, dynamic> toFirestore() {
    return {
      'symbol': symbol,
      'direction': direction,
      'entryPrice': entryPrice,
      'exitPrice': exitPrice,
      'stopLoss': stopLoss,
      'takeProfit': takeProfit,
      'lotSize': lotSize,
      'contractSize': contractSize,
      'entryTime': Timestamp.fromDate(entryTime),
      'exitTime': exitTime == null ? null : Timestamp.fromDate(exitTime!),
      'commission': commission,
      'swap': swap,
      'strategy': strategy,
      'emotion': emotion,
      'notes': notes,
      'screenshotBefore': screenshotBefore,
      'screenshotAfter': screenshotAfter,
      'tags': tags,
      'status': status,
      'pnl': pnl,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Membaca dokumen trade dari Firestore.
  factory Trade.fromFirestore(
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

    DateTime? readNullableDate(Object? value) {
      if (value == null) return null;
      return readDate(value);
    }

    return Trade(
      firestoreId: documentId,
      symbol: data['symbol'] as String? ?? '',
      direction: data['direction'] as String? ?? TradeDirection.buy,
      entryPrice: _toDouble(data['entryPrice']),
      exitPrice: _toNullableDouble(data['exitPrice']),
      stopLoss: _toNullableDouble(data['stopLoss']),
      takeProfit: _toNullableDouble(data['takeProfit']),
      lotSize: _toDouble(data['lotSize'], fallback: 0.01),
      contractSize: _toDouble(
        data['contractSize'],
        fallback: kDefaultContractSize,
      ),
      entryTime: readDate(data['entryTime']),
      exitTime: readNullableDate(data['exitTime']),
      commission: _toDouble(data['commission']),
      swap: _toDouble(data['swap']),
      strategy: data['strategy'] as String?,
      emotion: data['emotion'] as String?,
      notes: data['notes'] as String?,
      screenshotBefore: data['screenshotBefore'] as String?,
      screenshotAfter: data['screenshotAfter'] as String?,
      tags: data['tags'] as String?,
      status: data['status'] as String? ?? TradeStatus.open,
      pnl: _toDouble(data['pnl']),
    );
  }

  static double _toDouble(Object? v, {double fallback = 0}) {
    if (v == null) return fallback;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? fallback;
  }

  static double? _toNullableDouble(Object? v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }
}
