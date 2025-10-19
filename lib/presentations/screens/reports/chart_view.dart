import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:billingapp/core/constants/app_color.dart';
import 'package:billingapp/core/utils/matrix4_extensions.dart'; // Ensure this import

class SalesChart extends StatelessWidget {
  final Map<String, double> data;

  const SalesChart({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Ensure extension is in scope by referencing Matrix4
    Matrix4.identity(); // This line forces the extension to be loaded
    return BarChart(
      BarChartData(
        barGroups: data.entries.toList().asMap().entries.map((entry) {
          final index = entry.key;
          final value = entry.value.value;
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: value,
                color: AppColors.primary,
                width: 16,
              ),
            ],
          );
        }).toList(),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final month = data.keys.toList()[value.toInt()];
                return Text(month, style: const TextStyle(fontSize: 12));
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) => Text(
                value.toStringAsFixed(0),
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(show: false),
      ),
    );
  }
}