import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:calorie_tracker/data/database.dart';
import 'package:calorie_tracker/models/scan_history.dart';

class MigrationHelper {
  static const String _migrationKey = 'db_migration_complete';
  static const String _legacyUid = 'legacy_user';

  static Future<void> migrateIfNeeded(AppDatabase db) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_migrationKey) == true) return;

    await _migrateUserProfile(db, prefs);
    await _migrateHistory(db, prefs);

    await prefs.setBool(_migrationKey, true);
  }

  static Future<void> _migrateUserProfile(
    AppDatabase db,
    SharedPreferences prefs,
  ) async {
    try {
      final age = prefs.getInt('user_age');
      final height = prefs.getDouble('user_height');
      final weight = prefs.getDouble('user_weight');

      if (age != null || height != null || weight != null) {
        await db.userDao.upsertUser(
          _legacyUid,
          UsersCompanion(
            age: Value(age),
            height: Value(height),
            weight: Value(weight),
          ),
        );
      }
    } catch (e) {
      print('Помилка міграції профілю: $e');
    }
  }

  static Future<void> _migrateHistory(
    AppDatabase db,
    SharedPreferences prefs,
  ) async {
    try {
      final jsonString = prefs.getString('scan_history');
      if (jsonString == null || jsonString.isEmpty) return;

      final jsonList = jsonDecode(jsonString) as List<dynamic>;
      for (final item in jsonList) {
        final scan = ScanHistory.fromJson(item as Map<String, dynamic>);
        await db.foodEntryDao.insertEntry(
          FoodEntriesCompanion(
            id: Value(scan.id),
            firebaseUid: const Value(_legacyUid),
            dishName: Value(scan.analysis.dishName),
            servingSize: Value(scan.analysis.estimatedServingSize),
            caloriesKcal: Value(scan.analysis.caloriesKcal),
            proteinG: Value(scan.analysis.proteinG),
            fatsG: Value(scan.analysis.fatsG),
            carbsG: Value(scan.analysis.carbsG),
            imagePath: Value(scan.imagePath),
            scanDate: Value(scan.scanDate),
          ),
        );
      }
    } catch (e) {
      print('Помилка міграції історії: $e');
    }
  }
}
