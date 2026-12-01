import 'package:flutter/material.dart';

import 'package:iron_mobile/core/theme/iron_theme.dart';

/// Official IRON vector logo (`116x30` aspect ratio):
/// pixelated dumbbell `I` in `#D2F85E` and beveled slanted `R O N` in `#FFFFFF`.
class IronBrandLogo extends StatelessWidget {
  const IronBrandLogo({
    this.width = 68,
    this.height = 18,
    super.key,
  });

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'IRON',
      image: true,
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _IronBrandLogoPainter(),
        ),
      ),
    );
  }
}

class _IronBrandLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 116.0, size.height / 30.0);

    final limePaint = Paint()
      ..color = IronColors.accentLime
      ..style = PaintingStyle.fill;

    final whitePaint = Paint()
      ..color = IronColors.card
      ..style = PaintingStyle.fill;

    // I: pixelated vertical dumbbell
    final iPath = Path()
      ..moveTo(5, 1)
      ..lineTo(17, 1)
      ..lineTo(17, 3.5)
      ..lineTo(20.5, 3.5)
      ..lineTo(20.5, 10.5)
      ..lineTo(16.5, 10.5)
      ..lineTo(16.5, 12.5)
      ..lineTo(14, 12.5)
      ..lineTo(14, 17.5)
      ..lineTo(16.5, 17.5)
      ..lineTo(16.5, 19.5)
      ..lineTo(20.5, 19.5)
      ..lineTo(20.5, 26.5)
      ..lineTo(17, 26.5)
      ..lineTo(17, 29)
      ..lineTo(5, 29)
      ..lineTo(5, 26.5)
      ..lineTo(1.5, 26.5)
      ..lineTo(1.5, 19.5)
      ..lineTo(5.5, 19.5)
      ..lineTo(5.5, 17.5)
      ..lineTo(8, 17.5)
      ..lineTo(8, 12.5)
      ..lineTo(5.5, 12.5)
      ..lineTo(5.5, 10.5)
      ..lineTo(1.5, 10.5)
      ..lineTo(1.5, 3.5)
      ..lineTo(5, 3.5)
      ..close();
    canvas.drawPath(iPath, limePaint);

    // R (evenOdd for inner counter)
    final rPath = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(28.5, 1)
      ..lineTo(47.5, 1)
      ..lineTo(53, 6.5)
      ..lineTo(51.8, 14.8)
      ..lineTo(46.8, 18.8)
      ..lineTo(51.8, 29)
      ..lineTo(42.5, 29)
      ..lineTo(38.2, 19.6)
      ..lineTo(35.2, 19.6)
      ..lineTo(33.9, 29)
      ..lineTo(25.2, 29)
      ..close()
      ..moveTo(36.7, 8)
      ..lineTo(35.9, 13.5)
      ..lineTo(42, 13.5)
      ..lineTo(44.2, 11.7)
      ..lineTo(44.5, 9.6)
      ..lineTo(42.8, 8)
      ..close();
    canvas.drawPath(rPath, whitePaint);

    // O (evenOdd for inner counter)
    final oPath = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(62.5, 1)
      ..lineTo(78.8, 1)
      ..lineTo(84.2, 6.5)
      ..lineTo(81.8, 23.5)
      ..lineTo(75.2, 29)
      ..lineTo(59, 29)
      ..lineTo(53.8, 23.5)
      ..lineTo(56.2, 6.5)
      ..close()
      ..moveTo(65, 8.2)
      ..lineTo(63.5, 10.2)
      ..lineTo(62.1, 20.1)
      ..lineTo(63.8, 21.8)
      ..lineTo(71.8, 21.8)
      ..lineTo(73.6, 20.1)
      ..lineTo(75, 10.2)
      ..lineTo(73.4, 8.2)
      ..close();
    canvas.drawPath(oPath, whitePaint);

    // N
    final nPath = Path()
      ..moveTo(89.2, 1)
      ..lineTo(97.8, 1)
      ..lineTo(104.2, 16.4)
      ..lineTo(106.4, 1)
      ..lineTo(114.6, 1)
      ..lineTo(110.7, 29)
      ..lineTo(102.2, 29)
      ..lineTo(95.7, 13.4)
      ..lineTo(93.5, 29)
      ..lineTo(85.3, 29)
      ..close();
    canvas.drawPath(nPath, whitePaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _IronBrandLogoPainter oldDelegate) => false;
}

/// Pure black `#000000` IRON brand pill with optional leading back arrow.
class IronBrandPill extends StatefulWidget {
  const IronBrandPill({
    this.showBackArrow = false,
    this.onTap,
    this.semanticLabel,
    super.key,
  });

