import 'package:calorie_tracker/constants/color_constants.dart';
import 'package:flutter/material.dart';

class MacroProgressBar extends StatelessWidget {
  final String label;
  final double consumed;
  final double goal;
  final Color color;

  const MacroProgressBar({
    super.key,
    required this.label,
    required this.consumed,
    required this.goal,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final progress = goal > 0 ? (consumed / goal).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textMainColor,
              ),
            ),
            Text(
              '${consumed.toStringAsFixed(1)} / ${goal.toStringAsFixed(0)} г',
              style: const TextStyle(
                fontSize: 13,
                color: textLightColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: color.withValues(alpha: 0.15),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
