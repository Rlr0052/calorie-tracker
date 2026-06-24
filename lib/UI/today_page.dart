import 'package:calorie_tracker/constants/color_constants.dart';
import 'package:calorie_tracker/data/database.dart';
import 'package:calorie_tracker/models/scan_history.dart';
import 'package:calorie_tracker/services/daily_goals_service.dart';
import 'package:calorie_tracker/services/history_service.dart';
import 'package:calorie_tracker/UI/daily_goals_page.dart';
import 'package:calorie_tracker/UI/widgets/calorie_progress_ring.dart';
import 'package:calorie_tracker/UI/widgets/macro_progress_bar.dart';
import 'package:calorie_tracker/UI/widgets/meal_group_section.dart';
import 'package:calorie_tracker/UI/widgets/custom_app_bar.dart';
import 'package:calorie_tracker/UI/widgets/macro_nutrients_chart.dart';
import 'package:calorie_tracker/UI/widgets/macro_nutrients_bars.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

class TodayPage extends StatefulWidget {
  const TodayPage({super.key});

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  late final HistoryService _historyService;
  late final DailyGoalsService _goalsService;

  @override
  void initState() {
    super.initState();
    _historyService = context.read<HistoryService>();
    _goalsService = context.read<DailyGoalsService>();
  }

  void _showScanDetails(ScanHistory scan) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey[200]!, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          scan.analysis.dishName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: textMainColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${scan.analysis.caloriesKcal.toStringAsFixed(0)} ккал • ${scan.analysis.estimatedServingSize}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: textLightColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    MacroNutrientsChart(analysis: scan.analysis),
                    const SizedBox(height: 24),
                    MacroNutrientsBars(analysis: scan.analysis),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, List<ScanHistory>> _groupByMealType(List<ScanHistory> entries) {
    final groups = <String, List<ScanHistory>>{
      'breakfast': [],
      'lunch': [],
      'dinner': [],
      'snack': [],
    };
    for (final entry in entries) {
      final type = entry.mealType ?? 'snack';
      (groups[type] ??= []).add(entry);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mainColor,
      appBar: CustomAppBar(
        title: 'Сьогодні',
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: textMainColor),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DailyGoalsPage()),
              );
            },
            tooltip: 'Налаштувати цілі',
          ),
        ],
      ),
      body: StreamBuilder<DailyGoal?>(
        stream: _goalsService.watchGoals(),
        builder: (context, goalsSnapshot) {
          final goals = goalsSnapshot.data;

          return StreamBuilder<List<ScanHistory>>(
            stream: _historyService.watchTodayEntries(),
            builder: (context, entriesSnapshot) {
              final entries = entriesSnapshot.data ?? [];

              double totalCalories = 0;
              double totalProtein = 0;
              double totalFats = 0;
              double totalCarbs = 0;

              for (final e in entries) {
                totalCalories += e.analysis.caloriesKcal;
                totalProtein += e.analysis.proteinG;
                totalFats += e.analysis.fatsG;
                totalCarbs += e.analysis.carbsG;
              }

              final mealGroups = _groupByMealType(entries);

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (goals == null) _buildNoGoalsCard(),

                    if (goals != null) ...[
                      // Кругова діаграма калорій
                      Center(
                        child: CalorieProgressRing(
                          consumed: totalCalories,
                          goal: goals.caloriesGoal ?? 2000,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Макронутрієнти
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: activeElements.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Макронутрієнти',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: textMainColor,
                              ),
                            ),
                            const SizedBox(height: 16),
                            MacroProgressBar(
                              label: 'Білки',
                              consumed: totalProtein,
                              goal: goals.proteinGoal ?? 50,
                              color: const Color(0xFF4CAF50),
                            ),
                            const SizedBox(height: 16),
                            MacroProgressBar(
                              label: 'Жири',
                              consumed: totalFats,
                              goal: goals.fatsGoal ?? 65,
                              color: const Color(0xFFFF9800),
                            ),
                            const SizedBox(height: 16),
                            MacroProgressBar(
                              label: 'Вуглеводи',
                              consumed: totalCarbs,
                              goal: goals.carbsGoal ?? 250,
                              color: const Color(0xFF2196F3),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Прийоми їжі
                    const Text(
                      'Прийоми їжі',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: textMainColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    MealGroupSection(
                      title: 'Сніданок',
                      icon: Icons.wb_sunny_outlined,
                      entries: mealGroups['breakfast']!,
                      onTap: _showScanDetails,
                    ),
                    MealGroupSection(
                      title: 'Обід',
                      icon: Icons.restaurant,
                      entries: mealGroups['lunch']!,
                      onTap: _showScanDetails,
                    ),
                    MealGroupSection(
                      title: 'Вечеря',
                      icon: Icons.nightlight_outlined,
                      entries: mealGroups['dinner']!,
                      onTap: _showScanDetails,
                    ),
                    MealGroupSection(
                      title: 'Перекус',
                      icon: Icons.cookie_outlined,
                      entries: mealGroups['snack']!,
                      onTap: _showScanDetails,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildNoGoalsCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: activeElements.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Lottie.asset(
            'assets/lottie/empty_notification.json',
            width: 150,
            height: 150,
          ),
          const SizedBox(height: 16),
          const Text(
            'Встановіть цілі КБЖВ',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textMainColor,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Налаштуйте денні цілі калорій та макронутрієнтів для відстеження прогресу',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: textLightColor),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DailyGoalsPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: activeElements,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Налаштувати цілі',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
