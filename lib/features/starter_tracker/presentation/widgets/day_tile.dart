import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../../../../core/icons/app_icons.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../cubit/starter_cubit.dart';
import '../../data/models/daily_entry.dart';
import '../../data/models/day_plan.dart';
import 'day_detail_form.dart';
import 'rise_level_chip.dart';

class DayTile extends StatefulWidget {
  const DayTile({super.key, required this.entry, required this.cubit});

  final DailyEntry entry;
  final StarterCubit cubit;

  @override
  State<DayTile> createState() => _DayTileState();
}

class _DayTileState extends State<DayTile> {
  bool _expanded = false;
  bool _flash = false;

  @override
  void didUpdateWidget(covariant DayTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.entry.isDone && widget.entry.isDone) {
      setState(() => _flash = true);
      Future.delayed(AppMotion.standard, () {
        if (mounted) setState(() => _flash = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final entry = widget.entry;
    final unlocked = entry.isUnlocked;

    return AnimatedContainer(
      duration: AppMotion.standard,
      curve: AppMotion.standardCurve,
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: _flash ? colorScheme.secondaryContainer : colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Opacity(
        opacity: unlocked ? 1 : 0.45,
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              ListTile(
                onTap: unlocked ? () => setState(() => _expanded = !_expanded) : null,
                leading: Icon(
                  entry.isDone ? AppIcons.checkCircle : AppIcons.circleEmpty,
                  color: entry.isDone ? colorScheme.primary : colorScheme.outline,
                  size: 28,
                ).animate(target: entry.isDone ? 1 : 0).scale(
                      begin: const Offset(0.6, 0.6),
                      end: const Offset(1, 1),
                      duration: AppMotion.quick,
                      curve: AppMotion.emphasizedCurve,
                    ),
                title: Text('Hari ${entry.dayNumber}', style: theme.textTheme.titleMedium),
                subtitle: Text(DateFormat('EEE, d MMM', 'id_ID').format(entry.date)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (dayPlanFor(entry.dayNumber).expectation != null) ...[
                      RiseLevelChip(level: entry.riseLevel, dense: true),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                    if (unlocked)
                      AnimatedRotation(
                        turns: _expanded ? 0.25 : 0,
                        duration: AppMotion.quick,
                        child: Icon(AppIcons.chevronRight, size: 18, color: colorScheme.outline),
                      ),
                  ],
                ),
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox(width: double.infinity),
                secondChild: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: DayDetailForm(entry: entry, cubit: widget.cubit),
                ),
                crossFadeState:
                    _expanded && unlocked ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                duration: AppMotion.standard,
                sizeCurve: AppMotion.standardCurve,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
