import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class JarIllustrationPainter extends CustomPainter {
  const JarIllustrationPainter({
    required this.jarColor,
    required this.starterColor,
    required this.bubbleColor,
    this.bubbleProgress = 0,
  });

  final Color jarColor;
  final Color starterColor;
  final Color bubbleColor;

  final double bubbleProgress;

  static const List<(double x, double y)> _bubbleSeeds = [
    (0.32, 0.92),
    (0.52, 0.78),
    (0.68, 0.9),
    (0.42, 0.62),
    (0.6, 0.55),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final jarRect = Rect.fromLTWH(w * 0.18, h * 0.26, w * 0.64, h * 0.64);
    final jarShape = RRect.fromRectAndCorners(
      jarRect,
      topLeft: Radius.circular(w * 0.05),
      topRight: Radius.circular(w * 0.05),
      bottomLeft: Radius.circular(w * 0.1),
      bottomRight: Radius.circular(w * 0.1),
    );

    final lidRect = Rect.fromLTWH(w * 0.24, h * 0.16, w * 0.52, h * 0.11);
    final lidShape = RRect.fromRectAndRadius(lidRect, Radius.circular(w * 0.02));
    canvas.drawRRect(lidShape, Paint()..color = jarColor);

    final fillTop = jarRect.top + jarRect.height * 0.4;
    final wave = math.sin(bubbleProgress * 2 * math.pi) * h * 0.012;
    final fillPath = Path()
      ..moveTo(jarRect.left, fillTop)
      ..quadraticBezierTo(
        jarRect.left + jarRect.width * 0.25,
        fillTop - h * 0.02 + wave,
        jarRect.left + jarRect.width * 0.5,
        fillTop + wave,
      )
      ..quadraticBezierTo(
        jarRect.left + jarRect.width * 0.75,
        fillTop + h * 0.02 + wave,
        jarRect.right,
        fillTop,
      )
      ..lineTo(jarRect.right, jarRect.bottom)
      ..lineTo(jarRect.left, jarRect.bottom)
      ..close();

    canvas.save();
    canvas.clipRRect(jarShape);
    canvas.drawRRect(jarShape, Paint()..color = jarColor.withValues(alpha: 0.08));
    canvas.drawPath(fillPath, Paint()..color = starterColor);

    for (var i = 0; i < _bubbleSeeds.length; i++) {
      final (bx, byBase) = _bubbleSeeds[i];
      final t = (bubbleProgress + i * 0.19) % 1.0;
      final by = byBase - t * 0.34;
      if (by < 0.42) continue;
      final opacity = (1 - t).clamp(0.0, 1.0) * 0.55;
      final radius = w * (0.014 + 0.008 * (i % 3));
      canvas.drawCircle(
        Offset(jarRect.left + jarRect.width * bx, jarRect.top + jarRect.height * by),
        radius,
        Paint()..color = bubbleColor.withValues(alpha: opacity),
      );
    }
    canvas.restore();

    canvas.drawRRect(
      jarShape,
      Paint()
        ..color = jarColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.024,
    );
  }

  @override
  bool shouldRepaint(covariant JarIllustrationPainter oldDelegate) =>
      oldDelegate.bubbleProgress != bubbleProgress ||
      oldDelegate.jarColor != jarColor ||
      oldDelegate.starterColor != starterColor ||
      oldDelegate.bubbleColor != bubbleColor;
}

class JarIllustration extends StatefulWidget {
  const JarIllustration({super.key, this.size = 96, this.animate = true});

  final double size;
  final bool animate;

  @override
  State<JarIllustration> createState() => _JarIllustrationState();
}

class _JarIllustrationState extends State<JarIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final colorScheme = Theme.of(context).colorScheme;
    final riseAccent =
        Theme.of(context).extension<AppTypography>()?.riseAccent ?? colorScheme.secondary;

    if (!widget.animate || reduceMotion) {
      return CustomPaint(
        size: Size.square(widget.size),
        painter: JarIllustrationPainter(
          jarColor: colorScheme.primary,
          starterColor: riseAccent,
          bubbleColor: colorScheme.onSurface,
          bubbleProgress: 0.5,
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => CustomPaint(
        size: Size.square(widget.size),
        painter: JarIllustrationPainter(
          jarColor: colorScheme.primary,
          starterColor: riseAccent,
          bubbleColor: colorScheme.onSurface,
          bubbleProgress: _controller.value,
        ),
      ),
    );
  }
}