  final bool showBackArrow;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<IronBrandPill> createState() => _IronBrandPillState();
}

class _IronBrandPillState extends State<IronBrandPill> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final pill = AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: IronMotion.tap,
      curve: IronMotion.masterCurve,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: IronColors.brandBlack,
          borderRadius: IronRadii.pillBorder,
        ),
        child: SizedBox(
          height: IronSpacing.brandPillHeight,
          child: Padding(
            padding: EdgeInsets.only(
              left: widget.showBackArrow ? 14 : 18,
              right: 18,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (widget.showBackArrow) ...<Widget>[
                  const Icon(
                    Icons.arrow_back_rounded,
                    size: 16,
                    color: IronColors.card,
                  ),
                  const SizedBox(width: 8),
                ],
                const IronBrandLogo(),
              ],
            ),
          ),
        ),
      ),
    );

    if (widget.onTap == null) {
      return pill;
    }

    return Semantics(
      button: true,
      label: widget.semanticLabel ?? 'IRON',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: pill,
      ),
    );
  }
}

/// Monochrome Apple mark painted natively without SVG dependencies.
class AppleBrandIcon extends StatelessWidget {
  const AppleBrandIcon({
    this.size = 18,
    this.color = IronColors.card,
    super.key,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _AppleMarkPainter(color: color)),
    );
  }
}

class _AppleMarkPainter extends CustomPainter {
  const _AppleMarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24.0, size.height / 24.0);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final body = Path()
      ..moveTo(16.365, 1.43)
      ..cubicTo(16.365, 2.57, 15.95, 3.64, 15.17, 4.53)
      ..cubicTo(14.33, 5.49, 13.15, 6.08, 12.01, 5.99)
      ..cubicTo(11.96, 4.91, 12.46, 3.74, 13.22, 2.94)
      ..cubicTo(14.03, 2.09, 15.29, 1.47, 16.365, 1.43)
      ..close()
      ..moveTo(20.65, 17.34)
      ..cubicTo(20.18, 18.42, 19.62, 19.41, 18.92, 20.38)
      ..cubicTo(17.99, 21.66, 17.07, 22.94, 15.72, 22.96)
      ..cubicTo(14.43, 22.99, 14.03, 22.21, 12.49, 22.21)
      ..cubicTo(10.95, 22.21, 10.51, 22.94, 9.29, 22.99)
      ..cubicTo(7.92, 23.04, 6.89, 21.63, 5.95, 20.36)
      ..cubicTo(4.06, 17.78, 2.61, 13.08, 4.56, 9.72)
      ..cubicTo(5.52, 8.05, 7.25, 6.99, 9.13, 6.96)
      ..cubicTo(10.39, 6.94, 11.58, 7.81, 12.35, 7.81)
      ..cubicTo(13.12, 7.81, 14.57, 6.76, 16.09, 6.91)
      ..cubicTo(16.73, 6.94, 18.51, 7.17, 19.65, 8.84)
      ..cubicTo(19.56, 8.9, 17.53, 10.08, 17.55, 12.56)
      ..cubicTo(17.58, 15.5, 20.12, 16.48, 20.15, 16.5)
      ..cubicTo(20.13, 16.57, 20.74, 17.13, 20.65, 17.34)
      ..close();

    canvas.drawPath(body, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AppleMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// 4-color Google `G` mark painted natively with official Google tokens.
class GoogleBrandIcon extends StatelessWidget {
  const GoogleBrandIcon({this.size = 18, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleMarkPainter()),
    );
  }
}

class _GoogleMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.21;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );

    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    // Red top arc
    canvas.drawArc(
      rect,
      -2.45,
      1.85,
      false,
      basePaint..color = IronColors.googleRed,
    );
    // Yellow left arc
    canvas.drawArc(
      rect,
      2.35,
      1.48,
      false,
      basePaint..color = IronColors.googleYellow,
    );
    // Green bottom arc
    canvas.drawArc(
      rect,
      0.55,
      1.80,
      false,
      basePaint..color = IronColors.googleGreen,
    );
    // Blue right arc
    canvas.drawArc(
      rect,
      -0.08,
      0.72,
      false,
      basePaint..color = IronColors.googleBlue,
    );

    // Horizontal Blue bar of 'G'
    final barPaint = Paint()
      ..color = IronColors.googleBlue
      ..style = PaintingStyle.fill;
    final barHeight = stroke * 0.92;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.50,
          (size.height - barHeight) / 2,
          size.width * 0.48,
          barHeight,
        ),
        Radius.circular(barHeight * 0.2),
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GoogleMarkPainter oldDelegate) => false;
}
