import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/icons/app_icons.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../settings/cubit/settings_cubit.dart';
import '../../cubit/starter_cubit.dart';
import '../../cubit/starter_state.dart';
import 'recipes_list_screen.dart';
import 'start_new_starter_screen.dart';
import 'starter_stats_screen.dart';
import 'tracker_screen.dart';

const double _kNavBarHeight = 64;
const double _kNavCenterButtonSize = 64;
const double _kNavStackHeight = _kNavBarHeight + _kNavCenterButtonSize / 2;
const double _kNavTotalHeight = _kNavStackHeight + AppSpacing.md;

class StarterHomeShell extends StatefulWidget {
  const StarterHomeShell({super.key});

  @override
  State<StarterHomeShell> createState() => _StarterHomeShellState();
}

class _StarterHomeShellState extends State<StarterHomeShell>
    with SingleTickerProviderStateMixin {
  int _index = 0;
  bool _navVisible = true;
  late final AnimationController _fadeController = AnimationController(
    vsync: this,
    duration: AppMotion.standard,
    value: 1,
  );

  void _onDestinationSelected(int index) {
    if (index == _index) return;
    setState(() => _index = index);
    _fadeController.forward(from: 0);
  }

  bool _handleScrollNotification(UserScrollNotification notification) {
    if (notification.direction == ScrollDirection.reverse && _navVisible) {
      setState(() => _navVisible = false);
    } else if (notification.direction == ScrollDirection.forward && !_navVisible) {
      setState(() => _navVisible = true);
    }
    return false;
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  String _titleFor(int index) => switch (index) {
        0 => 'Sourdough Journal',
        1 => 'Statistik',
        _ => 'Resep',
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titleFor(_index)),
        actions: const [_ThemeToggleButton()],
      ),
      body: NotificationListener<UserScrollNotification>(
        onNotification: _handleScrollNotification,
        child: FadeTransition(
          opacity: _fadeController,
          child: IndexedStack(
            index: _index,
            children: [
              BlocBuilder<StarterCubit, StarterState>(
                builder: (context, state) {
                  if (state.loadStatus == StarterLoadStatus.loading ||
                      state.loadStatus == StarterLoadStatus.initial) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final attempt = state.attempt;
                  return attempt == null
                      ? const StartNewStarterScreen()
                      : TrackerScreen(attempt: attempt);
                },
              ),
              BlocBuilder<StarterCubit, StarterState>(
                builder: (context, state) => StarterStatsScreen(attempt: state.attempt),
              ),
              const RecipesListScreen(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ClipRect(
        child: AnimatedContainer(
          duration: AppMotion.standard,
          curve: AppMotion.standardCurve,
          height: _navVisible ? _kNavTotalHeight : 0,
          child: OverflowBox(
            maxHeight: _kNavTotalHeight,
            alignment: Alignment.bottomCenter,
            child: AnimatedOpacity(
              duration: AppMotion.quick,
              opacity: _navVisible ? 1 : 0,
              child: _SmartTabBar(currentIndex: _index, onSelect: _onDestinationSelected),
            ),
          ),
        ),
      ),
    );
  }
}

class _SmartTabBar extends StatelessWidget {
  const _SmartTabBar({required this.currentIndex, required this.onSelect});

  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
      child: SizedBox(
        height: _kNavStackHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: _kNavBarHeight,
              child: Material(
                color: colorScheme.surfaceContainer,
                elevation: 3,
                shadowColor: colorScheme.shadow.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(AppRadius.xl),
                clipBehavior: Clip.antiAlias,
                child: Row(
                  children: [
                    Expanded(
                      child: _SideTabItem(
                        icon: AppIcons.stats,
                        label: 'Statistik',
                        selected: currentIndex == 1,
                        onTap: () => onSelect(1),
                      ),
                    ),
                    const SizedBox(width: _kNavCenterButtonSize),
                    Expanded(
                      child: _SideTabItem(
                        icon: AppIcons.book,
                        label: 'Resep',
                        selected: currentIndex == 2,
                        onTap: () => onSelect(2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Center(
                child: _CenterTabButton(
                  selected: currentIndex == 0,
                  onTap: () => onSelect(0),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SideTabItem extends StatelessWidget {
  const _SideTabItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final foreground = selected ? colorScheme.onPrimaryContainer : colorScheme.onSurfaceVariant;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: AnimatedContainer(
        duration: AppMotion.quick,
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? colorScheme.primaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: foreground, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterTabButton extends StatelessWidget {
  const _CenterTabButton({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      shape: const CircleBorder(),
      color: selected ? colorScheme.primary : colorScheme.primaryContainer,
      elevation: 4,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.35),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: _kNavCenterButtonSize,
          height: _kNavCenterButtonSize,
          child: Icon(
            AppIcons.checkCircle,
            color: selected ? colorScheme.onPrimary : colorScheme.onPrimaryContainer,
            size: 28,
          ),
        ),
      ),
    );
  }
}

class _ThemeToggleButton extends StatelessWidget {
  const _ThemeToggleButton();

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<SettingsCubit>().state.themeMode;
    final isDark = mode == ThemeMode.dark;
    return IconButton(
      tooltip: isDark ? 'Mode Terang' : 'Mode Gelap',
      icon: Icon(isDark ? AppIcons.sun : AppIcons.moon),
      onPressed: () => context.read<SettingsCubit>().toggleTheme(),
    );
  }
}
