enum StatisticsPeriod { week, month }

class DailyCalorieSummary {
  final DateTime date;
  final double totalCalories;
  final double totalProtein;
  final double totalFats;
  final double totalCarbs;
  final int mealCount;

  DailyCalorieSummary({
    required this.date,
    this.totalCalories = 0,
    this.totalProtein = 0,
    this.totalFats = 0,
    this.totalCarbs = 0,
    this.mealCount = 0,
  });

  String get formattedDate {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month';
  }

  static const weekdaysUk = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Нд'];

  String get weekdayShort => weekdaysUk[date.weekday - 1];
}

class PeriodStatistics {
  final double averageDailyCalories;
  final int totalMeals;
  final DailyCalorieSummary? bestDay;
  final DailyCalorieSummary? worstDay;
  final double averageProtein;
  final double averageFats;
  final double averageCarbs;
  final int daysWithEntries;

  PeriodStatistics({
    this.averageDailyCalories = 0,
    this.totalMeals = 0,
    this.bestDay,
    this.worstDay,
    this.averageProtein = 0,
    this.averageFats = 0,
    this.averageCarbs = 0,
    this.daysWithEntries = 0,
  });
}
