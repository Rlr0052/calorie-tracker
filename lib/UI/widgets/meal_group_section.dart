import 'package:calorie_tracker/constants/color_constants.dart';
import 'package:calorie_tracker/models/scan_history.dart';
import 'package:flutter/material.dart';

class MealGroupSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<ScanHistory> entries;
  final void Function(ScanHistory)? onTap;
  final void Function(ScanHistory)? onDelete;

  const MealGroupSection({
    super.key,
    required this.title,
    required this.icon,
    required this.entries,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final totalCalories = entries.fold<double>(
      0,
      (sum, e) => sum + e.analysis.caloriesKcal,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: activeElements.withValues(alpha: 0.15)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: activeElements.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: activeElements, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textMainColor,
                    ),
                  ),
                ),
                if (entries.isNotEmpty)
                  Text(
                    '${totalCalories.toStringAsFixed(0)} ккал',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: activeElements,
                    ),
                  ),
              ],
            ),
          ),
          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: textLightColor.withValues(alpha: 0.3),
                    style: BorderStyle.solid,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Немає записів',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: textLightColor),
                ),
              ),
            ),
          ...entries.map((entry) => InkWell(
                onTap: () => onTap?.call(entry),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: Colors.grey.withValues(alpha: 0.15),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          entry.analysis.dishName,
                          style: const TextStyle(
                            fontSize: 14,
                            color: textMainColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '${entry.analysis.caloriesKcal.toStringAsFixed(0)} ккал',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: textLightColor,
                        ),
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }
}
