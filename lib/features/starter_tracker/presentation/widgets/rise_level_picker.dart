import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';

const List<double> kRiseMultiplierOptions = [1.0, 1.5, 2.0, 3.0];

String labelForMultiplier(double multiplier) =>
    multiplier == 3.0 ? '3x+' : '${multiplier.toStringAsFixed(multiplier == multiplier.roundToDouble() ? 0 : 1)}x';

class RiseLevelPicker extends StatelessWidget {
  const RiseLevelPicker({super.key, required this.value, required this.onChanged});

  final double? value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        for (final multiplier in kRiseMultiplierOptions)
          ChoiceChip(
            label: Text(labelForMultiplier(multiplier)),
            selected: value == multiplier,
            onSelected: (_) => onChanged(multiplier),
          ),
      ],
    );
  }
}
