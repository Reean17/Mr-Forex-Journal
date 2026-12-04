import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/trade.dart';
import '../../providers/settings_provider.dart';
import '../../providers/trade_provider.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/trade_list_tile.dart';
import 'trade_detail_screen.dart';
import 'trade_form_screen.dart';

/// Daftar seluruh trade dengan filter & pencarian.
class TradesScreen extends StatefulWidget {
  const TradesScreen({super.key});

  @override
  State<TradesScreen> createState() => _TradesScreenState();
}

class _TradesScreenState extends State<TradesScreen> {
  String _filter = 'all'; // all | open | closed
  String _query = '';

  List<Trade> _apply(List<Trade> source) {
    var list = source;
    if (_filter == 'open') {
      list = list.where((t) => t.isOpen).toList();
    } else if (_filter == 'closed') {
      list = list.where((t) => !t.isOpen).toList();
    }
    if (_query.trim().isNotEmpty) {
      final q = _query.trim().toUpperCase();
      list = list
          .where((t) =>
              t.symbol.toUpperCase().contains(q) ||
              (t.strategy ?? '').toUpperCase().contains(q) ||
              (t.tags ?? '').toUpperCase().contains(q))
          .toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TradeProvider>();
    final currency = context.watch<SettingsProvider>().currency;
    final trades = _apply(provider.trades);

    return Scaffold(
      appBar: AppBar(title: const Text('Transaksi')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const TradeFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Cari simbol, strategi, tag...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _chip('Semua', 'all'),
                const SizedBox(width: 8),
                _chip('Terbuka', 'open'),
                const SizedBox(width: 8),
                _chip('Selesai', 'closed'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: provider.loading
                ? const Center(child: CircularProgressIndicator())
                : trades.isEmpty
                    ? const EmptyState(
                        icon: Icons.list_alt_outlined,
                        title: 'Tidak ada transaksi',
                        message:
                            'Tekan tombol Tambah untuk mencatat trade baru.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 96),
                        itemCount: trades.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1, indent: 16),
                        itemBuilder: (ctx, i) {
                          final t = trades[i];
                          return Dismissible(
                            key: ValueKey(t.firestoreId),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: Theme.of(ctx).colorScheme.error,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child:
                                  const Icon(Icons.delete, color: Colors.white),
                            ),
                            confirmDismiss: (_) async {
                              return showConfirmDialog(
                                ctx,
                                title: 'Hapus trade',
                                message:
                                    'Hapus ${t.symbol} ${t.direction}? Tindakan ini tidak dapat dibatalkan.',
                              );
                            },
                            onDismissed: (_) => context
                                .read<TradeProvider>()
                                .remove(t.firestoreId!),
                            child: TradeListTile(
                              trade: t,
                              currency: currency,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => TradeDetailScreen(
                                      tradeId: t.firestoreId!),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, String value) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == value,
      onSelected: (_) => setState(() => _filter = value),
    );
  }
}
