import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../data/models/smell_level.dart';

class SmellLevelPicker extends StatelessWidget {
  const SmellLevelPicker({super.key, required this.value, required this.onChanged});

  final SmellLevel? value;
  final ValueChanged<SmellLevel> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        for (final level in SmellLevel.values)
          ChoiceChip(
            label: Text(level.label),
            selected: value == level,
            onSelected: (_) => onChanged(level),
          ),
      ],
    );
  }
}
