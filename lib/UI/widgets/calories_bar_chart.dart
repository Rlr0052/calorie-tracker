import 'package:calorie_tracker/constants/color_constants.dart';
import 'package:calorie_tracker/models/statistics_models.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class CaloriesBarChart extends StatelessWidget {
  final List<DailyCalorieSummary> data;
  final double? calorieGoal;
  final StatisticsPeriod period;

  const CaloriesBarChart({
    super.key,
    required this.data,
    this.calorieGoal,
    required this.period,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: activeElements.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Калорії по днях',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textMainColor,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: period == StatisticsPeriod.week
                ? _buildBarChart()
                : _buildLineChart(),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart() {
    final maxY = _calcMaxY();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            tooltipRoundedRadius: 8,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${rod.toY.toStringAsFixed(0)} ккал',
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= data.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    data[index].weekdayShort,
                    style: const TextStyle(
                      fontSize: 12,
                      color: textLightColor,
                    ),
                  ),
                );
              },
              reservedSize: 30,
            ),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        extraLinesData: calorieGoal != null
            ? ExtraLinesData(
                horizontalLines: [
                  HorizontalLine(
                    y: calorieGoal!,
                    color: Colors.red.withValues(alpha: 0.5),
                    strokeWidth: 2,
                    dashArray: [8, 4],
                    label: HorizontalLineLabel(
                      show: true,
                      alignment: Alignment.topRight,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                      labelResolver: (_) => 'Ціль',
                    ),
                  ),
                ],
              )
            : null,
        barGroups: data.asMap().entries.map((entry) {
          final isOverGoal =
              calorieGoal != null && entry.value.totalCalories > calorieGoal!;
          return BarChartGroupData(
            x: entry.key,
            barRods: [
              BarChartRodData(
                toY: entry.value.totalCalories,
                color: isOverGoal ? Colors.red : activeElements,
                width: 28,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLineChart() {
    final maxY = _calcMaxY();

    return LineChart(
      LineChartData(
        maxY: maxY,
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            tooltipRoundedRadius: 8,
            getTooltipItems: (spots) => spots
                .map((spot) => LineTooltipItem(
                      '${spot.y.toStringAsFixed(0)} ккал',
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ))
                .toList(),
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 5,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= data.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    data[index].formattedDate,
                    style: const TextStyle(
                      fontSize: 10,
                      color: textLightColor,
                    ),
                  ),
                );
              },
              reservedSize: 30,
            ),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        extraLinesData: calorieGoal != null
            ? ExtraLinesData(
                horizontalLines: [
                  HorizontalLine(
                    y: calorieGoal!,
                    color: Colors.red.withValues(alpha: 0.5),
                    strokeWidth: 2,
                    dashArray: [8, 4],
                  ),
                ],
              )
            : null,
        lineBarsData: [
          LineChartBarData(
            spots: data.asMap().entries.map((entry) {
              return FlSpot(
                entry.key.toDouble(),
                entry.value.totalCalories,
              );
            }).toList(),
            isCurved: true,
            curveSmoothness: 0.3,
            color: activeElements,
            barWidth: 3,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: activeElements.withValues(alpha: 0.1),
            ),
          ),
        ],
      ),
    );
  }

  double _calcMaxY() {
    double maxCal = data.fold<double>(
      0,
      (max, d) => d.totalCalories > max ? d.totalCalories : max,
    );
    if (calorieGoal != null && calorieGoal! > maxCal) {
      maxCal = calorieGoal!;
    }
    return (maxCal * 1.2).clamp(100, double.infinity);
  }
}
