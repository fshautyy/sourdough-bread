import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/icons/app_icons.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../data/models/day_analysis.dart';

class DayAnalysisBanner extends StatelessWidget {
  const DayAnalysisBanner({super.key, required this.analysis});

  final DayAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (icon, background, foreground) = switch (analysis.verdict) {
      DayVerdict.belumAdaData => (
          AppIcons.calendar,
          colorScheme.surfaceContainerHighest,
          colorScheme.onSurfaceVariant,
        ),
      DayVerdict.sesuaiJadwal => (
          AppIcons.checkCircle,
          colorScheme.secondaryContainer,
          colorScheme.onSecondaryContainer,
        ),
      DayVerdict.masihDiBawahEkspektasi => (
          AppIcons.reset,
          colorScheme.surfaceContainerHighest,
          colorScheme.onSurfaceVariant,
        ),
      DayVerdict.sudahSiap => (AppIcons.fire, colorScheme.primary, colorScheme.onPrimary),
    };

    return Container(
      key: ValueKey(analysis.verdict),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: foreground, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              analysis.message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: AppMotion.standard).slideY(
          begin: 0.08,
          end: 0,
          duration: AppMotion.standard,
          curve: AppMotion.standardCurve,
        );
  }
}
