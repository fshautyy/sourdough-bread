import 'package:flutter/material.dart';

class WheatMarkPainter extends CustomPainter {
  const WheatMarkPainter({required this.stalkColor, required this.kernelColor});

  final Color stalkColor;
  final Color kernelColor;

  static const int _kernelPairs = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final stalkPaint = Paint()
      ..color = stalkColor
      ..strokeWidth = w * 0.045
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.5, h * 0.97), Offset(w * 0.5, h * 0.08), stalkPaint);

    final kernelPaint = Paint()..color = kernelColor;
    for (var i = 0; i < _kernelPairs; i++) {
      final t = i / (_kernelPairs - 1);
      final y = h * 0.16 + t * h * 0.58;
      final spread = w * 0.17 * (1 - t * 0.25);
      _drawKernel(canvas, Offset(w * 0.5 - spread, y), w * 0.085, kernelPaint, -0.55);
      _drawKernel(canvas, Offset(w * 0.5 + spread, y - h * 0.045), w * 0.085, kernelPaint, 0.55);
    }
  }

  void _drawKernel(Canvas canvas, Offset center, double radius, Paint paint, double angle) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: radius * 2, height: radius * 3.1), paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant WheatMarkPainter oldDelegate) =>
      oldDelegate.stalkColor != stalkColor || oldDelegate.kernelColor != kernelColor;
}

class WheatMark extends StatelessWidget {
  const WheatMark({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return CustomPaint(
      size: Size.square(size),
      painter: WheatMarkPainter(
        stalkColor: colorScheme.primary,
        kernelColor: colorScheme.secondary,
      ),
    );
  }
}
