import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'package:calorie_tracker/data/tables/users.dart';
import 'package:calorie_tracker/data/tables/food_entries.dart';
import 'package:calorie_tracker/data/tables/daily_goals.dart';
import 'package:calorie_tracker/data/daos/user_dao.dart';
import 'package:calorie_tracker/data/daos/food_entry_dao.dart';
import 'package:calorie_tracker/data/daos/daily_goals_dao.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [Users, FoodEntries, DailyGoals],
  daos: [UserDao, FoodEntryDao, DailyGoalsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase._() : super(_openConnection());

  static AppDatabase? _instance;

  static AppDatabase get instance {
    _instance ??= AppDatabase._();
    return _instance!;
  }

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.addColumn(users, users.gender);
        }
        if (from < 3) {
          // Додаємо firebaseUid в users
          await m.addColumn(users, users.firebaseUid);
          // Замінюємо userId на firebaseUid в food_entries
          await m.addColumn(foodEntries, foodEntries.firebaseUid);
          // Замінюємо userId на firebaseUid в daily_goals
          await m.addColumn(dailyGoals, dailyGoals.firebaseUid);

          // Встановлюємо значення за замовчуванням для існуючих записів
          await customStatement(
            "UPDATE users SET firebase_uid = 'legacy_user' WHERE firebase_uid IS NULL OR firebase_uid = ''",
          );
          await customStatement(
            "UPDATE food_entries SET firebase_uid = 'legacy_user' WHERE firebase_uid IS NULL OR firebase_uid = ''",
          );
          await customStatement(
            "UPDATE daily_goals SET firebase_uid = 'legacy_user' WHERE firebase_uid IS NULL OR firebase_uid = ''",
          );
        }
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'calorie_tracker.db'));
    return NativeDatabase.createInBackground(file);
  });
}
