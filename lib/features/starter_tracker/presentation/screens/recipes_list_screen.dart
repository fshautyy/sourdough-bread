import 'package:flutter/material.dart';

import '../../../../core/icons/app_icons.dart';
import '../../../../core/painters/wheat_mark_painter.dart';
import '../../../../core/theme/app_spacing.dart';
import 'starter_guide_screen.dart';

class RecipesListScreen extends StatelessWidget {
  const RecipesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        _RecipeCard(
          leading: const WheatMark(size: 28),
          title: 'Resep Starter Sourdough',
          subtitle: 'Panduan 7 hari dari nol, lengkap dengan checklist harian dan tips.',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const StarterGuideScreen()),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _RecipeCard(
          leading: const Icon(AppIcons.calendar),
          title: 'Resep Roti Sourdough',
          subtitle: 'Segera hadir — menyusul setelah starter-nya siap.',
          enabled: false,
        ),
      ],
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({
    required this.leading,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.enabled = true,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: IconTheme(
                    data: IconThemeData(color: colorScheme.onPrimaryContainer),
                    child: leading,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (enabled) Icon(AppIcons.chevronRight, color: colorScheme.outline, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
