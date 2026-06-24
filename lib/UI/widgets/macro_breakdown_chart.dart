import 'package:calorie_tracker/constants/color_constants.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class MacroBreakdownChart extends StatelessWidget {
  final double avgProtein;
  final double avgFats;
  final double avgCarbs;

  const MacroBreakdownChart({
    super.key,
    required this.avgProtein,
    required this.avgFats,
    required this.avgCarbs,
  });

  static const _proteinColor = Color(0xFF4CAF50);
  static const _fatsColor = Color(0xFFFF9800);
  static const _carbsColor = Color(0xFF2196F3);

  @override
  Widget build(BuildContext context) {
    final total = avgProtein + avgFats + avgCarbs;
    if (total == 0) return const SizedBox.shrink();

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
            'Середні макронутрієнти',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textMainColor,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 180,
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 50,
                sections: [
                  PieChartSectionData(
                    value: avgProtein,
                    color: _proteinColor,
                    radius: 35,
                    showTitle: false,
                  ),
                  PieChartSectionData(
                    value: avgFats,
                    color: _fatsColor,
                    radius: 35,
                    showTitle: false,
                  ),
                  PieChartSectionData(
                    value: avgCarbs,
                    color: _carbsColor,
                    radius: 35,
                    showTitle: false,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildLegendItem(
                'Білки',
                '${avgProtein.toStringAsFixed(1)} г',
                _proteinColor,
              ),
              _buildLegendItem(
                'Жири',
                '${avgFats.toStringAsFixed(1)} г',
                _fatsColor,
              ),
              _buildLegendItem(
                'Вуглеводи',
                '${avgCarbs.toStringAsFixed(1)} г',
                _carbsColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, String value, Color color) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: textLightColor),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: textMainColor,
          ),
        ),
      ],
    );
  }
}
