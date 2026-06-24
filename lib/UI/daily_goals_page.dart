import 'package:calorie_tracker/constants/color_constants.dart';
import 'package:calorie_tracker/services/daily_goals_service.dart';
import 'package:calorie_tracker/services/user_profile_service.dart';
import 'package:calorie_tracker/UI/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DailyGoalsPage extends StatefulWidget {
  const DailyGoalsPage({super.key});

  @override
  State<DailyGoalsPage> createState() => _DailyGoalsPageState();
}

class _DailyGoalsPageState extends State<DailyGoalsPage> {
  late final DailyGoalsService _goalsService;
  late final UserProfileService _profileService;

  double _calories = 2000;
  double _protein = 50;
  double _fats = 65;
  double _carbs = 250;
  String _selectedActivity = 'Помірна активність';
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _goalsService = context.read<DailyGoalsService>();
    _profileService = context.read<UserProfileService>();
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    final goals = await _goalsService.getGoals();
    if (goals != null) {
      setState(() {
        _calories = goals.caloriesGoal ?? 2000;
        _protein = goals.proteinGoal ?? 50;
        _fats = goals.fatsGoal ?? 65;
        _carbs = goals.carbsGoal ?? 250;
      });
    }
    setState(() => _isLoading = false);
  }

  Future<void> _calculateRecommended() async {
    final profile = await _profileService.loadProfile();
    if (!profile.isComplete) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Спочатку заповніть профіль (вік, зріст, вага, стать)'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    final multiplier = DailyGoalsService.activityLevels[_selectedActivity]!;
    final recommended = _goalsService.calculateRecommendedGoals(
      profile,
      activityMultiplier: multiplier,
    );

    if (recommended != null) {
      setState(() {
        _calories = recommended['calories']!;
        _protein = recommended['protein']!;
        _fats = recommended['fats']!;
        _carbs = recommended['carbs']!;
      });
    }
  }

  Future<void> _saveGoals() async {
    setState(() => _isSaving = true);
    try {
      await _goalsService.saveGoals(
        calories: _calories,
        protein: _protein,
        fats: _fats,
        carbs: _carbs,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Цілі збережено!'),
            backgroundColor: successGreen,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Помилка збереження'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: mainColor,
        appBar: const CustomAppBar(title: 'Щоденні цілі'),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: mainColor,
      appBar: const CustomAppBar(title: 'Щоденні цілі'),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 12),

            // Автоматичний розрахунок
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                    color: activeElements.withValues(alpha: 0.2), width: 1),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.calculate_outlined,
                            color: activeElements, size: 24),
                        SizedBox(width: 8),
                        Text(
                          'Автоматичний розрахунок',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: textMainColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'За формулою Міффліна-Сан Жеора',
                      style: TextStyle(fontSize: 12, color: textLightColor),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Рівень активності',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: textMainColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: activeElements.withValues(alpha: 0.3),
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedActivity,
                          isExpanded: true,
                          items: DailyGoalsService.activityLevels.keys
                              .map((level) => DropdownMenuItem(
                                    value: level,
                                    child: Text(level),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _selectedActivity = value);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _calculateRecommended,
                        icon: const Icon(Icons.auto_fix_high, size: 20),
                        label: const Text('Розрахувати'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: activeElements,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Слайдери
            _buildGoalSlider(
              title: 'Калорії',
              unit: 'ккал',
              value: _calories,
              min: 1000,
              max: 5000,
              divisions: 80,
              icon: Icons.local_fire_department,
              onChanged: (v) => setState(() => _calories = v.roundToDouble()),
            ),
            _buildGoalSlider(
              title: 'Білки',
              unit: 'г',
              value: _protein,
              min: 30,
              max: 300,
              divisions: 54,
              icon: Icons.fitness_center,
              color: const Color(0xFF4CAF50),
              onChanged: (v) => setState(() => _protein = v.roundToDouble()),
            ),
            _buildGoalSlider(
              title: 'Жири',
              unit: 'г',
              value: _fats,
              min: 20,
              max: 200,
              divisions: 36,
              icon: Icons.water_drop_outlined,
              color: const Color(0xFFFF9800),
              onChanged: (v) => setState(() => _fats = v.roundToDouble()),
            ),
            _buildGoalSlider(
              title: 'Вуглеводи',
              unit: 'г',
              value: _carbs,
              min: 50,
              max: 600,
              divisions: 55,
              icon: Icons.grain,
              color: const Color(0xFF2196F3),
              onChanged: (v) => setState(() => _carbs = v.roundToDouble()),
            ),

            const SizedBox(height: 12),

            // Зберегти
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveGoals,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: activeElements,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Зберегти цілі',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalSlider({
    required String title,
    required String unit,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required IconData icon,
    required ValueChanged<double> onChanged,
    Color color = activeElements,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: color.withValues(alpha: 0.2), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: textMainColor,
                        ),
                      ),
                      Text(
                        unit,
                        style:
                            const TextStyle(fontSize: 12, color: textLightColor),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    value.toStringAsFixed(0),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: color,
                inactiveTrackColor: color.withValues(alpha: 0.2),
                thumbColor: color,
                overlayColor: color.withValues(alpha: 0.1),
                thumbShape:
                    const RoundSliderThumbShape(enabledThumbRadius: 12),
                trackHeight: 5,
              ),
              child: Slider(
                value: value.clamp(min, max),
                min: min,
                max: max,
                divisions: divisions,
                onChanged: onChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
