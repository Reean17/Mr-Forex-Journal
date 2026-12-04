import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../data/models/trade.dart';
import '../../providers/settings_provider.dart';
import '../../providers/trade_provider.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/direction_badge.dart';
import '../../widgets/image_thumbnail.dart';
import '../../widgets/pnl_text.dart';
import 'trade_form_screen.dart';

/// Detail satu trade.
class TradeDetailScreen extends StatelessWidget {
  final String tradeId;

  const TradeDetailScreen({
    super.key,
    required this.tradeId,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TradeProvider>();
    final currency = context.watch<SettingsProvider>().currency;

    final matches =
        provider.trades.where((t) => t.firestoreId == tradeId).toList();

    if (matches.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: Text('Trade tidak ditemukan.'),
        ),
      );
    }

    final t = matches.first;

    return Scaffold(
      appBar: AppBar(
        title: Text('${t.symbol} • ${t.direction}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Ubah',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => TradeFormScreen(trade: t),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Hapus',
            onPressed: () async {
              final ok = await showConfirmDialog(
                context,
                title: 'Hapus trade',
                message: 'Hapus trade ${t.symbol} ${t.direction}?',
              );

              if (ok && t.firestoreId != null) {
                await context.read<TradeProvider>().remove(t.firestoreId!);

                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _header(context, t, currency),
          const SizedBox(height: 16),
          _card(context, 'Harga', [
            _row('Entry Price', Fmt.number(t.entryPrice)),
            _row('Exit Price',
                t.exitPrice == null ? '-' : Fmt.number(t.exitPrice)),
            _row(
                'Stop Loss', t.stopLoss == null ? '-' : Fmt.number(t.stopLoss)),
            _row('Take Profit',
                t.takeProfit == null ? '-' : Fmt.number(t.takeProfit)),
          ]),
          const SizedBox(height: 12),
          _card(context, 'Ukuran & Biaya', [
            _row('Lot Size', Fmt.number(t.lotSize)),
            _row('Contract Size', Fmt.number(t.contractSize)),
            _row('Komisi', Fmt.money(t.commission, symbol: currency)),
            _row('Swap', Fmt.money(t.swap, symbol: currency)),
          ]),
          const SizedBox(height: 12),
          _card(context, 'Waktu', [
            _row('Entry', Fmt.dateTime(t.entryTime)),
            _row('Exit', Fmt.dateTime(t.exitTime)),
            _row('Durasi', _durationText(t.duration)),
          ]),
          const SizedBox(height: 12),
          _card(context, 'Manajemen Risiko', [
            _row(
              'Nilai Risiko',
              t.riskAmount == null
                  ? '-'
                  : Fmt.money(t.riskAmount, symbol: currency),
            ),
            _row(
              'Potensi Reward',
              t.rewardAmount == null
                  ? '-'
                  : Fmt.money(t.rewardAmount, symbol: currency),
            ),
            _row(
              'Risk : Reward',
              t.riskReward == null
                  ? '-'
                  : '1 : ${t.riskReward!.toStringAsFixed(2)}',
            ),
            _row(
              'R Multiple',
              t.rMultiple == null
                  ? '-'
                  : '${t.rMultiple!.toStringAsFixed(2)} R',
            ),
          ]),
          const SizedBox(height: 12),
          _card(context, 'Catatan', [
            _row('Strategi', t.strategy ?? '-'),
            _row('Emosi', t.emotion ?? '-'),
            _row('Tag', t.tags ?? '-'),
            if (t.notes != null) _row('Catatan', t.notes!),
          ]),
          if (t.screenshotBefore != null || t.screenshotAfter != null) ...[
            const SizedBox(height: 12),
            _screenshots(context, t),
          ],
        ],
      ),
    );
  }

  Widget _header(BuildContext context, Trade t, String currency) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withOpacity(0.4),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              DirectionBadge(direction: t.direction),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: (t.isOpen ? scheme.primary : scheme.outlineVariant)
                      .withOpacity(0.18),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  t.isOpen ? 'TERBUKA' : 'SELESAI',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Profit / Loss',
            style: TextStyle(
              fontSize: 12,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          PnlText(
            value: t.pnl,
            currency: currency,
            fontSize: 28,
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, String title, List<Widget> rows) {
    return Card(
      elevation: 0,
      color: Theme.of(context)
          .colorScheme
          .surfaceContainerHighest
          .withOpacity(0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            ...rows,
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _screenshots(BuildContext context, Trade t) {
    return Card(
      elevation: 0,
      color: Theme.of(context)
          .colorScheme
          .surfaceContainerHighest
          .withOpacity(0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Screenshot Grafik',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (t.screenshotBefore != null)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Sebelum Entry',
                          style: TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 6),
                        ImageThumbnail(
                          path: t.screenshotBefore!,
                          size: 150,
                          onTap: () => showImagePreview(
                            context,
                            t.screenshotBefore!,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (t.screenshotBefore != null && t.screenshotAfter != null)
                  const SizedBox(width: 12),
                if (t.screenshotAfter != null)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Sesudah Entry',
                          style: TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 6),
                        ImageThumbnail(
                          path: t.screenshotAfter!,
                          size: 150,
                          onTap: () => showImagePreview(
                            context,
                            t.screenshotAfter!,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _durationText(Duration? d) {
    if (d == null) return '-';
    if (d.inDays > 0) {
      return '${d.inDays} hari ${d.inHours % 24} jam';
    }
    if (d.inHours > 0) {
      return '${d.inHours} jam ${d.inMinutes % 60} menit';
    }
    return '${d.inMinutes} menit';
  }
}
