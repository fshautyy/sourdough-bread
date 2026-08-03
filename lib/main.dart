import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/constants/hive_boxes.dart';
import 'features/settings/data/settings_repository.dart';
import 'features/starter_tracker/data/starter_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  final appDir = await getApplicationSupportDirectory();
  Hive.init(appDir.path);

  final starterBox = await Hive.openBox(HiveBoxes.starter);
  final settingsBox = await Hive.openBox(HiveBoxes.settings);

  runApp(App(
    starterRepository: StarterRepository(starterBox),
    settingsRepository: SettingsRepository(settingsBox),
  ));
}
