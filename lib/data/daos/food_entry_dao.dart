import 'package:drift/drift.dart';
import 'package:calorie_tracker/data/database.dart';
import 'package:calorie_tracker/data/tables/food_entries.dart';

part 'food_entry_dao.g.dart';

@DriftAccessor(tables: [FoodEntries])
class FoodEntryDao extends DatabaseAccessor<AppDatabase>
    with _$FoodEntryDaoMixin {
  FoodEntryDao(super.db);

  Future<void> insertEntry(FoodEntriesCompanion entry) async {
    await into(foodEntries).insert(entry);
  }

  Future<List<FoodEntry>> getAllEntries(String uid, {int? limit}) async {
    final query = select(foodEntries)
      ..where((t) => t.firebaseUid.equals(uid))
      ..orderBy([(t) => OrderingTerm.desc(t.scanDate)]);
    if (limit != null) {
      query.limit(limit);
    }
    return query.get();
  }

  Stream<List<FoodEntry>> watchAllEntries(String uid) {
    return (select(foodEntries)
          ..where((t) => t.firebaseUid.equals(uid))
          ..orderBy([(t) => OrderingTerm.desc(t.scanDate)]))
        .watch();
  }

  Future<void> deleteEntry(String entryId) async {
    await (delete(foodEntries)..where((t) => t.id.equals(entryId))).go();
  }

  Future<void> deleteAllEntries(String uid) async {
    await (delete(foodEntries)..where((t) => t.firebaseUid.equals(uid))).go();
  }

  Stream<List<FoodEntry>> watchEntriesByDateRange(
    String uid,
    DateTime start,
    DateTime end,
  ) {
    return (select(foodEntries)
          ..where(
            (t) =>
                t.firebaseUid.equals(uid) &
                t.scanDate.isBiggerOrEqualValue(start) &
                t.scanDate.isSmallerOrEqualValue(end),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.scanDate)]))
        .watch();
  }

  Future<void> updateMealType(String entryId, String mealType) async {
    await (update(foodEntries)..where((t) => t.id.equals(entryId)))
        .write(FoodEntriesCompanion(mealType: Value(mealType)));
  }

  Future<List<FoodEntry>> getEntriesByDateRange(
    String uid,
    DateTime start,
    DateTime end,
  ) async {
    return (select(foodEntries)
          ..where(
            (t) =>
                t.firebaseUid.equals(uid) &
                t.scanDate.isBiggerOrEqualValue(start) &
                t.scanDate.isSmallerOrEqualValue(end),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.scanDate)]))
        .get();
  }

  Future<Map<String, dynamic>> getStatistics(
    String uid, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final now = DateTime.now();
    final start = startDate ?? DateTime(now.year, now.month, now.day);
    final end = endDate ?? now;

    final entries = await getEntriesByDateRange(uid, start, end);

    double totalCalories = 0;
    double totalProtein = 0;
    double totalFats = 0;
    double totalCarbs = 0;

    for (final entry in entries) {
      totalCalories += entry.caloriesKcal;
      totalProtein += entry.proteinG;
      totalFats += entry.fatsG;
      totalCarbs += entry.carbsG;
    }

    return {
      'totalScans': entries.length,
      'totalCalories': totalCalories,
      'totalProtein': totalProtein,
      'totalFats': totalFats,
      'totalCarbs': totalCarbs,
      'averageCalories':
          entries.isNotEmpty ? totalCalories / entries.length : 0.0,
    };
  }
}
