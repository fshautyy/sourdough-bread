import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/rise_level.dart';

Color riseLevelColor(BuildContext context, RiseLevel? level) {
  final colorScheme = Theme.of(context).colorScheme;
  final riseAccent =
      Theme.of(context).extension<AppTypography>()?.riseAccent ?? colorScheme.secondary;
  return switch (level) {
    null => colorScheme.surfaceContainerHighest,
    RiseLevel.rendah => colorScheme.surfaceContainerHighest,
    RiseLevel.sedang => riseAccent.withValues(alpha: 0.35),
    RiseLevel.tinggi => riseAccent,
  };
}

class RiseLevelChip extends StatelessWidget {
  const RiseLevelChip({super.key, required this.level, this.dense = false});

  final RiseLevel? level;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (level == null) {
      return Text(
        'Belum diisi',
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: colorScheme.onSurfaceVariant),
      );
    }

    final label = switch (level!) {
      RiseLevel.rendah => 'Rendah',
      RiseLevel.sedang => 'Sedang',
      RiseLevel.tinggi => 'Tinggi',
    };
    final color = riseLevelColor(context, level);
    final onColor = level == RiseLevel.tinggi ? colorScheme.onPrimary : colorScheme.onSurface;

    return Container(
      key: ValueKey(level),
      padding: EdgeInsets.symmetric(horizontal: dense ? 8 : 10, vertical: dense ? 2 : 4),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
      child: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: onColor, fontWeight: FontWeight.w700),
      ),
    ).animate().fadeIn(duration: AppMotion.quick).scale(
          begin: const Offset(0.85, 0.85),
          end: const Offset(1, 1),
          duration: AppMotion.quick,
          curve: AppMotion.emphasizedCurve,
        );
  }
}
