import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/settings_repository.dart';

class SettingsState extends Equatable {
  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.viewMode = ViewMode.list,
  });

  final ThemeMode themeMode;
  final ViewMode viewMode;

  SettingsState copyWith({ThemeMode? themeMode, ViewMode? viewMode}) => SettingsState(
        themeMode: themeMode ?? this.themeMode,
        viewMode: viewMode ?? this.viewMode,
      );

  @override
  List<Object?> get props => [themeMode, viewMode];
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._repository)
      : super(SettingsState(
          themeMode: _repository.loadThemeMode(),
          viewMode: _repository.loadViewMode(),
        ));

  final SettingsRepository _repository;

  Future<void> toggleTheme() async {
    final next = state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await _repository.saveThemeMode(next);
    emit(state.copyWith(themeMode: next));
  }

  Future<void> setViewMode(ViewMode mode) async {
    await _repository.saveViewMode(mode);
    emit(state.copyWith(viewMode: mode));
  }
}
