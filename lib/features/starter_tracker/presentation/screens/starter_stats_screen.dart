import 'package:flutter/material.dart';

import '../../../../core/icons/app_icons.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/starter_attempt.dart';

class StarterStatsScreen extends StatelessWidget {
  const StarterStatsScreen({super.key, required this.attempt});

  final StarterAttempt? attempt;

  int get _totalDays {
    final a = attempt!;
    if (a.readyToBakeDate != null) {
      return a.readyToBakeDate!.difference(a.startDate).inDays + 1;
    }
    final elapsed = DateUtils.dateOnly(DateTime.now()).difference(a.startDate).inDays + 1;
    return elapsed.clamp(1, a.days.length);
  }

  int get _streak {
    final fedDates = attempt!.days.where((d) => d.isDone).map((d) => d.date).toSet();
    var streak = 0;
    var cursor = DateUtils.dateOnly(DateTime.now());
    while (fedDates.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  @override
  Widget build(BuildContext context) {
    if (attempt == null) {
      return Center(
        child: Text(
          'Mulai starter dulu untuk melihat statistik.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Statistik', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: AppIcons.calendar,
                  label: 'Total Hari',
                  value: _totalDays,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _StatCard(
                  icon: AppIcons.fire,
                  label: 'Streak Feeding',
                  value: _streak,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statStyle = theme.extension<AppTypography>()?.statNumber;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(height: AppSpacing.sm),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value.toDouble()),
              duration: AppMotion.emphasized,
              curve: AppMotion.standardCurve,
              builder: (context, animatedValue, _) => Text(
                animatedValue.round().toString().padLeft(2, '0'),
                style: statStyle,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
