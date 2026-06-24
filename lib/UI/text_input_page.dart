import 'package:calorie_tracker/constants/app_theme.dart';
import 'package:calorie_tracker/constants/color_constants.dart';
import 'package:calorie_tracker/models/food_analysis.dart';
import 'package:calorie_tracker/models/scan_history.dart';
import 'package:calorie_tracker/services/history_service.dart';
import 'package:calorie_tracker/UI/widgets/custom_app_bar.dart';
import 'package:calorie_tracker/UI/widgets/macro_nutrients_chart.dart';
import 'package:calorie_tracker/UI/widgets/macro_nutrients_bars.dart';
import 'package:calorie_tracker/services/ai_food_analysis_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class TextInputPage extends StatefulWidget {
  const TextInputPage({super.key});

  @override
  State<TextInputPage> createState() => _TextInputPageState();
}

class _TextInputPageState extends State<TextInputPage> {
  late final HistoryService _historyService;
  late final FoodAnalysisService _aiService;
  final Uuid _uuid = const Uuid();
  final _textController = TextEditingController();

  bool _isAnalyzing = false;
  FoodAnalysis? _parsedAnalysis;
  String? _error;
  String _selectedMealType = 'lunch';

  @override
  void initState() {
    super.initState();
    _historyService = context.read<HistoryService>();
    _aiService = context.read<FoodAnalysisService>();
    _selectedMealType = _autoDetectMealType();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  String _autoDetectMealType() {
    final hour = DateTime.now().hour;
    if (hour < 10) return 'breakfast';
    if (hour < 14) return 'lunch';
    if (hour < 18) return 'dinner';
    return 'dinner';
  }

  Future<void> _analyzeText() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isAnalyzing = true;
      _error = null;
      _parsedAnalysis = null;
    });

    try {
      final responseText = await _aiService.analyzeText(text);
      final parsed = FoodAnalysis.tryParseFromJsonString(responseText);

      setState(() {
        _parsedAnalysis = parsed;
        _isAnalyzing = false;
        if (parsed == null) {
          _error = 'Не вдалося розпізнати їжу. Спробуйте описати інакше.';
        }
      });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _error = 'Помилка аналізу: $e';
      });
    }
  }

  Future<void> _saveToHistory() async {
    if (_parsedAnalysis == null) return;

    final scan = ScanHistory(
      id: _uuid.v4(),
      scanDate: DateTime.now(),
      analysis: _parsedAnalysis!,
      mealType: _selectedMealType,
    );
    await _historyService.addScan(scan);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Збережено!'),
          backgroundColor: successGreen,
          duration: Duration(seconds: 2),
        ),
      );
      Navigator.pop(context);
    }
  }

  static const _mealTypes = {
    'breakfast': 'Сніданок',
    'lunch': 'Обід',
    'dinner': 'Вечеря',
    'snack': 'Перекус',
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const CustomAppBar(title: 'Текстовий ввід'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Поле вводу
            Container(
              decoration: BoxDecoration(
                color: colors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colors.activeElements.withValues(alpha: 0.2),
                ),
              ),
              child: TextField(
                controller: _textController,
                maxLines: 4,
                style: TextStyle(fontSize: 16, color: colors.textMain),
                decoration: InputDecoration(
                  hintText:
                      'Опишіть що ви з\'їли...\nНаприклад: "Два яйця, тост з маслом і каву з молоком"',
                  hintStyle: TextStyle(
                    color: colors.textLight,
                    fontSize: 14,
                  ),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 16, bottom: 48),
                    child: Icon(
                      Icons.edit_note,
                      color: colors.activeElements,
                    ),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(16),
                ),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _analyzeText(),
              ),
            ),
            const SizedBox(height: 16),

            // Кнопка аналізу
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isAnalyzing || _textController.text.trim().isEmpty
                    ? null
                    : _analyzeText,
                icon: _isAnalyzing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.auto_fix_high),
                label: Text(
                  _isAnalyzing ? 'Аналізую...' : 'Аналізувати',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.activeElements,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
              ),
            ),

            // Помилка
            if (_error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: Colors.red.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _error!,
                        style:
                            const TextStyle(color: Colors.red, fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Результат
            if (_parsedAnalysis != null) ...[
              const SizedBox(height: 24),
              _buildResultCard(colors),
              const SizedBox(height: 16),
              _buildMealTypeSelector(colors),
              const SizedBox(height: 16),
              MacroNutrientsChart(analysis: _parsedAnalysis!),
              const SizedBox(height: 16),
              MacroNutrientsBars(analysis: _parsedAnalysis!),
              const SizedBox(height: 24),
              SizedBox(
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _saveToHistory,
                  icon: const Icon(Icons.save),
                  label: const Text(
                    'Зберегти',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.activeElements,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(AppColors colors) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _parsedAnalysis!.dishName,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: colors.textMain,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _parsedAnalysis!.estimatedServingSize,
            style: TextStyle(fontSize: 14, color: colors.textLight),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B35).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.local_fire_department,
                    color: Color(0xFFFF6B35), size: 28),
                const SizedBox(width: 12),
                Text(
                  '${_parsedAnalysis!.caloriesKcal.toStringAsFixed(0)} ккал',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: colors.textMain,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMealTypeSelector(AppColors colors) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: _mealTypes.entries.map((entry) {
          final isSelected = _selectedMealType == entry.key;
          return GestureDetector(
            onTap: () => setState(() => _selectedMealType = entry.key),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? colors.activeElements
                    : colors.activeElements.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                entry.value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : colors.textMain,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
