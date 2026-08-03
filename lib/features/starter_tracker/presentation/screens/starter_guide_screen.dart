import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../data/models/day_plan.dart';

class _GuideSection {
  const _GuideSection(this.title, this.body);
  final String title;
  final String body;
}

const _sections = [
  _GuideSection(
    'Bahan',
    'Tepung terigu serbaguna (unbleached) atau whole wheat, air bersih tanpa klorin (air keran yang '
        'didiamkan semalaman juga bisa), toples kaca bersih, sendok/spatula, dan timbangan dapur (opsional '
        'tapi membantu konsistensi).',
  ),
  _GuideSection(
    'Rasio & Jadwal Feeding',
    'Feeding harian dengan buang sebagian starter lalu beri makan lagi. Kalau starter terlihat kurang '
        'aktif, coba rasio yang lebih tinggi seperti 1:4:4 (starter:tepung:air) untuk mendorong aktivitas.',
  ),
  _GuideSection(
    'Suhu',
    'Simpan toples di suhu 68–75°F (sekitar 20–24°C) untuk hasil terbaik. Suhu di luar rentang ini bisa '
        'membuat starter naik lebih lambat.',
  ),
  _GuideSection(
    'Tips Tracking',
    'Pakai karet gelang atau spidol dry-erase di sisi toples untuk menandai tinggi starter tiap kali '
        'selesai memberi makan — dari situ kelipatan naiknya bisa diperkirakan.',
  ),
  _GuideSection(
    'Penyimpanan & Pindah Kulkas',
    'Setelah starter dinyatakan siap (lolos tes hari ke-7), starter bisa disimpan di kulkas dan cukup '
        'diberi makan seminggu sekali.',
  ),
  _GuideSection(
    'Rekomendasi Toples',
    'Ball Wide-Mouth Mason Jar 32oz (murah, aman masuk dishwasher), Weck Tulip Jar 1L (tutup kaca, enak '
        'untuk feeding harian), Bormioli Rocco Fido Jar 1L (tutup engsel dengan gasket karet), atau starter '
        'kit khusus yang biasanya sudah termasuk strip termometer dan tutup breathable.',
  ),
];

class StarterGuideScreen extends StatelessWidget {
  const StarterGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Resep Starter Sourdough')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text('Rencana 7 Hari', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Ini yang dipakai tracker untuk checklist harian dan analisis kesiapan.',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final plan in kBaseDayPlans)
            Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                title: Text('Hari ${plan.dayNumber} — ${plan.title}', style: theme.textTheme.titleSmall),
                childrenPadding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                expandedAlignment: Alignment.centerLeft,
                children: [
                  for (final step in plan.steps)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('•  $step', style: theme.textTheme.bodySmall),
                    ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Yang diharapkan: ${plan.whatToExpect}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          for (final section in _sections) ...[
            Text(section.title, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(section.body, style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.lg),
          ],
          Divider(color: theme.colorScheme.outlineVariant),
          const SizedBox(height: AppSpacing.sm),
          Text('Sumber', style: theme.textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          SelectableText(
            'https://www.scratchcraftedmeals.com/recipes/how-to-make-a-sourdough-starter-from-scratch-and-what-jar-you-should-keep-it-in',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary),
          ),
        ],
      ),
    );
  }
}
