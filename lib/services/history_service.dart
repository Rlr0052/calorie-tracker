import 'package:drift/drift.dart';
import 'package:calorie_tracker/data/database.dart';
import 'package:calorie_tracker/data/daos/food_entry_dao.dart';
import 'package:calorie_tracker/models/food_analysis.dart';
import 'package:calorie_tracker/models/scan_history.dart';

class HistoryService {
  final FoodEntryDao _foodEntryDao;
  final String uid;

  HistoryService(AppDatabase db, {required this.uid})
      : _foodEntryDao = db.foodEntryDao;

  Future<bool> addScan(ScanHistory scan) async {
    try {
      await _foodEntryDao.insertEntry(
        FoodEntriesCompanion(
          id: Value(scan.id),
          firebaseUid: Value(uid),
          dishName: Value(scan.analysis.dishName),
          servingSize: Value(scan.analysis.estimatedServingSize),
          caloriesKcal: Value(scan.analysis.caloriesKcal),
          proteinG: Value(scan.analysis.proteinG),
          fatsG: Value(scan.analysis.fatsG),
          carbsG: Value(scan.analysis.carbsG),
          imagePath: Value(scan.imagePath),
          scanDate: Value(scan.scanDate),
          mealType: Value(scan.mealType),
        ),
      );
      return true;
    } catch (e) {
      print('Помилка додавання сканування: $e');
      return false;
    }
  }

  Future<List<ScanHistory>> getHistory() async {
    try {
      final entries = await _foodEntryDao.getAllEntries(uid);
      return entries.map(_entryToScanHistory).toList();
    } catch (e) {
      print('Помилка завантаження історії: $e');
      return [];
    }
  }

  Stream<List<ScanHistory>> watchHistory() {
    return _foodEntryDao.watchAllEntries(uid).map(
      (entries) => entries.map(_entryToScanHistory).toList(),
    );
  }

  Future<bool> deleteScan(String id) async {
    try {
      await _foodEntryDao.deleteEntry(id);
      return true;
    } catch (e) {
      print('Помилка видалення сканування: $e');
      return false;
    }
  }

  Future<bool> clearHistory() async {
    try {
      await _foodEntryDao.deleteAllEntries(uid);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>> getStatistics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return _foodEntryDao.getStatistics(
      uid,
      startDate: startDate,
      endDate: endDate,
    );
  }

  ScanHistory _entryToScanHistory(FoodEntry entry) {
    return ScanHistory(
      id: entry.id,
      scanDate: entry.scanDate,
      analysis: FoodAnalysis(
        dishName: entry.dishName,
        estimatedServingSize: entry.servingSize,
        caloriesKcal: entry.caloriesKcal,
        proteinG: entry.proteinG,
        fatsG: entry.fatsG,
        carbsG: entry.carbsG,
      ),
      imagePath: entry.imagePath,
      mealType: entry.mealType,
    );
  }

  Future<void> updateMealType(String entryId, String mealType) async {
    await _foodEntryDao.updateMealType(entryId, mealType);
  }

  Stream<List<ScanHistory>> watchTodayEntries() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return _foodEntryDao.watchEntriesByDateRange(uid, start, end).map(
      (entries) => entries.map(_entryToScanHistory).toList(),
    );
  }
}
