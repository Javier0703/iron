import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:iron_mobile/core/theme/iron_theme.dart';

/// Data point for weight sparkline & evolution charts (display value already converted).
final class IronChartPoint {
  const IronChartPoint({
    required this.value,
    required this.label,
    required this.formattedValue,
    this.deltaLabel,
    this.contextLabel,
  });

  final double value;
  final String label;
  final String formattedValue;
  final String? deltaLabel;
  final String? contextLabel;
}

/// Compact `#D2F85E` Volt-Lime Bezier sparkline rendered inside the Profile Hero Card.
class IronSparkline extends StatelessWidget {
  const IronSparkline({
    required this.values,
    this.height = 54,
    super.key,
  });

  final List<double> values;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(
        painter: _IronSparklinePainter(values: values),
      ),
    );
  }
}

class _IronSparklinePainter extends CustomPainter {
  const _IronSparklinePainter({required this.values});

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) {
      return;
    }

    final pts = values.length == 1 ? <double>[values.first, values.first] : values;
    var minV = pts.reduce(math.min);
    var maxV = pts.reduce(math.max);
    if ((maxV - minV).abs() < 0.01) {
      minV -= 0.5;
      maxV += 0.5;
    }

    const padX = 6.0;
    const padY = 8.0;
    final usableW = math.max(1.0, size.width - padX * 2);
    final usableH = math.max(1.0, size.height - padY * 2);

    final offsets = <Offset>[];
    for (var i = 0; i < pts.length; i++) {
      final x = padX + (i / (pts.length - 1)) * usableW;
      final normY = (pts[i] - minV) / (maxV - minV);
      final y = padY + (1 - normY) * usableH;
      offsets.add(Offset(x, y));
    }

    final linePath = _buildSmoothPath(offsets);
    final areaPath = Path.from(linePath)
      ..lineTo(offsets.last.dx, size.height)
      ..lineTo(offsets.first.dx, size.height)
      ..close();

    final areaPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          IronColors.heroLimeTintBorder,
          IronColors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(areaPath, areaPaint);

    final strokePaint = Paint()
      ..color = IronColors.accentLime
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linePath, strokePaint);

    final last = offsets.last;
    canvas.drawCircle(
      last,
      7,
      Paint()..color = IronColors.heroLimeGlow,
    );
    canvas.drawCircle(
      last,
      4.2,
      Paint()..color = IronColors.accentLime,
    );
  }

  @override
  bool shouldRepaint(covariant _IronSparklinePainter oldDelegate) {
    return !_doubleListsEqual(oldDelegate.values, values);
  }
}

/// Interactive line chart for Weight Evolution with gridlines, optional goal dashed line,
/// Y/X axis labels (`.tabular`), and touch inspection tooltip.
class IronEvolutionLineChart extends StatefulWidget {
  const IronEvolutionLineChart({
    required this.points,
    this.goalValue,
    this.goalLabel,
    this.height = 196,
    super.key,
  });

  final List<IronChartPoint> points;
  final double? goalValue;
  final String? goalLabel;
  final double height;

  @override
  State<IronEvolutionLineChart> createState() => _IronEvolutionLineChartState();
}

class _IronEvolutionLineChartState extends State<IronEvolutionLineChart> {
  int? _selectedIndex;

