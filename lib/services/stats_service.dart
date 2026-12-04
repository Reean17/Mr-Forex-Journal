import '../data/models/trade.dart';

/// Titik pada equity curve.
class EquityPoint {
  final DateTime date;
  final double equity;
  final double cumulativePnl;
  EquityPoint(this.date, this.equity, this.cumulativePnl);
}

/// Hasil agregasi statistik trading.
class StatsResult {
  final int totalTrades;
  final int closedTrades;
  final int openTrades;
  final int wins;
  final int losses;
  final int breakeven;
  final double totalPnl;
  final double grossProfit;
  final double grossLoss;
  final double avgWin;
  final double avgLoss;
  final double? avgR;
  final double expectancy;
  final double maxDrawdown;
  final double? bestTrade;
  final double? worstTrade;
  final List<EquityPoint> equityCurve;
  final Map<String, double> pnlBySymbol;
  final Map<String, double> pnlByDirection;
  final Map<String, double> pnlByMonth; // key: yyyy-MM

  StatsResult({
    required this.totalTrades,
    required this.closedTrades,
    required this.openTrades,
    required this.wins,
    required this.losses,
    required this.breakeven,
    required this.totalPnl,
    required this.grossProfit,
    required this.grossLoss,
    required this.avgWin,
    required this.avgLoss,
    required this.avgR,
    required this.expectancy,
    required this.maxDrawdown,
    required this.bestTrade,
    required this.worstTrade,
    required this.equityCurve,
    required this.pnlBySymbol,
    required this.pnlByDirection,
    required this.pnlByMonth,
  });

  double get winRate =>
      closedTrades == 0 ? 0 : (wins / closedTrades) * 100;

  double get profitFactor {
    if (grossLoss == 0) return grossProfit > 0 ? double.infinity : 0;
    return grossProfit / grossLoss.abs();
  }

  double get avgPnl => closedTrades == 0 ? 0 : totalPnl / closedTrades;
}

/// Perhitungan statistik dari daftar trade.
class StatsService {
  /// Menghitung seluruh statistik dari [trades] dengan saldo awal
  /// [startingBalance] untuk equity curve.
  static StatsResult compute(
    List<Trade> trades, {
    double startingBalance = 0,
  }) {
    final closed = trades.where((t) => !t.isOpen).toList()
      ..sort((a, b) => (a.exitTime ?? a.entryTime)
          .compareTo(b.exitTime ?? b.entryTime));
    final openCount = trades.where((t) => t.isOpen).length;

    double totalPnl = 0;
    double grossProfit = 0;
    double grossLoss = 0;
    int wins = 0, losses = 0, breakeven = 0;
    double sumWin = 0, sumLoss = 0;
    double rSum = 0;
    int rCount = 0;
    double? best, worst;
    final pnlBySymbol = <String, double>{};
    final pnlByDirection = <String, double>{};
    final pnlByMonth = <String, double>{};
    final equityCurve = <EquityPoint>[];
    double cumulative = 0;

    for (final t in closed) {
      final pnl = t.pnl;
      totalPnl += pnl;
      cumulative += pnl;
      if (pnl > 0) {
        wins++;
        grossProfit += pnl;
        sumWin += pnl;
      } else if (pnl < 0) {
        losses++;
        grossLoss += pnl;
        sumLoss += pnl;
      } else {
        breakeven++;
      }
      if (best == null || pnl > best) best = pnl;
      if (worst == null || pnl < worst) worst = pnl;

      final r = t.rMultiple;
      if (r != null) {
        rSum += r;
        rCount++;
      }

      pnlBySymbol.update(t.symbol, (v) => v + pnl, ifAbsent: () => pnl);
      pnlByDirection.update(t.direction, (v) => v + pnl, ifAbsent: () => pnl);

      final d = t.exitTime ?? t.entryTime;
      final monthKey =
          '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}';
      pnlByMonth.update(monthKey, (v) => v + pnl, ifAbsent: () => pnl);

      equityCurve.add(EquityPoint(d, startingBalance + cumulative, cumulative));
    }

    // max drawdown dari equity curve
    double peak = startingBalance;
    double maxDd = 0;
    for (final p in equityCurve) {
      if (p.equity > peak) peak = p.equity;
      final dd = peak - p.equity;
      if (dd > maxDd) maxDd = dd;
    }

    final avgWin = wins == 0 ? 0.0 : sumWin / wins;
    final avgLoss = losses == 0 ? 0.0 : sumLoss / losses;
    final avgR = rCount == 0 ? null : rSum / rCount;
    final expectancy = closed.isEmpty ? 0.0 : totalPnl / closed.length;

    return StatsResult(
      totalTrades: trades.length,
      closedTrades: closed.length,
      openTrades: openCount,
      wins: wins,
      losses: losses,
      breakeven: breakeven,
      totalPnl: totalPnl,
      grossProfit: grossProfit,
      grossLoss: grossLoss,
      avgWin: avgWin,
      avgLoss: avgLoss,
      avgR: avgR,
      expectancy: expectancy,
      maxDrawdown: maxDd,
      bestTrade: best,
      worstTrade: worst,
      equityCurve: equityCurve,
      pnlBySymbol: pnlBySymbol,
      pnlByDirection: pnlByDirection,
      pnlByMonth: pnlByMonth,
    );
  }

  /// P/L harian untuk trading calendar: key = tanggal (tanpa jam).
  static Map<DateTime, DayStat> dailyStats(List<Trade> trades) {
    final map = <DateTime, DayStat>{};
    for (final t in trades) {
      if (t.isOpen) continue;
      final d = t.exitTime ?? t.entryTime;
      final key = DateTime(d.year, d.month, d.day);
      final stat = map.putIfAbsent(key, () => DayStat());
      stat.pnl += t.pnl;
      stat.count += 1;
      if (t.pnl > 0) stat.wins += 1;
      if (t.pnl < 0) stat.losses += 1;
    }
    return map;
  }
}

/// Statistik ringkas satu hari.
class DayStat {
  double pnl = 0;
  int count = 0;
  int wins = 0;
  int losses = 0;
}
