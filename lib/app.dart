import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_motion.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/cubit/settings_cubit.dart';
import 'features/settings/data/settings_repository.dart';
import 'features/starter_tracker/cubit/starter_cubit.dart';
import 'features/starter_tracker/data/starter_repository.dart';
import 'features/starter_tracker/presentation/screens/starter_home_shell.dart';

class App extends StatelessWidget {
  const App({
    super.key,
    required this.starterRepository,
    required this.settingsRepository,
  });

  final StarterRepository starterRepository;
  final SettingsRepository settingsRepository;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => StarterCubit(starterRepository)..loadStarter()),
        BlocProvider(create: (_) => SettingsCubit(settingsRepository)),
      ],
      child: Builder(
        builder: (context) {
          final themeMode = context.watch<SettingsCubit>().state.themeMode;
          final resolvedTheme = switch (themeMode) {
            ThemeMode.dark => AppTheme.dark(),
            ThemeMode.light => AppTheme.light(),
            ThemeMode.system =>
              MediaQuery.of(context).platformBrightness == Brightness.dark
                  ? AppTheme.dark()
                  : AppTheme.light(),
          };

          return MaterialApp(
            title: 'Sourdough Journal',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeMode,
            builder: (context, child) => AnimatedTheme(
              data: resolvedTheme,
              duration: AppMotion.standard,
              child: child!,
            ),
            home: const StarterHomeShell(),
          );
        },
      ),
    );
  }
}
