import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class PieBreakdownChart extends StatelessWidget {
  const PieBreakdownChart({
    super.key,
    required this.values,
    this.baseColor = const Color(0xFF006A4E),
  });

  final Map<String, double> values;
  final Color baseColor;

  @override
  Widget build(BuildContext context) {
    final entries = values.entries.toList();
    return SizedBox(
      height: 180,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 30,
          sections: List.generate(entries.length, (i) {
            final e = entries[i];
            return PieChartSectionData(
              value: e.value <= 0 ? 0.1 : e.value,
              title: e.key.split(' ').first,
              radius: 46,
              color: Color.lerp(baseColor, Colors.white, i * 0.14)?.withValues(alpha: 0.96),
              titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11),
            );
          }),
        ),
      ),
    );
  }
}
