import 'package:calorie_tracker/data/database.dart';
import 'package:calorie_tracker/data/daos/food_entry_dao.dart';
import 'package:calorie_tracker/models/statistics_models.dart';

class StatisticsService {
  final FoodEntryDao _foodEntryDao;
  final String uid;

  StatisticsService(AppDatabase db, {required this.uid})
      : _foodEntryDao = db.foodEntryDao;

  Future<List<DailyCalorieSummary>> getDailyCalories(
    DateTime start,
    DateTime end,
  ) async {
    final entries = await _foodEntryDao.getEntriesByDateRange(uid, start, end);

    final dayMap = <DateTime, DailyCalorieSummary>{};

    for (final entry in entries) {
      final dayKey = DateTime(
        entry.scanDate.year,
        entry.scanDate.month,
        entry.scanDate.day,
      );

      final existing = dayMap[dayKey];
      if (existing != null) {
        dayMap[dayKey] = DailyCalorieSummary(
          date: dayKey,
          totalCalories: existing.totalCalories + entry.caloriesKcal,
          totalProtein: existing.totalProtein + entry.proteinG,
          totalFats: existing.totalFats + entry.fatsG,
          totalCarbs: existing.totalCarbs + entry.carbsG,
          mealCount: existing.mealCount + 1,
        );
      } else {
        dayMap[dayKey] = DailyCalorieSummary(
          date: dayKey,
          totalCalories: entry.caloriesKcal,
          totalProtein: entry.proteinG,
          totalFats: entry.fatsG,
          totalCarbs: entry.carbsG,
          mealCount: 1,
        );
      }
    }

    final result = <DailyCalorieSummary>[];
    var current = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day);

    while (!current.isAfter(endDay)) {
      result.add(dayMap[current] ?? DailyCalorieSummary(date: current));
      current = current.add(const Duration(days: 1));
    }

    return result;
  }

  Future<PeriodStatistics> getPeriodStatistics(
    DateTime start,
    DateTime end,
  ) async {
    final dailyData = await getDailyCalories(start, end);
    final activeDays = dailyData.where((d) => d.mealCount > 0).toList();

    if (activeDays.isEmpty) {
      return PeriodStatistics();
    }

    final totalCalories =
        activeDays.fold<double>(0, (s, d) => s + d.totalCalories);
    final totalProtein =
        activeDays.fold<double>(0, (s, d) => s + d.totalProtein);
    final totalFats =
        activeDays.fold<double>(0, (s, d) => s + d.totalFats);
    final totalCarbs =
        activeDays.fold<double>(0, (s, d) => s + d.totalCarbs);
    final totalMeals =
        activeDays.fold<int>(0, (s, d) => s + d.mealCount);

    final sorted = List<DailyCalorieSummary>.from(activeDays)
      ..sort((a, b) => a.totalCalories.compareTo(b.totalCalories));

    return PeriodStatistics(
      averageDailyCalories: totalCalories / activeDays.length,
      totalMeals: totalMeals,
      bestDay: sorted.last,
      worstDay: sorted.first,
      averageProtein: totalProtein / activeDays.length,
      averageFats: totalFats / activeDays.length,
      averageCarbs: totalCarbs / activeDays.length,
      daysWithEntries: activeDays.length,
    );
  }
}