  @override
  void didUpdateWidget(covariant IronEvolutionLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedIndex != null && _selectedIndex! >= widget.points.length) {
      _selectedIndex = null;
    }
  }

  void _selectAt(Offset localPosition, double width) {
    if (widget.points.isEmpty) {
      return;
    }
    const leftPad = 42.0;
    const rightPad = 14.0;
    final usableW = math.max(1.0, width - leftPad - rightPad);
    final relX = (localPosition.dx - leftPad).clamp(0.0, usableW);
    if (widget.points.length == 1) {
      setState(() => _selectedIndex = 0);
      return;
    }
    final ratio = relX / usableW;
    final idx =
        (ratio * (widget.points.length - 1)).round().clamp(0, widget.points.length - 1);
    setState(() => _selectedIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.points.isEmpty) {
      return SizedBox(
        height: widget.height,
        child: const Center(
          child: Text(
            'Sin registros en este rango todavía.',
            style: IronTypography.bodySecondary,
          ),
        ),
      );
    }

    final selectedPoint =
        _selectedIndex != null ? widget.points[_selectedIndex!] : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: 36,
          child: selectedPoint == null
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Toca un punto para ver el detalle',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: IronTypography.bodySecondary.copyWith(fontSize: 11.5),
                      ),
                    ),
                    if (widget.goalLabel != null) ...<Widget>[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: IronColors.tintOlive,
                          borderRadius: IronRadii.pillBorder,
                          border: Border.all(color: IronColors.borderChipOlive),
                        ),
                        child: Text(
                          widget.goalLabel!,
                          style: IronTypography.labelCompact.tabular.copyWith(
                            fontSize: 11,
                            color: IronColors.accentOlive,
                          ),
                        ),
                      ),
                    ],
                  ],
                )
              : Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: const BoxDecoration(
                    color: IronColors.hero,
                    borderRadius: IronRadii.pillBorder,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '${selectedPoint.formattedValue} · ${selectedPoint.label}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IronTypography.labelCompact.tabular.copyWith(
                            color: IronColors.accentLime,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      if (selectedPoint.deltaLabel != null) ...<Widget>[
                        const SizedBox(width: 8),
                        Text(
                          selectedPoint.deltaLabel!,
                          style: IronTypography.labelCompact.tabular.copyWith(
                            color: IronColors.card,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (TapDownDetails d) =>
                  _selectAt(d.localPosition, constraints.maxWidth),
              onHorizontalDragUpdate: (DragUpdateDetails d) =>
                  _selectAt(d.localPosition, constraints.maxWidth),
              child: SizedBox(
                width: constraints.maxWidth,
                height: widget.height,
                child: CustomPaint(
                  painter: _IronEvolutionPainter(
                    points: widget.points,
                    goalValue: widget.goalValue,
                    selectedIndex: _selectedIndex,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _IronEvolutionPainter extends CustomPainter {
  const _IronEvolutionPainter({
    required this.points,
    required this.goalValue,
    required this.selectedIndex,
  });

  final List<IronChartPoint> points;
  final double? goalValue;
  final int? selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 42.0;
    const rightPad = 14.0;
    const topPad = 14.0;
    const bottomPad = 28.0;

    final chartW = math.max(1.0, size.width - leftPad - rightPad);
    final chartH = math.max(1.0, size.height - topPad - bottomPad);

    var minV = points.map((IronChartPoint p) => p.value).reduce(math.min);
    var maxV = points.map((IronChartPoint p) => p.value).reduce(math.max);
    if (goalValue != null) {
      minV = math.min(minV, goalValue!);
      maxV = math.max(maxV, goalValue!);
    }
    final span = math.max(1.2, (maxV - minV) * 1.25);
    final mid = (minV + maxV) / 2;
    minV = mid - span / 2;
    maxV = mid + span / 2;

    double yFor(double v) {
      final norm = (v - minV) / (maxV - minV);
      return topPad + (1 - norm.clamp(0.0, 1.0)) * chartH;
    }

    // Horizontal gridlines & Y-axis labels
    final gridPaint = Paint()
      ..color = IronColors.chartGridLine
      ..strokeWidth = 1;
    final yLabels = <double>[maxV, mid, minV];
    for (final v in yLabels) {
      final y = yFor(v);
      canvas.drawLine(Offset(leftPad, y), Offset(size.width - rightPad, y), gridPaint);

      final tp = TextPainter(
        text: TextSpan(
          text: v.toStringAsFixed(1),
          style: IronTypography.tabBarLabel.tabular.copyWith(
            fontSize: 10,
            color: IronColors.textSubtle,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(2, y - tp.height / 2));
    }

    // Optional dashed goal line
    if (goalValue != null) {
      final goalY = yFor(goalValue!);
      final dashPaint = Paint()
        ..color = IronColors.chartGoalLine
        ..strokeWidth = 1.4;
      const dashW = 5.0;
      const dashGap = 4.0;
      var x = leftPad;
      while (x < size.width - rightPad) {
        final endX = math.min(x + dashW, size.width - rightPad);
        canvas.drawLine(Offset(x, goalY), Offset(endX, goalY), dashPaint);
        x += dashW + dashGap;
      }
    }

    final offsets = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? leftPad + chartW / 2
          : leftPad + (i / (points.length - 1)) * chartW;
      offsets.add(Offset(x, yFor(points[i].value)));
    }

    if (offsets.length >= 2) {
      final linePath = _buildSmoothPath(offsets);
      final areaPath = Path.from(linePath)
        ..lineTo(offsets.last.dx, topPad + chartH)
        ..lineTo(offsets.first.dx, topPad + chartH)
        ..close();

      final areaPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            IronColors.tintOlive,
            IronColors.transparent,
          ],
        ).createShader(Rect.fromLTWH(leftPad, topPad, chartW, chartH));
      canvas.drawPath(areaPath, areaPaint);

      canvas.drawPath(
        linePath,
        Paint()
          ..color = IronColors.hero
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Guide line for selected index
    if (selectedIndex != null && selectedIndex! < offsets.length) {
      final sel = offsets[selectedIndex!];
      canvas.drawLine(
        Offset(sel.dx, topPad),
        Offset(sel.dx, topPad + chartH),
        Paint()
          ..color = IronColors.chartTooltipLine
          ..strokeWidth = 1.2,
      );
    }

    // Data point dots
    for (var i = 0; i < offsets.length; i++) {
      final pt = offsets[i];
      final isSel = i == selectedIndex;
      if (isSel) {
        canvas.drawCircle(pt, 7.5, Paint()..color = IronColors.accentLime);
        canvas.drawCircle(pt, 4.2, Paint()..color = IronColors.hero);
      } else {
        canvas.drawCircle(pt, 4.0, Paint()..color = IronColors.card);
        canvas.drawCircle(
          pt,
          4.0,
          Paint()
            ..color = IronColors.hero
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
      }
    }

    // X-axis first / middle / last date labels
    final xIndices = <int>{
      0,
      if (points.length > 2) points.length ~/ 2,
      if (points.length > 1) points.length - 1,
    }.toList()
      ..sort();

    for (final idx in xIndices) {
      final tp = TextPainter(
        text: TextSpan(
          text: points[idx].label,
          style: IronTypography.tabBarLabel.tabular.copyWith(
            fontSize: 10,
            color: IronColors.textSubtle,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final centerX = offsets[idx].dx - tp.width / 2;
      final clampedX = centerX.clamp(leftPad, size.width - rightPad - tp.width);
      tp.paint(canvas, Offset(clampedX, size.height - tp.height - 2));
    }
  }

  @override
  bool shouldRepaint(covariant _IronEvolutionPainter oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.goalValue != goalValue ||
        oldDelegate.points != points;
  }
}

Path _buildSmoothPath(List<Offset> offsets) {
  final path = Path()..moveTo(offsets.first.dx, offsets.first.dy);
  for (var i = 0; i < offsets.length - 1; i++) {
    final p0 = offsets[i];
    final p1 = offsets[i + 1];
    final ctrlX = (p0.dx + p1.dx) / 2;
    path.cubicTo(ctrlX, p0.dy, ctrlX, p1.dy, p1.dx, p1.dy);
  }
  return path;
}

bool _doubleListsEqual(List<double> a, List<double> b) {
  if (identical(a, b)) {
    return true;
  }
  if (a.length != b.length) {
    return false;
  }
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}
