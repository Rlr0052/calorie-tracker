import 'package:drift/drift.dart';
import 'package:calorie_tracker/data/database.dart';
import 'package:calorie_tracker/data/tables/daily_goals.dart';

part 'daily_goals_dao.g.dart';

@DriftAccessor(tables: [DailyGoals])
class DailyGoalsDao extends DatabaseAccessor<AppDatabase>
    with _$DailyGoalsDaoMixin {
  DailyGoalsDao(super.db);

  Future<DailyGoal?> getGoals(String uid) async {
    return (select(dailyGoals)..where((t) => t.firebaseUid.equals(uid)))
        .getSingleOrNull();
  }

  Stream<DailyGoal?> watchGoals(String uid) {
    return (select(dailyGoals)..where((t) => t.firebaseUid.equals(uid)))
        .watchSingleOrNull();
  }

  Future<void> upsertGoals(String uid, DailyGoalsCompanion goals) async {
    final existing = await getGoals(uid);
    if (existing != null) {
      await (update(dailyGoals)..where((t) => t.firebaseUid.equals(uid)))
          .write(goals);
    } else {
      await into(dailyGoals).insert(
        goals.copyWith(firebaseUid: Value(uid)),
      );
    }
  }

  Future<void> deleteGoals(String uid) async {
    await (delete(dailyGoals)..where((t) => t.firebaseUid.equals(uid))).go();
  }
}
