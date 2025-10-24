import "package:fl_chart/fl_chart.dart";
import "package:flutter/material.dart";

class ScoreFrequency {
  const ScoreFrequency({required this.bucketLabel, required this.count});
  final String bucketLabel;
  final int count;
}

class HeatmapChart extends StatelessWidget {
  const HeatmapChart({super.key, required this.data});

  final List<ScoreFrequency> data;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text('Sin datos'));
    }

    final maxCount = data.map((e) => e.count).fold<int>(0, (max, value) => value > max ? value : max);

    return BarChart(
      BarChartData(
        maxY: (maxCount * 1.2).clamp(5, double.infinity),
        gridData: const FlGridData(show: true),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= data.length) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  space: 8,
                  child: Text(data[index].bucketLabel, style: const TextStyle(fontSize: 9)),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < data.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: data[i].count.toDouble(),
                  color: Theme.of(context).colorScheme.tertiary,
                  width: 14,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            ),
        ],
      ),
    );
  }
}