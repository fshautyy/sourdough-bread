import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/layout_breakpoints.dart';
import '../../../../core/icons/app_icons.dart';
import '../../../../core/painters/jar_illustration_painter.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../settings/cubit/settings_cubit.dart';
import '../../../settings/data/settings_repository.dart';
import '../../cubit/starter_cubit.dart';
import '../../cubit/starter_state.dart';
import '../../data/models/day_analysis.dart';
import '../../data/models/starter_attempt.dart';
import '../../data/models/starter_status.dart';
import '../widgets/day_analysis_banner.dart';
import '../widgets/day_detail_form.dart';
import '../widgets/day_grid_cell.dart';
import '../widgets/day_tile.dart';
import '../widgets/progress_header.dart';

class TrackerScreen extends StatefulWidget {
  const TrackerScreen({super.key, required this.attempt});

  final StarterAttempt attempt;

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  int? _selectedDayNumber;

  void _showReadyCelebration() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Hero(tag: 'starter-jar', child: JarIllustration(size: 100)),
            const SizedBox(height: AppSpacing.md),
            Text('Siap Dipanggang!', style: Theme.of(dialogContext).textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'Starter sudah rutin naik dan mulai berbau tangy — waktunya bikin roti.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Oke')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final attempt = widget.attempt;
    final cubit = context.read<StarterCubit>();
    final viewMode = context.watch<SettingsCubit>().state.viewMode;
    final isWide = MediaQuery.of(context).size.width >= kDesktopBreakpoint;
    final selectedEntry = attempt.days.firstWhere(
      (d) => d.dayNumber == _selectedDayNumber,
      orElse: () => attempt.days.firstWhere((d) => d.isUnlocked, orElse: () => attempt.days.first),
    );
    final latestAnalysis = latestAnalysisFor(attempt);

    return BlocListener<StarterCubit, StarterState>(
      listenWhen: (previous, current) =>
          previous.attempt?.status != StarterStatus.readyToBake &&
          current.attempt?.status == StarterStatus.readyToBake,
      listener: (context, state) => _showReadyCelebration(),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProgressHeader(attempt: attempt),
            const SizedBox(height: AppSpacing.md),
            if (attempt.status == StarterStatus.active) ...[
              DayAnalysisBanner(analysis: latestAnalysis),
              const SizedBox(height: AppSpacing.md),
            ],
            Row(
              children: [
                Expanded(
                  child: SegmentedButton<ViewMode>(
                    segments: const [
                      ButtonSegment(
                        value: ViewMode.list,
                        icon: Icon(AppIcons.listView),
                        label: Text('List'),
                      ),
                      ButtonSegment(
                        value: ViewMode.grid,
                        icon: Icon(AppIcons.gridView),
                        label: Text('Grid'),
                      ),
                    ],
                    selected: {viewMode},
                    onSelectionChanged: (selection) =>
                        context.read<SettingsCubit>().setViewMode(selection.first),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _DayCollection(
                            attempt: attempt,
                            viewMode: viewMode,
                            selectedDayNumber: selectedEntry.dayNumber,
                            onSelect: (day) => setState(() => _selectedDayNumber = day),
                            cubit: cubit,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          flex: 2,
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Hari ${selectedEntry.dayNumber}',
                                        style: Theme.of(context).textTheme.titleLarge),
                                    const SizedBox(height: AppSpacing.md),
                                    DayDetailForm(entry: selectedEntry, cubit: cubit),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : _DayCollection(
                      attempt: attempt,
                      viewMode: viewMode,
                      selectedDayNumber: selectedEntry.dayNumber,
                      onSelect: (day) => setState(() => _selectedDayNumber = day),
                      cubit: cubit,
                    ),
            ),
            const SizedBox(height: AppSpacing.sm),
            _ActionBar(
              attempt: attempt,
              cubit: cubit,
              readySuggested: latestAnalysis.verdict == DayVerdict.sudahSiap,
            ),
          ],
        ),
      ),
    );
  }
}

class _DayCollection extends StatelessWidget {
  const _DayCollection({
    required this.attempt,
    required this.viewMode,
    required this.selectedDayNumber,
    required this.onSelect,
    required this.cubit,
  });

  final StarterAttempt attempt;
  final ViewMode viewMode;
  final int selectedDayNumber;
  final ValueChanged<int> onSelect;
  final StarterCubit cubit;

  @override
  Widget build(BuildContext context) {
    if (viewMode == ViewMode.grid) {
      return GridView.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: kGridCellMaxExtent,
          mainAxisSpacing: AppSpacing.sm,
          crossAxisSpacing: AppSpacing.sm,
        ),
        itemCount: attempt.days.length,
        itemBuilder: (context, index) {
          final entry = attempt.days[index];
          return GestureDetector(
            onTap: () => onSelect(entry.dayNumber),
            child: DayGridCell(entry: entry, cubit: cubit),
          );
        },
      );
    }

    return ListView.builder(
      itemCount: attempt.days.length,
      itemBuilder: (context, index) {
        final entry = attempt.days[index];
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => onSelect(entry.dayNumber),
          child: DayTile(entry: entry, cubit: cubit),
        );
      },
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.attempt, required this.cubit, required this.readySuggested});

  final StarterAttempt attempt;
  final StarterCubit cubit;

  final bool readySuggested;

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Mulai ulang?'),
        content: const Text('Starter yang sedang berjalan akan dihapus dan tidak bisa dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Mulai Ulang'),
          ),
        ],
      ),
    );
    if (confirmed == true) cubit.resetStarter();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.standard,
      child: Row(
        key: ValueKey(attempt.status),
        children: [
          if (attempt.status == StarterStatus.active) ...[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton.icon(
                    onPressed: readySuggested ? cubit.markReadyToBake : null,
                    icon: Icon(readySuggested ? AppIcons.fire : AppIcons.checkCircle),
                    label: const Text('Tandai Siap Dipanggang'),
                  ),
                  if (!readySuggested) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Terkunci sampai analisis hari ini bilang siap.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
          ] else if (attempt.status == StarterStatus.readyToBake) ...[
            Expanded(
              child: OutlinedButton.icon(
                onPressed: cubit.moveToFridge,
                icon: const Icon(AppIcons.snowflake),
                label: const Text('Pindah Kulkas'),
              ),
            ),
          ] else
            Expanded(
              child: Text(
                'Di kulkas — cukup diberi makan seminggu sekali.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          const SizedBox(width: AppSpacing.sm),
          IconButton(
            tooltip: 'Mulai Ulang',
            onPressed: () => _confirmReset(context),
            icon: const Icon(AppIcons.reset),
          ),
        ],
      ),
    );
  }
}
