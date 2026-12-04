import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../providers/settings_provider.dart';
import '../../providers/trade_provider.dart';
import '../../services/stats_service.dart';
import '../../widgets/direction_badge.dart';
import '../../widgets/pnl_text.dart';
import '../trades/trade_detail_screen.dart';

/// Trading calendar: P/L harian dalam tampilan bulanan.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  void _shiftMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  @override
  Widget build(BuildContext context) {
    final trades = context.watch<TradeProvider>().trades;
    final currency = context.watch<SettingsProvider>().currency;
    final daily = StatsService.dailyStats(trades);

    final firstDay = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = firstDay.weekday - 1; // Senin = 0
    final cells = <DateTime?>[
      ...List<DateTime?>.filled(leading, null),
      for (var d = 1; d <= daysInMonth; d++)
        DateTime(_month.year, _month.month, d),
    ];

    // Ringkasan bulan berjalan.
    double monthPnl = 0;
    int tradingDays = 0;
    daily.forEach((day, stat) {
      if (day.year == _month.year && day.month == _month.month) {
        monthPnl += stat.pnl;
        tradingDays++;
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Kalender Trading')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _monthHeader(currency, monthPnl, tradingDays),
          const SizedBox(height: 12),
          _weekdayHeader(context),
          const SizedBox(height: 6),
          _grid(context, cells, daily, currency),
          const SizedBox(height: 16),
          _legend(context),
        ],
      ),
    );
  }

  Widget _monthHeader(String currency, double monthPnl, int tradingDays) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withOpacity(0.4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => _shiftMonth(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    Fmt.monthTitle(_month),
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _shiftMonth(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _miniStat(
                  'P/L Bulan',
                  Fmt.signedMoney(monthPnl, symbol: currency),
                  monthPnl >= 0
                      ? const Color(0xFF16A34A)
                      : const Color(0xFFDC2626)),
              _miniStat('Hari Trading', '$tradingDays', null),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value, Color? color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(value,
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  Widget _weekdayHeader(BuildContext context) {
    const labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return Row(
      children: labels
          .map((l) => Expanded(
                child: Center(
                  child: Text(l,
                      style: TextStyle(
                          fontSize: 12,
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant)),
                ),
              ))
          .toList(),
    );
  }

  Widget _grid(BuildContext context, List<DateTime?> cells,
      Map<DateTime, DayStat> daily, String currency) {
    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 4,
      crossAxisSpacing: 4,
      childAspectRatio: 0.85,
      children: cells.map((day) {
        if (day == null) return const SizedBox.shrink();
        final stat = daily[day];
        return _dayCell(context, day, stat, currency);
      }).toList(),
    );
  }

  Widget _dayCell(
      BuildContext context, DateTime day, DayStat? stat, String currency) {
    final scheme = Theme.of(context).colorScheme;
    final isToday = _isSameDate(day, DateTime.now());
    Color bg = Colors.transparent;
    Color? textColor;
    if (stat != null && stat.count > 0) {
      final positive = stat.pnl >= 0;
      bg = (positive ? const Color(0xFF16A34A) : const Color(0xFFDC2626))
          .withOpacity(0.18);
      textColor = positive ? const Color(0xFF16A34A) : const Color(0xFFDC2626);
    }

    return InkWell(
      onTap: stat == null ? null : () => _showDayTrades(context, day, currency),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: isToday
              ? Border.all(color: scheme.primary, width: 1.5)
              : Border.all(color: scheme.outlineVariant.withOpacity(0.4)),
        ),
        padding: const EdgeInsets.all(4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${day.day}',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: isToday ? FontWeight.bold : FontWeight.w500)),
            const Spacer(),
            if (stat != null && stat.count > 0)
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  Fmt.number(stat.pnl),
                  style: TextStyle(
                      fontSize: 9,
                      color: textColor,
                      fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _legend(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _legendDot(const Color(0xFF16A34A), 'Profit'),
        const SizedBox(width: 16),
        _legendDot(const Color(0xFFDC2626), 'Loss'),
      ],
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color.withOpacity(0.3),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  void _showDayTrades(BuildContext context, DateTime day, String currency) {
    final provider = context.read<TradeProvider>();
    final dayTrades = provider.trades.where((t) {
      final d = t.exitTime ?? t.entryTime;
      return d.year == day.year && d.month == day.month && d.day == day.day;
    }).toList();

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) {
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Text(Fmt.date(day),
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            for (final t in dayTrades)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Row(
                  children: [
                    Text(t.symbol,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    DirectionBadge(direction: t.direction, compact: true),
                  ],
                ),
                subtitle: Text(Fmt.dateTime(t.exitTime ?? t.entryTime)),
                trailing: PnlText(value: t.pnl, currency: currency),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          TradeDetailScreen(tradeId: t.firestoreId!),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  bool _isSameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
