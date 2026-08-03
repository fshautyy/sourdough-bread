import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../cubit/starter_cubit.dart';
import '../../data/models/daily_entry.dart';
import '../../data/models/day_plan.dart';
import 'day_detail_form.dart';
import 'rise_level_chip.dart';

class DayGridCell extends StatelessWidget {
  const DayGridCell({super.key, required this.entry, required this.cubit});

  final DailyEntry entry;
  final StarterCubit cubit;

  void _openSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.lg,
        ),
        child: SingleChildScrollView(
          child: DayDetailForm(entry: entry, cubit: cubit),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final unlocked = entry.isUnlocked;
    final hasExpectation = dayPlanFor(entry.dayNumber).expectation != null;
    final color = hasExpectation
        ? riseLevelColor(context, entry.riseLevel)
        : (entry.isDone ? colorScheme.primaryContainer : colorScheme.surfaceContainerHighest);

    return Opacity(
      opacity: unlocked ? 1 : 0.35,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: unlocked ? () => _openSheet(context) : null,
        child: AnimatedContainer(
          key: ValueKey(entry.riseLevel),
          duration: AppMotion.standard,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
            border: entry.isDone ? Border.all(color: colorScheme.primary, width: 2) : null,
          ),
          alignment: Alignment.center,
          child: Text(
            '${entry.dayNumber}',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: (hasExpectation ? entry.riseLevel != null : entry.isDone)
                      ? colorScheme.onSurface
                      : colorScheme.onSurfaceVariant,
                ),
          ),
        ).animate().fadeIn(duration: AppMotion.quick),
      ),
    );
  }
}
