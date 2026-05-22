import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class PieBreakdownChart extends StatelessWidget {
  const PieBreakdownChart({super.key, required this.values});

  final Map<String, double> values;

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
            );
          }),
        ),
      ),
    );
  }
}
