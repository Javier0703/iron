import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:iron_mobile/core/theme/iron_theme.dart';

/// 4-arc segmented calorie progress ring matching `design/nutricion/nutricion/nutricion.html`.
class SegmentedCalorieRing extends StatelessWidget {
  const SegmentedCalorieRing({
    required this.progress,
    required this.percentageText,
    this.isOverGoal = false,
    this.size = 94,
    super.key,
  });

  /// Unclamped progress ratio (`totalKcal / targetKcal`); arc fill clamps to `0..1`.
  final double progress;
  final String percentageText;
  final bool isOverGoal;
  final double size;

  @override
  Widget build(BuildContext context) {
    final target = progress.isNaN || progress.isInfinite
        ? 0.0
        : progress.clamp(0.0, 1.0);

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: target),
        duration: IronMotion.ringFill,
        curve: IronMotion.masterCurve,
        builder: (BuildContext context, double animatedProgress, Widget? child) {
          return CustomPaint(
            painter: _SegmentedCalorieRingPainter(
              progress: animatedProgress,
              isOverGoal: isOverGoal,
            ),
            child: child,
          );
        },
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    percentageText,
                    style: IronTypography.heroCardTitle.tabular.copyWith(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      height: 1.05,
                      letterSpacing: -0.5,
                      color: IronColors.card,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'del objetivo',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: IronTypography.tabBarLabel.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: IronColors.textDarkMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentedCalorieRingPainter extends CustomPainter {
  const _SegmentedCalorieRingPainter({
    required this.progress,
    required this.isOverGoal,
  });

  final double progress;
  final bool isOverGoal;

  static const List<({double startDeg, double sweepDeg})> _segments =
      <({double startDeg, double sweepDeg})>[
    (startDeg: -125, sweepDeg: 70),
    (startDeg: -35, sweepDeg: 70),
    (startDeg: 55, sweepDeg: 70),
    (startDeg: 145, sweepDeg: 70),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 94.0) * 39.0;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = IronColors.trackDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = isOverGoal ? IronColors.macroFats : IronColors.accentLime
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < _segments.length; i++) {
      final seg = _segments[i];
      final startRad = _degToRad(seg.startDeg);
      final sweepRad = _degToRad(seg.sweepDeg);
      canvas.drawArc(rect, startRad, sweepRad, false, trackPaint);

      final segProgress = ((progress - i * 0.25) / 0.25).clamp(0.0, 1.0);
      if (segProgress > 0.01) {
        canvas.drawArc(
          rect,
          startRad,
          sweepRad * segProgress,
          false,
          fillPaint,
        );
      }
    }
  }

  double _degToRad(double deg) => deg * (math.pi / 180.0);

  @override
  bool shouldRepaint(covariant _SegmentedCalorieRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isOverGoal != isOverGoal;
  }
}
