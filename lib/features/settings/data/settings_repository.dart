import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../../../core/constants/hive_boxes.dart';

enum ViewMode { list, grid }

class SettingsRepository {
  const SettingsRepository(this._box);

  final Box _box;

  ThemeMode loadThemeMode() {
    final raw = _box.get(HiveKeys.themeMode) as String?;
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == raw,
      orElse: () => ThemeMode.system,
    );
  }

  ViewMode loadViewMode() {
    final raw = _box.get(HiveKeys.viewMode) as String?;
    return ViewMode.values.firstWhere(
      (mode) => mode.name == raw,
      orElse: () => ViewMode.list,
    );
  }

  Future<void> saveThemeMode(ThemeMode mode) => _box.put(HiveKeys.themeMode, mode.name);

  Future<void> saveViewMode(ViewMode mode) => _box.put(HiveKeys.viewMode, mode.name);
}
