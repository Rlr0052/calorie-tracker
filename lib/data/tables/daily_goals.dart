import 'package:drift/drift.dart';

class DailyGoals extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get firebaseUid => text().withDefault(const Constant('local_user'))();
  RealColumn get caloriesGoal => real().nullable()();
  RealColumn get proteinGoal => real().nullable()();
  RealColumn get fatsGoal => real().nullable()();
  RealColumn get carbsGoal => real().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [{firebaseUid}];
}
