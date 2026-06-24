import 'package:calorie_tracker/constants/color_constants.dart';
import 'package:calorie_tracker/models/statistics_models.dart';
import 'package:calorie_tracker/services/daily_goals_service.dart';
import 'package:calorie_tracker/services/statistics_service.dart';
import 'package:calorie_tracker/UI/widgets/calories_bar_chart.dart';
import 'package:calorie_tracker/UI/widgets/custom_app_bar.dart';
import 'package:calorie_tracker/UI/widgets/macro_breakdown_chart.dart';
import 'package:calorie_tracker/UI/widgets/period_selector.dart';
import 'package:calorie_tracker/UI/widgets/statistics_summary_cards.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  late final StatisticsService _statisticsService;
  late final DailyGoalsService _goalsService;

  StatisticsPeriod _selectedPeriod = StatisticsPeriod.week;
  List<DailyCalorieSummary> _dailyData = [];
  PeriodStatistics? _stats;
  double? _calorieGoal;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _statisticsService = context.read<StatisticsService>();
    _goalsService = context.read<DailyGoalsService>();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final now = DateTime.now();
    final days = _selectedPeriod == StatisticsPeriod.week ? 6 : 29;
    final start = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: days));
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59);

    final goals = await _goalsService.getGoals();
    final dailyData = await _statisticsService.getDailyCalories(start, end);
    final stats = await _statisticsService.getPeriodStatistics(start, end);

    if (mounted) {
      setState(() {
        _calorieGoal = goals?.caloriesGoal;
        _dailyData = dailyData;
        _stats = stats;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mainColor,
      appBar: const CustomAppBar(title: 'Статистика'),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(activeElements),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PeriodSelector(
                    selected: _selectedPeriod,
                    onChanged: (period) {
                      setState(() => _selectedPeriod = period);
                      _loadData();
                    },
                  ),
                  const SizedBox(height: 20),

                  if (_stats != null && _stats!.totalMeals == 0)
                    _buildEmptyState()
                  else ...[
                    CaloriesBarChart(
                      data: _dailyData,
                      calorieGoal: _calorieGoal,
                      period: _selectedPeriod,
                    ),
                    const SizedBox(height: 20),

                    if (_stats != null)
                      StatisticsSummaryCards(stats: _stats!),
                    const SizedBox(height: 20),

                    if (_stats != null)
                      MacroBreakdownChart(
                        avgProtein: _stats!.averageProtein,
                        avgFats: _stats!.averageFats,
                        avgCarbs: _stats!.averageCarbs,
                      ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Lottie.asset(
            'assets/lottie/empty_favourites.json',
            width: 180,
            height: 180,
          ),
          const SizedBox(height: 16),
          const Text(
            'Немає даних за цей період',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: textLightColor,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Скануйте їжу, щоб побачити статистику',
            style: TextStyle(fontSize: 14, color: textLightColor),
          ),
        ],
      ),
    );
  }
}
