import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../cubit/starter_cubit.dart';
import '../../data/models/day_analysis.dart';
import '../../data/models/day_plan.dart';
import '../../data/models/daily_entry.dart';
import 'day_analysis_banner.dart';
import 'rise_level_picker.dart';
import 'smell_level_picker.dart';

class DayDetailForm extends StatefulWidget {
  const DayDetailForm({super.key, required this.entry, required this.cubit});

  final DailyEntry entry;
  final StarterCubit cubit;

  @override
  State<DayDetailForm> createState() => _DayDetailFormState();
}

class _DayDetailFormState extends State<DayDetailForm> {
  late final TextEditingController _noteController =
      TextEditingController(text: widget.entry.note);
  late final TextEditingController _hoursController =
      TextEditingController(text: widget.entry.hoursToRise?.toString() ?? '');

  @override
  void didUpdateWidget(covariant DayDetailForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entry.dayNumber != widget.entry.dayNumber) {
      _noteController.text = widget.entry.note ?? '';
      _hoursController.text = widget.entry.hoursToRise?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entry = widget.entry;
    final plan = dayPlanFor(entry.dayNumber);
    final analysis = analyzeDay(entry, plan);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(plan.title, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        for (var i = 0; i < plan.steps.length; i++)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
            value: entry.completedSteps.length > i ? entry.completedSteps[i] : false,
            title: Text(plan.steps[i]),
            onChanged: (_) => widget.cubit.toggleStep(dayNumber: entry.dayNumber, stepIndex: i),
          ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          width: double.infinity,
          child: Text(
            'Yang diharapkan: ${plan.whatToExpect}',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
        if (plan.expectation != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text('Naik berapa kali lipat?', style: theme.textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          RiseLevelPicker(
            value: entry.riseMultiplier,
            onChanged: (m) => widget.cubit.updateDay(dayNumber: entry.dayNumber, riseMultiplier: m),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Baunya seperti apa?', style: theme.textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          SmellLevelPicker(
            value: entry.smellLevel,
            onChanged: (s) => widget.cubit.updateDay(dayNumber: entry.dayNumber, smellLevel: s),
          ),
          if (plan.expectation!.maxHoursToRise != null) ...[
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _hoursController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Berapa jam sampai naik segitu?',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                final hours = double.tryParse(value);
                if (hours != null) {
                  widget.cubit.updateDay(dayNumber: entry.dayNumber, hoursToRise: hours);
                }
              },
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          DayAnalysisBanner(analysis: analysis),
        ],
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _noteController,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Catatan',
            hintText: 'Hal lain yang diperhatikan',
            border: OutlineInputBorder(),
          ),
          onChanged: (note) => widget.cubit.updateDay(dayNumber: entry.dayNumber, note: note),
        ),
      ],
    );
  }
}
