import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../providers/settings_provider.dart';
import '../../providers/trade_provider.dart';
import '../../services/stats_service.dart';
import '../../widgets/equity_curve_chart.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/symbol_bar_chart.dart';
import '../../widgets/win_loss_pie.dart';

/// Layar analitik: equity curve, distribusi, dan performa.
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final trades = context.watch<TradeProvider>().trades;
    final settings = context.watch<SettingsProvider>();
    final stats = StatsService.compute(
      trades,
      startingBalance: settings.accountBalance,
    );
    final currency = settings.currency;

    return Scaffold(
      appBar: AppBar(title: const Text('Analitik')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const SectionHeader(title: 'Equity Curve'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: EquityCurveChart(
              points: stats.equityCurve,
              currency: currency,
              height: 260,
            ),
          ),
          const SectionHeader(title: 'Ringkasan Performa'),
          _statsGrid(context, stats, currency),
          const SectionHeader(title: 'Distribusi Hasil'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              elevation: 0,
              color: Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest
                  .withOpacity(0.35),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    WinLossPie(
                      wins: stats.wins,
                      losses: stats.losses,
                      breakeven: stats.breakeven,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _kv('Win', '${stats.wins}',
                              const Color(0xFF16A34A)),
                          _kv('Loss', '${stats.losses}',
                              const Color(0xFFDC2626)),
                          _kv('Breakeven', '${stats.breakeven}', null),
                          _kv('Win Rate', Fmt.percent(stats.winRate), null),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SectionHeader(title: 'P/L per Simbol'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              elevation: 0,
              color: Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest
                  .withOpacity(0.35),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: SymbolBarChart(
                  data: stats.pnlBySymbol,
                  currency: currency,
                ),
              ),
            ),
          ),
          const SectionHeader(title: 'Performa Bulanan'),
          _monthlyList(context, stats, currency),
        ],
      ),
    );
  }

  Widget _statsGrid(BuildContext context, StatsResult s, String currency) {
    final cards = [
      StatCard(
        title: 'Net P/L',
        value: Fmt.signedMoney(s.totalPnl, symbol: currency),
        valueColor: s.totalPnl >= 0
            ? const Color(0xFF16A34A)
            : const Color(0xFFDC2626),
      ),
      StatCard(
        title: 'Profit Factor',
        value: s.profitFactor.isFinite
            ? s.profitFactor.toStringAsFixed(2)
            : '∞',
      ),
      StatCard(title: 'Win Rate', value: Fmt.percent(s.winRate)),
      StatCard(
          title: 'Rata-rata R',
          value: s.avgR == null ? '-' : s.avgR!.toStringAsFixed(2)),
      StatCard(
        title: 'Avg Win',
        value: Fmt.money(s.avgWin, symbol: currency),
        valueColor: const Color(0xFF16A34A),
      ),
      StatCard(
        title: 'Avg Loss',
        value: Fmt.money(s.avgLoss, symbol: currency),
        valueColor: const Color(0xFFDC2626),
      ),
      StatCard(
          title: 'Expectancy',
          value: Fmt.signedMoney(s.expectancy, symbol: currency)),
      StatCard(
        title: 'Max Drawdown',
        value: Fmt.money(s.maxDrawdown, symbol: currency),
        valueColor: Theme.of(context).colorScheme.error,
      ),
      StatCard(
          title: 'Trade Terbaik',
          value: Fmt.signedMoney(s.bestTrade, symbol: currency),
          valueColor: const Color(0xFF16A34A)),
      StatCard(
          title: 'Trade Terburuk',
          value: Fmt.signedMoney(s.worstTrade, symbol: currency),
          valueColor: const Color(0xFFDC2626)),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.7,
        children: cards,
      ),
    );
  }

  Widget _monthlyList(BuildContext context, StatsResult s, String currency) {
    if (s.pnlByMonth.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: Text('Belum ada data bulanan')),
      );
    }
    final entries = s.pnlByMonth.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 0,
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withOpacity(0.35),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            for (final e in entries)
              ListTile(
                dense: true,
                title: Text(_monthLabel(e.key)),
                trailing: Text(
                  Fmt.signedMoney(e.value, symbol: currency),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: e.value >= 0
                        ? const Color(0xFF16A34A)
                        : const Color(0xFFDC2626),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _kv(String label, String value, Color? color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13)),
          Text(value,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: color)),
        ],
      ),
    );
  }

  String _monthLabel(String key) {
    final parts = key.split('-');
    if (parts.length != 2) return key;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (y == null || m == null) return key;
    return Fmt.monthTitle(DateTime(y, m));
  }
}
