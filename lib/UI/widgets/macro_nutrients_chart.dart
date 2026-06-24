import 'package:calorie_tracker/models/food_analysis.dart';
import 'package:calorie_tracker/constants/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class MacroNutrientsChart extends StatelessWidget {
  final FoodAnalysis analysis;

  const MacroNutrientsChart({super.key, required this.analysis});

  @override
  Widget build(BuildContext context) {
    final proteinCalories = analysis.caloriesFromProtein;
    final fatsCalories = analysis.caloriesFromFats;
    final carbsCalories = analysis.caloriesFromCarbs;
    final totalCaloriesFromMacros =
        proteinCalories + fatsCalories + carbsCalories;
    final totalCalories = analysis.caloriesKcal;

    if (totalCalories <= 0 || totalCaloriesFromMacros <= 0) {
      return const SizedBox.shrink();
    }

    final proteinPercentage = (proteinCalories / totalCaloriesFromMacros) * 100;
    final fatsPercentage = (fatsCalories / totalCaloriesFromMacros) * 100;
    final carbsPercentage = (carbsCalories / totalCaloriesFromMacros) * 100;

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
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            'Розподіл калорій',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textMainColor,
            ),
          ),
          const SizedBox(height: 42),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 60,
                sections: [
                  PieChartSectionData(
                    value: proteinCalories,
                    title: '${proteinPercentage.toStringAsFixed(1)}%',
                    color: const Color(0xFF4CAF50),
                    radius: 80,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    value: fatsCalories,
                    title: '${fatsPercentage.toStringAsFixed(1)}%',
                    color: const Color(0xFFFF9800),
                    radius: 80,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    value: carbsCalories,
                    title: '${carbsPercentage.toStringAsFixed(1)}%',
                    color: const Color(0xFF2196F3),
                    radius: 80,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildLegendItem(
                'Білки',
                analysis.proteinG,
                const Color(0xFF4CAF50),
              ),
              _buildLegendItem('Жири', analysis.fatsG, const Color(0xFFFF9800)),
              _buildLegendItem(
                'Вуглеводи',
                analysis.carbsG,
                const Color(0xFF2196F3),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, double value, Color color) {
    return Column(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: textLightColor),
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
    );
  }
}
