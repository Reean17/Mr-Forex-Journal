import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../data/models/trade.dart';
import '../../providers/settings_provider.dart';
import '../../providers/trade_provider.dart';
import '../../widgets/direction_badge.dart';
import '../../widgets/image_thumbnail.dart';

/// Form untuk menambah atau mengubah trade.
class TradeFormScreen extends StatefulWidget {
  final Trade? trade;
  const TradeFormScreen({super.key, this.trade});

  @override
  State<TradeFormScreen> createState() => _TradeFormScreenState();
}

class _TradeFormScreenState extends State<TradeFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _symbol;
  late final TextEditingController _entryPrice;
  late final TextEditingController _exitPrice;
  late final TextEditingController _stopLoss;
  late final TextEditingController _takeProfit;
  late final TextEditingController _lot;
  late final TextEditingController _contract;
  late final TextEditingController _commission;
  late final TextEditingController _swap;
  late final TextEditingController _strategy;
  late final TextEditingController _tags;
  late final TextEditingController _notes;

  String _direction = TradeDirection.buy;
  String? _emotion;
  DateTime _entryTime = DateTime.now();
  DateTime? _exitTime;
  bool _isOpen = true;
  String? _beforePath;
  String? _afterPath;

  bool get _isEditing => widget.trade != null;

  @override
  void initState() {
    super.initState();
    final t = widget.trade;
    final settings = context.read<SettingsProvider>();
    _symbol = TextEditingController(text: t?.symbol ?? '');
    _entryPrice = TextEditingController(text: _s(t?.entryPrice));
    _exitPrice = TextEditingController(text: _s(t?.exitPrice));
    _stopLoss = TextEditingController(text: _s(t?.stopLoss));
    _takeProfit = TextEditingController(text: _s(t?.takeProfit));
    _lot = TextEditingController(text: _s(t?.lotSize ?? 0.01));
    _contract = TextEditingController(
        text: _s(t?.contractSize ?? settings.contractSize));
    _commission = TextEditingController(text: _s(t?.commission ?? 0));
    _swap = TextEditingController(text: _s(t?.swap ?? 0));
    _strategy = TextEditingController(text: t?.strategy ?? '');
    _tags = TextEditingController(text: t?.tags ?? '');
    _notes = TextEditingController(text: t?.notes ?? '');
    _direction = t?.direction ?? TradeDirection.buy;
    _emotion = t?.emotion;
    _entryTime = t?.entryTime ?? DateTime.now();
    _exitTime = t?.exitTime;
    _isOpen = t?.isOpen ?? true;
    _beforePath = t?.screenshotBefore;
    _afterPath = t?.screenshotAfter;

    for (final c in [
      _entryPrice,
      _exitPrice,
      _stopLoss,
      _takeProfit,
      _lot,
      _contract,
      _commission,
      _swap,
    ]) {
      c.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    for (final c in [
      _symbol,
      _entryPrice,
      _exitPrice,
      _stopLoss,
      _takeProfit,
      _lot,
      _contract,
      _commission,
      _swap,
      _strategy,
      _tags,
      _notes,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _rebuild() => setState(() {});

  String _s(num? v) {
    if (v == null) return '';
    final d = v.toDouble();
    if (d == d.roundToDouble()) return d.toInt().toString();
    return d.toString();
  }

  double _d(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;
  double? _dn(TextEditingController c) {
    final s = c.text.trim();
    if (s.isEmpty) return null;
    return double.tryParse(s);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final currency = settings.currency;

    final pnl = _previewPnl();
    final risk = _previewRisk();
    final rr = _previewRr();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Ubah Trade' : 'Trade Baru'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Simpan'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _sectionTitle('Instrumen'),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _symbol,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                        labelText: 'Simbol (mis. EURUSD)'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  children: [
                    const Text('Arah', style: TextStyle(fontSize: 12)),
                    const SizedBox(height: 4),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                            value: TradeDirection.buy, label: Text('BUY')),
                        ButtonSegment(
                            value: TradeDirection.sell, label: Text('SELL')),
                      ],
                      selected: {_direction},
                      onSelectionChanged: (s) =>
                          setState(() => _direction = s.first),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            _sectionTitle('Harga & Ukuran'),
            Row(
              children: [
                Expanded(child: _numField(_entryPrice, 'Entry Price')),
                const SizedBox(width: 12),
                Expanded(
                  child: _numField(_exitPrice, 'Exit Price',
                      enabled: !_isOpen,
                      hint: _isOpen ? 'Posisi terbuka' : null),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _numField(_stopLoss, 'Stop Loss (opsional)')),
                const SizedBox(width: 12),
                Expanded(
                    child: _numField(_takeProfit, 'Take Profit (opsional)')),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _numField(_lot, 'Lot Size')),
                const SizedBox(width: 12),
                Expanded(child: _numField(_contract, 'Contract Size')),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _isOpen,
              onChanged: (v) => setState(() {
                _isOpen = v;
                if (v) _exitTime = null;
              }),
              title: const Text('Posisi masih terbuka'),
              subtitle: const Text('Matikan jika trade sudah ditutup'),
            ),
            if (!_isOpen) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _dateTile('Exit', _exitTime, () async {
                      final d = await _pickDateTime(
                          context, _exitTime ?? DateTime.now());
                      if (d != null) setState(() => _exitTime = d);
                    }),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _dateTile('Entry', _entryTime, () async {
                    final d = await _pickDateTime(context, _entryTime);
                    if (d != null) setState(() => _entryTime = d);
                  }),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _sectionTitle('Biaya'),
            Row(
              children: [
                Expanded(child: _numField(_commission, 'Komisi')),
                const SizedBox(width: 12),
                Expanded(child: _numField(_swap, 'Swap')),
              ],
            ),
            const SizedBox(height: 16),
            _riskPreview(context, pnl, risk, rr, currency),
            const SizedBox(height: 16),
            _sectionTitle('Catatan'),
            TextFormField(
              controller: _strategy,
              decoration: const InputDecoration(labelText: 'Strategi / Setup'),
            ),
            const SizedBox(height: 12),
            InputDecorator(
              decoration: const InputDecoration(labelText: 'Emosi saat entry'),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _emotion,
                  isExpanded: true,
                  hint: const Text('Pilih emosi'),
                  items: kEmotionOptions
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _emotion = v),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _tags,
              decoration: const InputDecoration(
                  labelText: 'Tag (pisahkan dengan koma)',
                  hintText: 'mis. breakout, london'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Catatan trade'),
            ),
            const SizedBox(height: 16),
            _sectionTitle('Screenshot Grafik'),
            Row(
              children: [
                _imageSlot('Sebelum Entry', _beforePath, (path) {
                  setState(() => _beforePath = path);
                }, () => setState(() => _beforePath = null)),
                const SizedBox(width: 16),
                _imageSlot('Sesudah Entry', _afterPath, (path) {
                  setState(() => _afterPath = path);
                }, () => setState(() => _afterPath = null)),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(_isEditing ? 'Simpan Perubahan' : 'Simpan Trade'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 4),
        child: Text(text,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      );

  Widget _numField(TextEditingController c, String label,
      {bool enabled = true, String? hint}) {
    return TextFormField(
      controller: c,
      enabled: enabled,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label, hintText: hint),
      validator: (v) {
        if (!enabled) return null;
        if (v == null || v.trim().isEmpty) return null;
        if (double.tryParse(v.trim()) == null) return 'Angka tidak valid';
        return null;
      },
    );
  }

  Widget _dateTile(String label, DateTime? value, VoidCallback onPick) {
    return InkWell(
      onTap: onPick,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: '$label Time',
          suffixIcon: const Icon(Icons.event, size: 18),
        ),
        child:
            Text(value == null ? 'Pilih tanggal & jam' : Fmt.dateTime(value)),
      ),
    );
  }

  Widget _imageSlot(String label, String? path, ValueChanged<String> onSet,
      VoidCallback onRemove) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 6),
          if (path != null)
            ImageThumbnail(
              path: path,
              size: 110,
              onTap: () => showImagePreview(context, path),
              onRemove: onRemove,
            )
          else
            InkWell(
              onTap: () async {
                final picked = await _pickImage();
                if (picked != null) onSet(picked);
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest
                      .withOpacity(0.5),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_photo_alternate_outlined, size: 28),
                    SizedBox(height: 6),
                    Text('Pilih gambar', style: TextStyle(fontSize: 11)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _riskPreview(BuildContext context, double pnl, double? risk,
      double? rr, String currency) {
    final scheme = Theme.of(context).colorScheme;
    Widget item(String label, Widget child) => Expanded(
          child: Column(
            children: [
              Text(label,
                  style:
                      TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
              const SizedBox(height: 4),
              child,
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withOpacity(0.4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          item(
            'P/L',
            Text(
              Fmt.signedMoney(pnl, symbol: currency),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: pnl >= 0
                    ? const Color(0xFF16A34A)
                    : const Color(0xFFDC2626),
              ),
            ),
          ),
          item(
            'Risiko',
            Text(risk == null ? '-' : Fmt.money(risk, symbol: currency),
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          item(
            'R:R',
            Text(rr == null ? '-' : '1 : ${rr.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          item(
            'Arah',
            DirectionBadge(direction: _direction),
          ),
        ],
      ),
    );
  }

  double _previewPnl() {
    return Trade.computePnl(
      direction: _direction,
      entryPrice: _d(_entryPrice),
      exitPrice: _isOpen ? null : _dn(_exitPrice),
      lotSize: _d(_lot),
      contractSize: _d(_contract),
      commission: _d(_commission),
      swap: _d(_swap),
    );
  }

  double? _previewRisk() {
    final sl = _dn(_stopLoss);
    if (sl == null) return null;
    return (_d(_entryPrice) - sl).abs() * _d(_lot) * _d(_contract);
  }

  double? _previewRr() {
    final sl = _dn(_stopLoss);
    final tp = _dn(_takeProfit);
    final entry = _d(_entryPrice);
    if (sl == null || tp == null) return null;
    final risk = (entry - sl).abs();
    final reward = (entry - tp).abs();
    if (risk == 0) return null;
    return reward / risk;
  }

  Future<DateTime?> _pickDateTime(
      BuildContext context, DateTime initial) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null) return null;
    if (!mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    final t = time ?? TimeOfDay.fromDateTime(initial);
    return DateTime(date.year, date.month, date.day, t.hour, t.minute);
  }

  Future<String?> _pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );
      final src = result?.files.single.path;
      if (src == null) return null;
      // Salin ke direktori aplikasi agar tersimpan permanen.
      final dir = await getApplicationDocumentsDirectory();
      final shotDir = Directory(p.join(dir.path, 'forex_journal_shots'));
      if (!await shotDir.exists()) {
        await shotDir.create(recursive: true);
      }
      final ext = p.extension(src);
      final name = 'shot_${DateTime.now().millisecondsSinceEpoch}$ext';
      final dest = p.join(shotDir.path, name);
      await File(src).copy(dest);
      return dest;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memilih gambar: $e')),
        );
      }
      return null;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<TradeProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final pnl = Trade.computePnl(
      direction: _direction,
      entryPrice: _d(_entryPrice),
      exitPrice: _isOpen ? null : _dn(_exitPrice),
      lotSize: _d(_lot),
      contractSize: _d(_contract),
      commission: _d(_commission),
      swap: _d(_swap),
    );

    final trade = Trade(
      id: widget.trade?.id,
      firestoreId: widget.trade?.firestoreId,
      symbol: _symbol.text.trim().toUpperCase(),
      direction: _direction,
      entryPrice: _d(_entryPrice),
      exitPrice: _isOpen ? null : _dn(_exitPrice),
      stopLoss: _dn(_stopLoss),
      takeProfit: _dn(_takeProfit),
      lotSize: _d(_lot),
      contractSize: _d(_contract),
      entryTime: _entryTime,
      exitTime: _isOpen ? null : (_exitTime ?? DateTime.now()),
      commission: _d(_commission),
      swap: _d(_swap),
      strategy: _strategy.text.trim().isEmpty ? null : _strategy.text.trim(),
      emotion: _emotion,
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      tags: _tags.text.trim().isEmpty ? null : _tags.text.trim(),
      screenshotBefore: _beforePath,
      screenshotAfter: _afterPath,
      status: _isOpen ? TradeStatus.open : TradeStatus.closed,
      pnl: pnl,
    );

    await provider.save(trade);
    messenger.showSnackBar(
      SnackBar(
          content: Text(_isEditing ? 'Trade diperbarui' : 'Trade disimpan')),
    );
    navigator.pop();
  }
}
