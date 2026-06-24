import 'package:calorie_tracker/constants/color_constants.dart';
import 'package:calorie_tracker/models/scan_history.dart';
import 'package:calorie_tracker/services/history_service.dart';
import 'package:calorie_tracker/UI/widgets/custom_app_bar.dart';
import 'package:calorie_tracker/UI/widgets/macro_nutrients_chart.dart';
import 'package:calorie_tracker/UI/widgets/macro_nutrients_bars.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late final HistoryService _historyService;
  List<ScanHistory> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _historyService = context.read<HistoryService>();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    final history = await _historyService.getHistory();
    setState(() {
      _history = history;
      _isLoading = false;
    });
  }

  Future<void> _deleteScan(String id) async {
    final success = await _historyService.deleteScan(id);
    if (success) {
      await _loadHistory();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Сканування видалено'),
            backgroundColor: successGreen,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _clearAllHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Очистити історію?'),
        content: const Text(
          'Ви впевнені, що хочете видалити всю історію сканувань?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Скасувати'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Видалити'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await _historyService.clearHistory();
      if (success) {
        await _loadHistory();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Історія очищена'),
              backgroundColor: successGreen,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    }
  }

  void _showScanDetails(ScanHistory scan) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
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
                          scan.formattedDate,
                          style: TextStyle(fontSize: 14, color: textLightColor),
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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildInfoCard(
                      title: 'Калорії',
                      value:
                          '${scan.analysis.caloriesKcal.toStringAsFixed(0)} ккал',
                      icon: Icons.local_fire_department,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoCard(
                            title: 'Білки',
                            value:
                                '${scan.analysis.proteinG.toStringAsFixed(1)} г',
                            icon: IconsaxPlusBold.info_circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildInfoCard(
                            title: 'Жири',
                            value:
                                '${scan.analysis.fatsG.toStringAsFixed(1)} г',
                            icon: IconsaxPlusBold.info_circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildInfoCard(
                            title: 'Вуглеводи',
                            value:
                                '${scan.analysis.carbsG.toStringAsFixed(1)} г',
                            icon: IconsaxPlusBold.info_circle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Діаграма
                    MacroNutrientsChart(analysis: scan.analysis),
                    const SizedBox(height: 24),
                    // Бари
                    MacroNutrientsBars(analysis: scan.analysis),
                    const SizedBox(height: 24),
                    // Порція
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: activeElements.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(IconsaxPlusBold.ruler, color: activeElements),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Розмір порції',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: textLightColor,
                                  ),
                                ),
                                Text(
                                  scan.analysis.estimatedServingSize,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: textMainColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: activeElements.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: activeElements, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: activeElements,
            ),
          ),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(fontSize: 12, color: textLightColor)),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(ScanHistory scan) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: activeElements.withOpacity(0.2), width: 1),
      ),
      child: Slidable(
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          children: [
            SlidableAction(
              onPressed: (_) => _deleteScan(scan.id),
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              icon: Icons.delete,
              label: 'Видалити',
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
          ],
        ),
        child: InkWell(
          onTap: () => _showScanDetails(scan),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: activeElements.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    IconsaxPlusBold.more_square,
                    color: activeElements,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        scan.analysis.dishName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: textMainColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        scan.formattedDate,
                        style: TextStyle(fontSize: 12, color: textLightColor),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: activeElements.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${scan.analysis.caloriesKcal.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: activeElements,
                        ),
                      ),
                      Text(
                        'ккал',
                        style: TextStyle(fontSize: 10, color: textLightColor),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right, color: textLightColor, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mainColor,
      appBar: CustomAppBar(
        title: 'Історія',
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _clearAllHistory,
              tooltip: 'Очистити історію',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _history.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Lottie.asset(
                    'assets/lottie/empty_box.json',
                    width: 180,
                    height: 180,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Історія порожня',
                    style: TextStyle(fontSize: 18, color: textLightColor),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Сканування будуть зберігатися тут',
                    style: TextStyle(fontSize: 14, color: textLightColor),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadHistory,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _history.length,
                itemBuilder: (context, index) {
                  return _buildHistoryItem(_history[index]);
                },
              ),
            ),
    );
  }
}
