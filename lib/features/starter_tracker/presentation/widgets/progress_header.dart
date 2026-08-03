import 'package:flutter/material.dart';

import '../../../../core/icons/app_icons.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../data/models/starter_attempt.dart';
import '../../data/models/starter_status.dart';

class ProgressHeader extends StatelessWidget {
  const ProgressHeader({super.key, required this.attempt});

  final StarterAttempt attempt;

  int get _currentDayNumber {
    final today = DateUtils.dateOnly(DateTime.now());
    final elapsed = today.difference(DateUtils.dateOnly(attempt.startDate)).inDays + 1;
    return elapsed.clamp(1, attempt.days.length);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = attempt.days.length;
    final completed = attempt.days.where((d) => d.isDone).length;
    final progress = total == 0 ? 0.0 : completed / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Hari $_currentDayNumber dari $total',
                style: theme.textTheme.titleLarge,
              ),
            ),
            _StatusChip(status: attempt.status),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: AppMotion.standard,
            curve: AppMotion.standardCurve,
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 8,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '$completed dari $total hari sudah selesai',
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final StarterStatus status;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (label, icon) = switch (status) {
      StarterStatus.active => ('Aktif', AppIcons.fire),
      StarterStatus.readyToBake => ('Siap Dipanggang', AppIcons.checkCircle),
      StarterStatus.movedToFridge => ('Di Kulkas', AppIcons.snowflake),
    };
    return Chip(
      avatar: Icon(icon, size: 16, color: colorScheme.onSecondaryContainer),
      label: Text(label),
      labelStyle: Theme.of(context)
          .textTheme
          .labelLarge
          ?.copyWith(color: colorScheme.onSecondaryContainer),
      backgroundColor: colorScheme.secondaryContainer,
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }
}
