import 'package:calorie_tracker/constants/color_constants.dart';
import 'package:calorie_tracker/models/statistics_models.dart';
import 'package:flutter/material.dart';

class PeriodSelector extends StatelessWidget {
  final StatisticsPeriod selected;
  final ValueChanged<StatisticsPeriod> onChanged;

  const PeriodSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: activeElements.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          _buildOption('Тиждень', StatisticsPeriod.week),
          _buildOption('Місяць', StatisticsPeriod.month),
        ],
      ),
    );
  }

  Widget _buildOption(String label, StatisticsPeriod period) {
    final isSelected = selected == period;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(period),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? activeElements : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : textMainColor,
            ),
          ),
        ),
      ),
    );
  }
}
