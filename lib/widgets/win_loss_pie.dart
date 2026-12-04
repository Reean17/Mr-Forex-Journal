import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Donut chart distribusi win / loss / breakeven.
class WinLossPie extends StatelessWidget {
  final int wins;
  final int losses;
  final int breakeven;
  final double size;

  const WinLossPie({
    super.key,
    required this.wins,
    required this.losses,
    this.breakeven = 0,
    this.size = 160,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = wins + losses + breakeven;
    if (total == 0) {
      return SizedBox(
        height: size,
        child: Center(
          child: Text('Belum ada trade selesai',
              style: TextStyle(color: scheme.onSurfaceVariant)),
        ),
      );
    }

    final sections = <PieChartSectionData>[];
    void add(int value, Color color, String label) {
      if (value <= 0) return;
      sections.add(PieChartSectionData(
        value: value.toDouble(),
        color: color,
        radius: 18,
        title: '$label\n${(value / total * 100).toStringAsFixed(0)}%',
        titleStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ));
    }

    add(wins, const Color(0xFF16A34A), 'Win');
    add(losses, const Color(0xFFDC2626), 'Loss');
    add(breakeven, const Color(0xFF64748B), 'BE');

    return SizedBox(
      height: size,
      child: PieChart(
        PieChartData(
          sections: sections,
          sectionsSpace: 2,
          centerSpaceRadius: 42,
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }
}
