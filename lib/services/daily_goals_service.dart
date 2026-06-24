import 'package:drift/drift.dart';
import 'package:calorie_tracker/data/database.dart';
import 'package:calorie_tracker/data/daos/daily_goals_dao.dart';
import 'package:calorie_tracker/models/user_profile.dart';

class DailyGoalsService {
  final DailyGoalsDao _goalsDao;
  final String uid;

  DailyGoalsService(AppDatabase db, {required this.uid})
      : _goalsDao = db.dailyGoalsDao;

  Future<DailyGoal?> getGoals() async {
    return _goalsDao.getGoals(uid);
  }

  Stream<DailyGoal?> watchGoals() {
    return _goalsDao.watchGoals(uid);
  }

  Future<void> saveGoals({
    required double calories,
    required double protein,
    required double fats,
    required double carbs,
  }) async {
    await _goalsDao.upsertGoals(
      uid,
      DailyGoalsCompanion(
        caloriesGoal: Value(calories),
        proteinGoal: Value(protein),
        fatsGoal: Value(fats),
        carbsGoal: Value(carbs),
      ),
    );
  }

  /// Формула Міффліна-Сан Жеора
  Map<String, double>? calculateRecommendedGoals(
    UserProfile profile, {
    double activityMultiplier = 1.55,
  }) {
    if (profile.age == null ||
        profile.height == null ||
        profile.weight == null ||
        profile.gender == null) {
      return null;
    }

    final double bmr;
    if (profile.gender == 'male') {
      bmr = 10 * profile.weight! + 6.25 * profile.height! - 5 * profile.age! + 5;
    } else {
      bmr = 10 * profile.weight! + 6.25 * profile.height! - 5 * profile.age! - 161;
    }

    final tdee = bmr * activityMultiplier;
    final protein = 1.8 * profile.weight!;
    final fats = (tdee * 0.25) / 9;
    final proteinCalories = protein * 4;
    final fatsCalories = fats * 9;
    final carbs = (tdee - proteinCalories - fatsCalories) / 4;

    return {
      'calories': tdee.roundToDouble(),
      'protein': protein.roundToDouble(),
      'fats': fats.roundToDouble(),
      'carbs': carbs.roundToDouble(),
    };
  }

  static const Map<String, double> activityLevels = {
    'Сидячий': 1.2,
    'Легка активність': 1.375,
    'Помірна активність': 1.55,
    'Висока активність': 1.725,
    'Дуже висока': 1.9,
  };
}
