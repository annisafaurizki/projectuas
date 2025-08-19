import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class PieChartWidget extends StatelessWidget {
  final Map<String, double> incomeExpenseData;

  const PieChartWidget({super.key, required this.incomeExpenseData});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(16),
      child: PieChart(
        PieChartData(
          sections: incomeExpenseData.entries.map((entry) {
            final total = incomeExpenseData.values.reduce((a, b) => a + b);
            final percentage = total > 0 ? (entry.value / total) * 100 : 0;
            return PieChartSectionData(
              value: entry.value,
              title: '${entry.key}\n${percentage.toStringAsFixed(1)}%',
              color: entry.key == 'Pemasukan' ? Colors.green : Colors.red,
              radius: 100,
              titleStyle: const TextStyle(fontSize: 12, fontFamily: 'ComicNeue', color: Colors.white),
            );
          }).toList(),
        ),
      ),
    );
  }
}