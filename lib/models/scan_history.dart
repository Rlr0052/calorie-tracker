import 'package:calorie_tracker/models/food_analysis.dart';

class ScanHistory {
  final String id;
  final DateTime scanDate;
  final FoodAnalysis analysis;
  final String? imagePath;
  final String? mealType;

  ScanHistory({
    required this.id,
    required this.scanDate,
    required this.analysis,
    this.imagePath,
    this.mealType,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'scanDate': scanDate.toIso8601String(),
      'analysis': {
        'dishName': analysis.dishName,
        'estimatedServingSize': analysis.estimatedServingSize,
        'caloriesKcal': analysis.caloriesKcal,
        'proteinG': analysis.proteinG,
        'fatsG': analysis.fatsG,
        'carbsG': analysis.carbsG,
      },
      'imagePath': imagePath,
    };
  }

  factory ScanHistory.fromJson(Map<String, dynamic> json) {
    return ScanHistory(
      id: json['id'] as String,
      scanDate: DateTime.parse(json['scanDate'] as String),
      analysis: FoodAnalysis(
        dishName: json['analysis']['dishName'] as String,
        estimatedServingSize:
            json['analysis']['estimatedServingSize'] as String,
        caloriesKcal: (json['analysis']['caloriesKcal'] as num).toDouble(),
        proteinG: (json['analysis']['proteinG'] as num).toDouble(),
        fatsG: (json['analysis']['fatsG'] as num).toDouble(),
        carbsG: (json['analysis']['carbsG'] as num).toDouble(),
      ),
      imagePath: json['imagePath'] as String?,
    );
  }

  String get formattedDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final scanDay = DateTime(scanDate.year, scanDate.month, scanDate.day);

    if (scanDay == today) {
      return 'Сьогодні, ${_formatTime(scanDate)}';
    } else if (scanDay == today.subtract(const Duration(days: 1))) {
      return 'Вчора, ${_formatTime(scanDate)}';
    } else {
      return '${_formatDate(scanDate)}, ${_formatTime(scanDate)}';
    }
  }

  String _formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;
    return '$day.$month.$year';
  }
}
