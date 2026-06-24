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
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:uuid/uuid.dart';

class VoiceInputPage extends StatefulWidget {
  const VoiceInputPage({super.key});

  @override
  State<VoiceInputPage> createState() => _VoiceInputPageState();
}

class _VoiceInputPageState extends State<VoiceInputPage>
    with SingleTickerProviderStateMixin {
  final stt.SpeechToText _speech = stt.SpeechToText();
  late final HistoryService _historyService;
  late final FoodAnalysisService _aiService;
  final Uuid _uuid = const Uuid();

  bool _isListening = false;
  bool _speechAvailable = false;
  bool _isAnalyzing = false;
  String _recognizedText = '';
  FoodAnalysis? _parsedAnalysis;
  String? _error;
  String _selectedMealType = 'lunch';

  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _historyService = context.read<HistoryService>();
    _aiService = context.read<FoodAnalysisService>();
    _selectedMealType = _autoDetectMealType();
    _initSpeech();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _speech.stop();
    super.dispose();
  }

  String _autoDetectMealType() {
    final hour = DateTime.now().hour;
    if (hour < 10) return 'breakfast';
    if (hour < 14) return 'lunch';
    if (hour < 18) return 'dinner';
    return 'dinner';
  }

  Future<void> _initSpeech() async {
    _speechAvailable = await _speech.initialize(
      onError: (error) {
        setState(() {
          _isListening = false;
          _error = 'Помилка розпізнавання: ${error.errorMsg}';
        });
        _pulseController.stop();
      },
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          setState(() => _isListening = false);
          _pulseController.stop();
        }
      },
    );
    setState(() {});
  }

  Future<void> _startListening() async {
    if (!_speechAvailable) {
      setState(() => _error = 'Розпізнавання мови недоступне на цьому пристрої');
      return;
    }

    setState(() {
      _recognizedText = '';
      _parsedAnalysis = null;
      _error = null;
      _isListening = true;
    });
    _pulseController.repeat(reverse: true);

    await _speech.listen(
      onResult: (result) {
        setState(() {
          _recognizedText = result.recognizedWords;
        });
        if (result.finalResult && _recognizedText.isNotEmpty) {
          _analyzeText();
        }
      },
      localeId: 'uk_UA',
      listenMode: stt.ListenMode.dictation,
    );
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    setState(() => _isListening = false);
    _pulseController.stop();

    if (_recognizedText.isNotEmpty) {
      _analyzeText();
    }
  }

  Future<void> _analyzeText() async {
    if (_recognizedText.isEmpty) return;

    setState(() {
      _isAnalyzing = true;
      _error = null;
    });

    try {
      final responseText = await _aiService.analyzeText(_recognizedText);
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
      appBar: const CustomAppBar(title: 'Голосовий ввід'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Інструкція
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: colors.activeElements.withValues(alpha: 0.15)),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.mic_none,
                    size: 32,
                    color: colors.activeElements,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Опишіть що ви з\'їли',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: colors.textMain,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Наприклад: "Два яйця, тост з маслом і каву з молоком"',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: colors.textLight,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Кнопка мікрофону
            Center(
              child: GestureDetector(
                onTap: _isAnalyzing
                    ? null
                    : (_isListening ? _stopListening : _startListening),
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final scale = _isListening
                        ? 1.0 + (_pulseController.value * 0.15)
                        : 1.0;
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: _isListening
                              ? Colors.red
                              : colors.activeElements,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: (_isListening
                                      ? Colors.red
                                      : colors.activeElements)
                                  .withValues(alpha: 0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Icon(
                          _isListening ? Icons.stop : Icons.mic,
                          color: Colors.white,
                          size: 44,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _isListening
                  ? 'Слухаю...'
                  : (_speechAvailable
                      ? 'Натисніть для запису'
                      : 'Мікрофон недоступний'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: _isListening ? Colors.red : colors.textLight,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),

            // Розпізнаний текст
            if (_recognizedText.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: colors.activeElements.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.format_quote,
                            size: 20, color: colors.activeElements),
                        const SizedBox(width: 8),
                        Text(
                          'Розпізнаний текст',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: colors.textLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _recognizedText,
                      style: TextStyle(
                        fontSize: 18,
                        color: colors.textMain,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),

            // Завантаження
            if (_isAnalyzing) ...[
              const SizedBox(height: 24),
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(
                      valueColor:
                          AlwaysStoppedAnimation<Color>(activeElements),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Аналізую за допомогою Gemini...',
                      style: TextStyle(
                          fontSize: 14, color: textLightColor),
                    ),
                  ],
                ),
              ),
            ],

            // Помилка
            if (_error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Colors.red, fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Результат
            if (_parsedAnalysis != null) ...[
              const SizedBox(height: 24),
              _buildResultCard(),
              const SizedBox(height: 16),
              _buildMealTypeSelector(),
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

  Widget _buildResultCard() {
    final colors = context.appColors;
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

  Widget _buildMealTypeSelector() {
    final colors = context.appColors;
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
