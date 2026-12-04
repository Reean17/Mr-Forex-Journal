import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../providers/settings_provider.dart';
import '../../providers/trade_provider.dart';
import '../../services/stats_service.dart';
import '../../widgets/equity_curve_chart.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/trade_list_tile.dart';
import '../settings/settings_screen.dart';
import '../trades/trade_detail_screen.dart';
import '../trades/trade_form_screen.dart';

/// Dashboard ringkasan: saldo, P/L, statistik utama, equity curve, trade terbaru.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tradeProvider = context.watch<TradeProvider>();
    final settings = context.watch<SettingsProvider>();
    final stats = StatsService.compute(
      tradeProvider.trades,
      startingBalance: settings.accountBalance,
    );
    final currency = settings.currency;

    final currentEquity = stats.equityCurve.isEmpty
        ? settings.accountBalance
        : stats.equityCurve.last.equity;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Forex Journal'),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const TradeFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Trade Baru'),
      ),
      body: tradeProvider.loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => tradeProvider.load(),
              child: ListView(
                padding: const EdgeInsets.only(bottom: 96),
                children: [
                  _balanceHeader(context, stats, currentEquity, currency),
                  _statsGrid(context, stats, currency),
                  const SectionHeader(title: 'Equity Curve'),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: EquityCurveChart(
                      points: stats.equityCurve,
                      currency: currency,
                    ),
                  ),
                  const SectionHeader(title: 'Trade Terbaru'),
                  if (tradeProvider.trades.isEmpty)
                    _emptyRecent(context)
                  else
                    Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      elevation: 0,
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest
                          .withOpacity(0.35),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: Column(
                        children: [
                          for (final t in tradeProvider.trades.take(5))
                            TradeListTile(
                              trade: t,
                              currency: currency,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => TradeDetailScreen(
                                      tradeId: t.firestoreId!),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _balanceHeader(BuildContext context, StatsResult stats,
      double currentEquity, String currency) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            scheme.primary,
            scheme.primary.withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Saldo Saat Ini',
              style: TextStyle(
                  color: scheme.onPrimary.withOpacity(0.85), fontSize: 13)),
          const SizedBox(height: 6),
          Text(
            Fmt.money(currentEquity, symbol: currency),
            style: TextStyle(
              color: scheme.onPrimary,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _metric(scheme, 'Net P/L',
                  Fmt.signedMoney(stats.totalPnl, symbol: currency)),
              const SizedBox(width: 24),
              _metric(scheme, 'Win Rate', Fmt.percent(stats.winRate)),
              const SizedBox(width: 24),
              _metric(scheme, 'Trade', '${stats.totalTrades}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metric(ColorScheme scheme, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                color: scheme.onPrimary.withOpacity(0.8), fontSize: 11)),
        const SizedBox(height: 2),
        Text(value,
            style: TextStyle(
                color: scheme.onPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _statsGrid(BuildContext context, StatsResult stats, String currency) {
    final cards = [
      StatCard(
        title: 'Win / Loss',
        value: '${stats.wins} / ${stats.losses}',
        icon: Icons.emoji_events_outlined,
      ),
      StatCard(
        title: 'Profit Factor',
        value: stats.profitFactor.isFinite
            ? stats.profitFactor.toStringAsFixed(2)
            : '∞',
        icon: Icons.calculate_outlined,
      ),
      StatCard(
        title: 'Rata-rata R',
        value: stats.avgR == null ? '-' : stats.avgR!.toStringAsFixed(2),
        icon: Icons.straighten,
      ),
      StatCard(
        title: 'Max Drawdown',
        value: Fmt.money(stats.maxDrawdown, symbol: currency),
        icon: Icons.trending_down,
        valueColor: Theme.of(context).colorScheme.error,
      ),
      StatCard(
        title: 'Posisi Terbuka',
        value: '${stats.openTrades}',
        icon: Icons.pending_actions,
      ),
      StatCard(
        title: 'Avg P/L',
        value: Fmt.signedMoney(stats.avgPnl, symbol: currency),
        icon: Icons.analytics_outlined,
        valueColor: stats.avgPnl >= 0
            ? const Color(0xFF16A34A)
            : const Color(0xFFDC2626),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.55,
        children: cards,
      ),
    );
  }

  Widget _emptyRecent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 0,
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withOpacity(0.35),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(Icons.note_add_outlined, size: 40),
              SizedBox(height: 10),
              Text('Belum ada trade. Mulai catat trading pertama Anda.'),
            ],
          ),
        ),
      ),
    );
  }
}
