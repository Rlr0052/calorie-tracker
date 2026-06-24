import 'dart:math';
import 'package:calorie_tracker/constants/color_constants.dart';
import 'package:flutter/material.dart';

class CalorieProgressRing extends StatelessWidget {
  final double consumed;
  final double goal;

  const CalorieProgressRing({
    super.key,
    required this.consumed,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    final progress = goal > 0 ? (consumed / goal).clamp(0.0, 1.5) : 0.0;
    final remaining = (goal - consumed).clamp(0, goal);
    final isOverGoal = consumed > goal;

    final Color progressColor;
    if (isOverGoal) {
      progressColor = Colors.red;
    } else if (progress > 0.85) {
      progressColor = Colors.orange;
    } else {
      progressColor = activeElements;
    }

    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 180,
            height: 180,
            child: CustomPaint(
              painter: _RingPainter(
                progress: progress.clamp(0.0, 1.0),
                color: progressColor,
                backgroundColor: progressColor.withValues(alpha: 0.15),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                consumed.toStringAsFixed(0),
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: textMainColor,
                  letterSpacing: -1,
                ),
              ),
              Text(
                'з ${goal.toStringAsFixed(0)} ккал',
                style: const TextStyle(
                  fontSize: 14,
                  color: textLightColor,
                ),
              ),
              if (!isOverGoal && goal > 0)
                Text(
                  'Залишилось ${remaining.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: progressColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (isOverGoal)
                Text(
                  'Перевищено на ${(consumed - goal).toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color backgroundColor;

  _RingPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 14.0;

    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius - strokeWidth / 2, bgPaint);

    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      -pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
