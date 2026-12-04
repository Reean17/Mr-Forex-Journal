import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../providers/journal_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/trade_provider.dart';
import '../../services/backup_service.dart';
import '../../services/csv_service.dart';
import '../../services/pdf_service.dart';
import '../../services/stats_service.dart';
import '../../widgets/confirm_dialog.dart';
import '../../services/auth_service.dart';

/// Pengaturan aplikasi, impor/ekspor, dan backup data.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _balance;
  late final TextEditingController _contract;
  late final TextEditingController _risk;
  String _currency = '\$';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final s = context.read<SettingsProvider>();
    _balance = TextEditingController(text: _fmt(s.accountBalance));
    _contract = TextEditingController(text: _fmt(s.contractSize));
    _risk = TextEditingController(text: _fmt(s.riskPercent));
    _currency = s.currency;
  }

  @override
  void dispose() {
    _balance.dispose();
    _contract.dispose();
    _risk.dispose();
    super.dispose();
  }

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  double _parse(TextEditingController c, double fallback) =>
      double.tryParse(c.text.trim()) ?? fallback;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _sectionTitle('Akun & Risiko'),
              TextField(
                controller: _balance,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Saldo Awal Akun'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _contract,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                    labelText: 'Contract Size Default (mis. 100000)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _risk,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration:
                    const InputDecoration(labelText: 'Risiko per Trade (%)'),
              ),
              const SizedBox(height: 12),
              InputDecorator(
                decoration:
                    const InputDecoration(labelText: 'Simbol Mata Uang'),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _currency,
                    isExpanded: true,
                    items: const ['\$', '€', '£', '¥', 'Rp']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _currency = v ?? '\$'),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _saveSettings,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Simpan Pengaturan'),
              ),
              const SizedBox(height: 8),
              _sectionTitle('Impor / Ekspor'),
              _tile(
                icon: Icons.upload_file,
                title: 'Impor dari CSV',
                subtitle: 'Tambah transaksi dari file CSV',
                onTap: _importCsv,
              ),
              _tile(
                icon: Icons.download_outlined,
                title: 'Ekspor ke CSV',
                subtitle: 'Simpan semua transaksi sebagai CSV',
                onTap: _exportCsv,
              ),
              _tile(
                icon: Icons.picture_as_pdf_outlined,
                title: 'Ekspor Laporan PDF',
                subtitle: 'Ringkasan statistik + daftar transaksi',
                onTap: _exportPdf,
              ),
              const SizedBox(height: 8),
              _sectionTitle('Backup & Restore'),
              _tile(
                icon: Icons.backup_outlined,
                title: 'Backup Database',
                subtitle: 'Salin seluruh data ke file .db',
                onTap: _backup,
              ),
              _tile(
                icon: Icons.restore,
                title: 'Restore Database',
                subtitle: 'Pulihkan data dari file backup .db',
                onTap: _restore,
              ),
              const SizedBox(height: 8),
              _sectionTitle('Tentang'),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text(AppInfo.appName),
                subtitle:
                    Text('Versi ${AppInfo.version} • Database lokal (offline)'),
              ),
              const SizedBox(height: 8),
              _sectionTitle('Akun'),
              _tile(
                icon: Icons.logout,
                title: 'Keluar Akun',
                subtitle: 'Logout dari akun Forex Journal',
                onTap: _logout,
              ),
            ],
          ),
          if (_busy)
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(text,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      );

  Widget _tile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: _busy ? null : onTap,
    );
  }

  // ---------- Aksi ----------
  Future<void> _logout() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Keluar Akun',
      message: 'Apakah Anda yakin ingin keluar dari akun ini?',
      confirmText: 'Keluar',
      destructive: true,
    );

    if (!confirmed || !mounted) return;

    try {
      _setBusy(true);
      await AuthService().logout();
    } catch (e) {
      _setBusy(false);
      _snack('Gagal logout: $e');
    }
  }

  Future<void> _saveSettings() async {
    final s = context.read<SettingsProvider>();
    await s.setAccountBalance(_parse(_balance, kDefaultAccountBalance));
    await s.setContractSize(_parse(_contract, kDefaultContractSize));
    await s.setRiskPercent(_parse(_risk, kDefaultRiskPercent));
    await s.setCurrency(_currency);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pengaturan disimpan')),
    );
  }

  Future<void> _importCsv() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );
      final path = result?.files.single.path;
      if (path == null) return;

      final content = await File(path).readAsString();
      final parsed = CsvService.parse(content);
      if (!mounted) return;

      if (parsed.trades.isEmpty) {
        _snack(
            'Tidak ada transaksi valid. ${parsed.errors.take(3).join(' | ')}');
        return;
      }

      final ok = await showConfirmDialog(
        context,
        title: 'Impor CSV',
        message:
            'Ditemukan ${parsed.trades.length} transaksi. Tambahkan semuanya ke jurnal?',
        confirmText: 'Impor',
        destructive: false,
      );
      if (!ok) return;

      _setBusy(true);
      final count =
          await context.read<TradeProvider>().importMany(parsed.trades);
      _setBusy(false);
      if (!mounted) return;
      _snack('Berhasil mengimpor $count transaksi. '
          '${parsed.errors.isEmpty ? '' : '${parsed.errors.length} baris dilewati.'}');
    } catch (e) {
      _setBusy(false);
      _snack('Gagal impor: $e');
    }
  }

  Future<void> _exportCsv() async {
    try {
      final trades = context.read<TradeProvider>().trades;
      if (trades.isEmpty) {
        _snack('Belum ada transaksi untuk diekspor.');
        return;
      }
      _setBusy(true);
      final content = CsvService.export(trades);
      final path = await _saveBytes(
        'forex_journal_${_stamp()}.csv',
        utf8.encode(content),
      );
      _setBusy(false);
      if (!mounted) return;
      _snack('CSV tersimpan: $path');
    } catch (e) {
      _setBusy(false);
      _snack('Gagal ekspor CSV: $e');
    }
  }

  Future<void> _exportPdf() async {
    try {
      final provider = context.read<TradeProvider>();
      final settings = context.read<SettingsProvider>();
      if (provider.trades.isEmpty) {
        _snack('Belum ada data untuk dibuat laporan.');
        return;
      }
      _setBusy(true);
      final stats = StatsService.compute(
        provider.trades,
        startingBalance: settings.accountBalance,
      );
      final bytes = await PdfService.buildTradeReport(
        trades: provider.trades,
        stats: stats,
        accountBalance: settings.accountBalance,
        currency: settings.currency,
      );
      _setBusy(false);
      await PdfService.printReport(bytes,
          name: 'forex_journal_${_stamp()}.pdf');
    } catch (e) {
      _setBusy(false);
      _snack('Gagal membuat PDF: $e');
    }
  }

  Future<void> _backup() async {
    try {
      _setBusy(true);
      final internal = await BackupService.createBackup();
      final path = await _saveBytes(
        'forex_journal_backup_${_stamp()}.db',
        await File(internal).readAsBytes(),
      );
      _setBusy(false);
      if (!mounted) return;
      _snack('Backup tersimpan: $path');
    } catch (e) {
      _setBusy(false);
      _snack('Gagal backup: $e');
    }
  }

  Future<void> _restore() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
      );
      final path = result?.files.single.path;
      if (path == null) return;
      if (!path.toLowerCase().endsWith('.db')) {
        _snack('Pilih file backup berekstensi .db');
        return;
      }
      if (!mounted) return;
      final ok = await showConfirmDialog(
        context,
        title: 'Restore Database',
        message:
            'Semua data saat ini akan diganti dengan isi file backup. Lanjutkan?',
        confirmText: 'Restore',
      );
      if (!ok) return;

      _setBusy(true);
      await BackupService.restoreFrom(path);
      if (!mounted) return;
      await context.read<TradeProvider>().load();
      await context.read<JournalProvider>().load();
      _setBusy(false);
      if (!mounted) return;
      _snack('Restore berhasil.');
    } catch (e) {
      _setBusy(false);
      _snack('Gagal restore: $e');
    }
  }

  // ---------- Helper ----------

  Future<String> _saveBytes(String suggestedName, List<int> bytes) async {
    try {
      final picked =
          await FilePicker.platform.saveFile(fileName: suggestedName);
      if (picked != null && picked.isNotEmpty) {
        final f = File(picked);
        await f.writeAsBytes(bytes);
        return f.path;
      }
    } catch (_) {
      // Platform tidak mendukung dialog simpan, lanjut ke fallback.
    }
    final dir = await getApplicationDocumentsDirectory();
    final f = File(p.join(dir.path, suggestedName));
    await f.writeAsBytes(bytes);
    return f.path;
  }

  void _setBusy(bool v) {
    if (mounted) setState(() => _busy = v);
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _stamp() {
    final n = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${n.year}${two(n.month)}${two(n.day)}_'
        '${two(n.hour)}${two(n.minute)}${two(n.second)}';
  }
}
