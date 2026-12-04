import 'package:csv/csv.dart';

import '../core/constants.dart';
import '../data/models/trade.dart';

/// Hasil parsing CSV.
class CsvParseResult {
  final List<Trade> trades;
  final List<String> errors;
  CsvParseResult(this.trades, this.errors);
}

/// Konversi trade <-> CSV.
class CsvService {
  static const List<String> headers = [
    'symbol',
    'direction',
    'entryPrice',
    'exitPrice',
    'stopLoss',
    'takeProfit',
    'lotSize',
    'contractSize',
    'entryTime',
    'exitTime',
    'commission',
    'swap',
    'strategy',
    'emotion',
    'notes',
    'tags',
    'status',
    'pnl',
  ];

  /// Mengubah daftar trade menjadi teks CSV.
  static String export(List<Trade> trades) {
    final rows = <List<Object?>>[headers];
    for (final t in trades) {
      rows.add([
        t.symbol,
        t.direction,
        t.entryPrice,
        t.exitPrice,
        t.stopLoss,
        t.takeProfit,
        t.lotSize,
        t.contractSize,
        t.entryTime.toIso8601String(),
        t.exitTime?.toIso8601String(),
        t.commission,
        t.swap,
        t.strategy,
        t.emotion,
        t.notes,
        t.tags,
        t.status,
        t.pnl,
      ]);
    }
    return const ListToCsvConverter().convert(rows);
  }

