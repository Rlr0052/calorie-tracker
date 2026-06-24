import 'package:drift/drift.dart';

class FoodEntries extends Table {
  TextColumn get id => text()();
  TextColumn get firebaseUid => text().withDefault(const Constant('local_user'))();
  TextColumn get dishName => text()();
  TextColumn get servingSize => text()();
  RealColumn get caloriesKcal => real()();
  RealColumn get proteinG => real()();
  RealColumn get fatsG => real()();
  RealColumn get carbsG => real()();
  TextColumn get imagePath => text().nullable()();
  DateTimeColumn get scanDate => dateTime()();
  TextColumn get mealType => text().nullable()();
  TextColumn get source =>
      text().withDefault(const Constant('scan'))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
