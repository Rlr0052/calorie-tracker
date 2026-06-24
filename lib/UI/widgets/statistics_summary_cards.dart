import 'package:calorie_tracker/constants/color_constants.dart';
import 'package:calorie_tracker/models/statistics_models.dart';
import 'package:flutter/material.dart';

class StatisticsSummaryCards extends StatelessWidget {
  final PeriodStatistics stats;

  const StatisticsSummaryCards({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildCard(
                icon: Icons.local_fire_department,
                value: '${stats.averageDailyCalories.toStringAsFixed(0)}',
                unit: 'ккал',
                label: 'Середнє на день',
                color: const Color(0xFFFF6B35),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildCard(
                icon: Icons.restaurant,
                value: '${stats.totalMeals}',
                unit: '',
                label: 'Всього прийомів',
                color: activeElements,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildCard(
                icon: Icons.arrow_upward,
                value: stats.bestDay != null
                    ? '${stats.bestDay!.totalCalories.toStringAsFixed(0)}'
                    : '—',
                unit: stats.bestDay != null ? 'ккал' : '',
                label: stats.bestDay != null
                    ? 'Макс. (${stats.bestDay!.formattedDate})'
                    : 'Макс.',
                color: const Color(0xFF4CAF50),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildCard(
                icon: Icons.arrow_downward,
                value: stats.worstDay != null
                    ? '${stats.worstDay!.totalCalories.toStringAsFixed(0)}'
                    : '—',
                unit: stats.worstDay != null ? 'ккал' : '',
                label: stats.worstDay != null
                    ? 'Мін. (${stats.worstDay!.formattedDate})'
                    : 'Мін.',
                color: const Color(0xFFFF9800),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCard({
    required IconData icon,
    required String value,
    required String unit,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 4),
                Text(
                  unit,
                  style: TextStyle(
                    fontSize: 13,
                    color: color.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: textLightColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
