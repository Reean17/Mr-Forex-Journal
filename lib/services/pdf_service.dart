import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../data/models/trade.dart';
import 'stats_service.dart';

/// Membuat dan mengekspor laporan PDF.
class PdfService {
  static final DateFormat _dateFmt = DateFormat('dd MMM yyyy', 'en_US');
  static final NumberFormat _numFmt = NumberFormat('#,##0.00');

  static String _money(double v, String symbol) => '$symbol${_numFmt.format(v)}';

  /// Membuat laporan PDF berisi ringkasan statistik dan tabel trade.
  static Future<Uint8List> buildTradeReport({
    required List<Trade> trades,
    required StatsResult stats,
    required double accountBalance,
    String currency = '\$',
  }) async {
    final doc = pw.Document();
    final generated = _dateFmt.format(DateTime.now());

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        header: (ctx) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(bottom: 12),
          child: pw.Text('Forex Journal Report - $generated',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
        ),
        footer: (ctx) => pw.Container(
          alignment: pw.Alignment.centerRight,
          child: pw.Text('Halaman ${ctx.pageNumber} / ${ctx.pagesCount}',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
        ),
        build: (ctx) {
          return [
            pw.Header(
              level: 0,
              child: pw.Text('Laporan Trading',
                  style: pw.TextStyle(
                      fontSize: 22, fontWeight: pw.FontWeight.bold)),
            ),
            pw.SizedBox(height: 8),
            _summaryTable(stats, accountBalance, currency),
            pw.SizedBox(height: 18),
            pw.Text('Riwayat Transaksi',
                style: pw.TextStyle(
                    fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            _tradesTable(trades, currency),
          ];
        },
      ),
    );

    return doc.save();
  }

  static pw.Widget _summaryTable(
      StatsResult s, double balance, String currency) {
    pw.Widget cell(String label, String value) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(label,
                  style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey800)),
              pw.Text(value,
                  style: pw.TextStyle(
                      fontSize: 11, fontWeight: pw.FontWeight.bold)),
            ],
          ),
        );

    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Ringkasan',
              style: pw.TextStyle(
                  fontSize: 13, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 6),
          cell('Saldo Akun', _money(balance, currency)),
          cell('Total Transaksi', '${s.totalTrades}'),
          cell('Trade Selesai', '${s.closedTrades}'),
          cell('Win / Loss', '${s.wins} / ${s.losses}'),
          cell('Win Rate', '${s.winRate.toStringAsFixed(2)}%'),
          cell('Net P/L', _money(s.totalPnl, currency)),
          cell('Profit Factor',
              s.profitFactor.isFinite ? s.profitFactor.toStringAsFixed(2) : '∞'),
          cell('Rata-rata R',
              s.avgR == null ? '-' : s.avgR!.toStringAsFixed(2)),
          cell('Max Drawdown', _money(s.maxDrawdown, currency)),
        ],
      ),
    );
  }

  static pw.Widget _tradesTable(List<Trade> trades, String currency) {
    if (trades.isEmpty) {
      return pw.Text('Belum ada data transaksi.',
          style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700));
    }

    final data = trades.map((t) {
      return [
        t.symbol,
        t.direction,
        t.entryPrice.toString(),
        t.exitPrice?.toString() ?? '-',
        t.lotSize.toString(),
        t.entryTime != null ? _dateFmt.format(t.entryTime) : '-',
        t.exitTime != null ? _dateFmt.format(t.exitTime!) : '-',
        _money(t.pnl, currency),
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: const [
        'Simbol',
        'Arah',
        'Entry',
        'Exit',
        'Lot',
        'Tgl Entry',
        'Tgl Exit',
        'P/L',
      ],
      data: data,
      headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
      cellStyle: const pw.TextStyle(fontSize: 9),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
      cellAlignment: pw.Alignment.centerLeft,
      cellPadding: const pw.EdgeInsets.symmetric(vertical: 3, horizontal: 4),
    );
  }

  /// Membuka dialog cetak / simpan PDF.
  static Future<void> printReport(Uint8List bytes, {String? name}) async {
    await Printing.layoutPdf(
      onLayout: (format) async => bytes,
      name: name ?? 'forex_journal_report.pdf',
    );
  }

  /// Membagikan PDF lewat share sheet.
  static Future<void> shareReport(Uint8List bytes, {String? name}) async {
    await Printing.sharePdf(
      bytes: bytes,
      filename: name ?? 'forex_journal_report.pdf',
    );
  }
}