  /// Membaca teks CSV menjadi daftar trade.
  ///
  /// Mendukung header dengan berbagai variasi nama kolom umum.
  static CsvParseResult parse(String content) {
    final errors = <String>[];
    final trades = <Trade>[];
    if (content.trim().isEmpty) {
      return CsvParseResult(trades, ['File CSV kosong.']);
    }

    final rows = const CsvToListConverter(shouldParseNumbers: false)
        .convert(content.replaceAll('\r\n', '\n').replaceAll('\r', '\n'));
    if (rows.isEmpty) {
      return CsvParseResult(trades, ['File CSV tidak memiliki data.']);
    }

    final header = rows.first
        .map((e) => e.toString().trim().toLowerCase())
        .toList();

    final iSymbol = _firstIndex(header, ['symbol', 'pair', 'instrument']);
    final iDirection = _firstIndex(header, ['direction', 'type', 'side', 'action']);
    final iEntry = _firstIndex(header, ['entryprice', 'entry', 'openprice', 'open']);
    final iExit = _firstIndex(header, ['exitprice', 'exit', 'closeprice', 'close']);
    final iSl = _firstIndex(header, ['stoploss', 'sl']);
    final iTp = _firstIndex(header, ['takeprofit', 'tp']);
    final iLot = _firstIndex(header, ['lotsize', 'lots', 'volume', 'size', 'qty']);
    final iContract = _firstIndex(header, ['contractsize', 'contract']);
    final iEntryTime = _firstIndex(header, ['entrytime', 'opentime', 'entrydate', 'date']);
    final iExitTime = _firstIndex(header, ['exittime', 'closetime', 'exitdate']);
    final iCommission = _firstIndex(header, ['commission', 'fee']);
    final iSwap = _firstIndex(header, ['swap', 'interest']);
    final iStrategy = _firstIndex(header, ['strategy', 'setup']);
    final iEmotion = _firstIndex(header, ['emotion', 'feeling']);
    final iNotes = _firstIndex(header, ['notes', 'note', 'comment']);
    final iTags = _firstIndex(header, ['tags', 'tag']);
    final iStatus = _firstIndex(header, ['status']);
    final iPnl = _firstIndex(header, ['pnl', 'profit', 'pl', 'netpnl']);

    if (iSymbol == -1 || iEntry == -1) {
      return CsvParseResult(
        trades,
        ['Kolom wajib tidak ditemukan. Minimal harus ada kolom "symbol" dan "entryPrice".'],
      );
    }

    for (var r = 1; r < rows.length; r++) {
      final row = rows[r];
      if (row.every((c) => c.toString().trim().isEmpty)) continue;

      String field(int i) {
        if (i < 0 || i >= row.length) return '';
        return row[i].toString().trim();
      }

      try {
        final symbol = field(iSymbol).toUpperCase();
        if (symbol.isEmpty) {
          errors.add('Baris ${r + 1}: symbol kosong, dilewati.');
          continue;
        }

        var direction = field(iDirection).toUpperCase();
        if (direction.contains('BUY') || direction == 'L' || direction == 'LONG') {
          direction = TradeDirection.buy;
        } else if (direction.contains('SELL') ||
            direction == 'S' ||
            direction == 'SHORT') {
          direction = TradeDirection.sell;
        } else {
          direction = TradeDirection.buy;
        }

        final entry = _toDouble(field(iEntry));
        if (entry == null) {
          errors.add('Baris ${r + 1}: entryPrice tidak valid, dilewati.');
          continue;
        }
        final exit = _toDouble(field(iExit));
        final entryTime = _parseDate(field(iEntryTime)) ?? DateTime.now();
        final exitTime = _parseDate(field(iExitTime));

        final lot = _toDouble(field(iLot)) ?? 0.01;
        final contract = _toDouble(field(iContract)) ?? kDefaultContractSize;
        final commission = _toDouble(field(iCommission)) ?? 0;
        final swap = _toDouble(field(iSwap)) ?? 0;
        final status = field(iStatus).toLowerCase() == TradeStatus.closed ||
                exit != null
            ? TradeStatus.closed
            : TradeStatus.open;

        final pnl = _toDouble(field(iPnl)) ??
            Trade.computePnl(
              direction: direction,
              entryPrice: entry,
              exitPrice: exit,
              lotSize: lot,
              contractSize: contract,
              commission: commission,
              swap: swap,
            );

        trades.add(Trade(
          symbol: symbol,
          direction: direction,
          entryPrice: entry,
          exitPrice: exit,
          stopLoss: _toDouble(field(iSl)),
          takeProfit: _toDouble(field(iTp)),
          lotSize: lot,
          contractSize: contract,
          entryTime: entryTime,
          exitTime: exitTime,
          commission: commission,
          swap: swap,
          strategy: _emptyToNull(field(iStrategy)),
          emotion: _emptyToNull(field(iEmotion)),
          notes: _emptyToNull(field(iNotes)),
          tags: _emptyToNull(field(iTags)),
          status: status,
          pnl: pnl,
        ));
      } catch (e) {
        errors.add('Baris ${r + 1}: $e');
      }
    }

    return CsvParseResult(trades, errors);
  }

  static int _firstIndex(List<String> header, List<String> candidates) {
    for (final c in candidates) {
      final i = header.indexOf(c);
      if (i != -1) return i;
    }
    return -1;
  }

  static double? _toDouble(String s) {
    if (s.isEmpty) return null;
    // Bersihkan simbol mata uang/pemisah ribuan.
    final cleaned = s.replaceAll(RegExp(r'[^0-9.\-]'), '');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  static DateTime? _parseDate(String s) {
    if (s.isEmpty) return null;
    final parsed = DateTime.tryParse(s);
    if (parsed != null) return parsed;
    // Format dd/MM/yyyy atau dd-MM-yyyy [HH:mm]
    final m = RegExp(r'^(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{2,4})(.*)$')
        .firstMatch(s);
    if (m != null) {
      final d = int.parse(m.group(1)!);
      final mo = int.parse(m.group(2)!);
      var y = int.parse(m.group(3)!);
      if (y < 100) y += 2000;
      final rest = m.group(4)!.trim();
      var hh = 0, mm = 0;
      final tm = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(rest);
      if (tm != null) {
        hh = int.parse(tm.group(1)!);
        mm = int.parse(tm.group(2)!);
      }
      return DateTime(y, mo, d, hh, mm);
    }
    return null;
  }

  static String? _emptyToNull(String s) => s.isEmpty ? null : s;
}
