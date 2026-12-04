import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../services/stats_service.dart';
import 'empty_state.dart';

/// Grafik equity curve (perkembangan saldo dari waktu ke waktu).
class EquityCurveChart extends StatelessWidget {
  final List<EquityPoint> points;
  final String currency;
  final double height;

  const EquityCurveChart({
    super.key,
    required this.points,
    this.currency = '\$',
    this.height = 220,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (points.length < 2) {
      return SizedBox(
        height: height,
        child: const EmptyState(
          icon: Icons.show_chart,
          title: 'Belum cukup data',
          message: 'Minimal 2 trade selesai untuk menampilkan equity curve.',
        ),
      );
    }

    final spots = <FlSpot>[];
    for (var i = 0; i < points.length; i++) {
      spots.add(FlSpot(i.toDouble(), points[i].equity));
    }

    double minY = points.first.equity;
    double maxY = points.first.equity;
    for (final p in points) {
      if (p.equity < minY) minY = p.equity;
      if (p.equity > maxY) maxY = p.equity;
    }
    final pad = (maxY - minY) == 0 ? 100.0 : (maxY - minY) * 0.15;
    minY -= pad;
    maxY += pad;

    final isUp = points.last.equity >= points.first.equity;
    final lineColor = isUp ? const Color(0xFF16A34A) : const Color(0xFFDC2626);

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: (points.length - 1).toDouble(),
          minY: minY,
          maxY: maxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: (maxY - minY) / 4,
            getDrawingHorizontalLine: (_) => FlLine(
              color: scheme.outlineVariant.withOpacity(0.4),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 54,
                interval: (maxY - minY) / 4,
                getTitlesWidget: (value, meta) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Text(
                      Fmt.number(value),
                      style: TextStyle(
                        fontSize: 10,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touched) => touched.map((s) {
                final idx = s.x.toInt();
                final p = points[idx];
                return LineTooltipItem(
                  '${Fmt.date(p.date)}\n${Fmt.money(p.equity, symbol: currency)}',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                );
              }).toList(),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.25,
              color: lineColor,
              barWidth: 2.5,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    lineColor.withOpacity(0.28),
                    lineColor.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
