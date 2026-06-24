import 'package:calorie_tracker/models/food_analysis.dart';
import 'package:calorie_tracker/constants/color_constants.dart';
import 'package:flutter/material.dart';

class MacroNutrientsBars extends StatelessWidget {
  final FoodAnalysis analysis;

  const MacroNutrientsBars({super.key, required this.analysis});

  @override
  Widget build(BuildContext context) {
    const double recommendedProtein = 50.0;
    const double recommendedFats = 65.0;
    const double recommendedCarbs = 250.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Макронутрієнти',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textMainColor,
            ),
          ),
          const SizedBox(height: 20),
          _buildMacroBar(
            label: 'Білки',
            value: analysis.proteinG,
            maxValue: recommendedProtein,
            color: const Color(0xFF4CAF50),
            icon: Icons.fitness_center,
          ),
          const SizedBox(height: 16),
          _buildMacroBar(
            label: 'Жири',
            value: analysis.fatsG,
            maxValue: recommendedFats,
            color: const Color(0xFFFF9800),
            icon: Icons.water_drop,
          ),
          const SizedBox(height: 16),
          _buildMacroBar(
            label: 'Вуглеводи',
            value: analysis.carbsG,
            maxValue: recommendedCarbs,
            color: const Color(0xFF2196F3),
            icon: Icons.energy_savings_leaf,
          ),
        ],
      ),
    );
  }

  Widget _buildMacroBar({
    required String label,
    required double value,
    required double maxValue,
    required Color color,
    required IconData icon,
  }) {
    final percentage = maxValue > 0 ? (value / maxValue).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textMainColor,
                  ),
                ),
              ],
            ),
            Text(
              '${value.toStringAsFixed(1)}г',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: textMainColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: percentage,
            minHeight: 12,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${(percentage * 100).toStringAsFixed(0)}% від рекомендованої денної норми',
          style: const TextStyle(fontSize: 11, color: textLightColor),
        ),
      ],
    );
  }
}
