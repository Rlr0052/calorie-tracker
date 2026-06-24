import 'dart:convert';

class FoodAnalysis {
  final String dishName;
  final String estimatedServingSize;
  final double caloriesKcal;
  final double proteinG;
  final double fatsG;
  final double carbsG;

  FoodAnalysis({
    required this.dishName,
    required this.estimatedServingSize,
    required this.caloriesKcal,
    required this.proteinG,
    required this.fatsG,
    required this.carbsG,
  });

  double get caloriesFromProtein => proteinG * 4;
  double get caloriesFromFats => fatsG * 9;
  double get caloriesFromCarbs => carbsG * 4;

  double get proteinPercentage =>
      caloriesKcal > 0 ? (caloriesFromProtein / caloriesKcal) * 100 : 0;
  double get fatsPercentage =>
      caloriesKcal > 0 ? (caloriesFromFats / caloriesKcal) * 100 : 0;
  double get carbsPercentage =>
      caloriesKcal > 0 ? (caloriesFromCarbs / caloriesKcal) * 100 : 0;

  factory FoodAnalysis.fromJson(Map<String, dynamic> json) {
    return FoodAnalysis(
      dishName: json['dish_name']?.toString() ?? 'Невідома страва',
      estimatedServingSize:
          json['estimated_serving_size']?.toString() ?? 'Невідомо',
      caloriesKcal: _parseDouble(json['calories_kcal']),
      proteinG: _parseDouble(json['protein_g']),
      fatsG: _parseDouble(json['fats_g']),
      carbsG: _parseDouble(json['carbs_g']),
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value.replaceAll(RegExp(r'[^\d.]'), '')) ?? 0.0;
    }
    return 0.0;
  }

  static FoodAnalysis? tryParseFromJsonString(String jsonString) {
    try {
      final jsonMatch = RegExp(
        r'\{[^{}]*(?:\{[^{}]*\}[^{}]*)*\}',
      ).firstMatch(jsonString);
      if (jsonMatch == null) return null;

      final jsonStr = jsonMatch.group(0);
      if (jsonStr == null) return null;

      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      return FoodAnalysis.fromJson(json);
    } catch (e) {
      return null;
    }
  }
}
