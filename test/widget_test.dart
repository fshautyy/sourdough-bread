import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:sourdough_journal/app.dart';
import 'package:sourdough_journal/core/constants/hive_boxes.dart';
import 'package:sourdough_journal/features/settings/data/settings_repository.dart';
import 'package:sourdough_journal/features/starter_tracker/data/starter_repository.dart';

void main() {
  testWidgets(
    'shows the empty-state start screen when no starter exists yet',
    (WidgetTester tester) async {
      late Directory tempDir;
      late Box starterBox;
      late Box settingsBox;

      // Real disk I/O (Hive opening real files) never completes inside
      // testWidgets' fake-async zone unless run via tester.runAsync().
      await tester.runAsync(() async {
        await initializeDateFormatting('id_ID');
        tempDir = Directory.systemTemp.createTempSync('sourdough_journal_test');
        Hive.init(tempDir.path);
        starterBox = await Hive.openBox(HiveBoxes.starter);
        settingsBox = await Hive.openBox(HiveBoxes.settings);
      });

      await tester.pumpWidget(App(
        starterRepository: StarterRepository(starterBox),
        settingsRepository: SettingsRepository(settingsBox),
      ));
      // Not pumpAndSettle(): the empty-state jar illustration runs an
      // intentionally infinite bubble animation, which pumpAndSettle would
      // wait on forever. A couple of frames is enough for the first build.
      await tester.pump();
      await tester.pump();

      expect(find.text('Belum ada starter aktif'), findsOneWidget);
      expect(find.text('Mulai Starter'), findsOneWidget);

      await tester.runAsync(() async {
        await starterBox.close();
        await settingsBox.close();
        tempDir.deleteSync(recursive: true);
      });
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );
}
