// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_goals_dao.dart';

// ignore_for_file: type=lint
mixin _$DailyGoalsDaoMixin on DatabaseAccessor<AppDatabase> {
  $DailyGoalsTable get dailyGoals => attachedDatabase.dailyGoals;
  DailyGoalsDaoManager get managers => DailyGoalsDaoManager(this);
}

class DailyGoalsDaoManager {
  final _$DailyGoalsDaoMixin _db;
  DailyGoalsDaoManager(this._db);
  $$DailyGoalsTableTableManager get dailyGoals =>
      $$DailyGoalsTableTableManager(_db.attachedDatabase, _db.dailyGoals);
}
