import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/export_service.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/export/backup_codec.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/onboarding/onboarding_profile.dart';
import 'package:soretoday/domain/import/foreign_history.dart';
import 'package:soretoday/domain/import/foreign_reader.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import '../../support/legacy_export_fixture.dart';
import '../../support/test_database.dart';
import '../../support/reveal.dart';
import 'settings_harness.dart';

ExportService _exportOf(AppDatabase db) => ExportService(
  db,
  ExerciseRepository(db),
  ProgramRepository(db),
  WorkoutRepository(db),
  SettingsRepository(db),
  RoutineRepository(db),
  GymRepository(db),
);

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Future<SettingsHarness> open(WidgetTester tester) async {
    final harness = SettingsHarness(tester, db);
    await harness.pump();
    return harness;
  }

  Future<int> count<T>(Future<List<T>> rows) async => (await rows).length;

  FilledButton deleteButton(WidgetTester tester) => tester.widget<FilledButton>(
    find.widgetWithText(FilledButton, 'Delete for good'),
  );

  testWidgets('a backup is written and handed to the share sheet', (
    tester,
  ) async {
    await importLegacyFixture(db);
    final harness = await open(tester);
    await harness.reveal(find.byKey(const ValueKey('data_export')));
    await tester.tap(find.byKey(const ValueKey('data_export')));
    await harness.settleFiles(() => harness.shared.isNotEmpty);

    final file = harness.shared.single;
    expect(file.path, endsWith(backupFileName(testNow)));
    final backup = decodeBackup(file.readAsStringSync());
    expect(backup.exportedAt, testNow);
    expect(backup.programs.single.program.name, 'P');
    expect(backup.summary.workoutCount, 4);
    expect(backup.summary.setCount, 7);
  });

  testWidgets('the CSV export is written and handed to the share sheet', (
    tester,
  ) async {
    await importLegacyFixture(db);
    final harness = await open(tester);
    await harness.reveal(find.byKey(const ValueKey('data_export_csv')));
    expect(find.text('Export CSV'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('data_export_csv')));
    await harness.settleFiles(() => harness.shared.isNotEmpty);

    final file = harness.shared.single;
    expect(file.path, endsWith('/workouts.csv'));
    final history = readForeignHistory(
      ForeignFormat.soreToday,
      file.readAsStringSync(),
    );
    expect(history.workouts, hasLength(4));
    expect(history.workouts.fold(0, (n, w) => n + w.setCount), 7);
  });

  testWidgets('a CSV export of nothing says so', (tester) async {
    final harness = await open(tester);
    await harness.reveal(find.byKey(const ValueKey('data_export_csv')));
    await tester.tap(find.byKey(const ValueKey('data_export_csv')));
    await harness.settleFiles(
      () => find.text('Nothing to export yet').evaluate().isNotEmpty,
    );
    await tester.pump();
    expect(find.text('Nothing to export yet'), findsOneWidget);
    expect(harness.shared, isEmpty);
  });

  testWidgets('an export of the old app comes in with its settings', (
    tester,
  ) async {
    final harness = await open(tester);
    harness.pickedFile = jsonEncode({
      ...legacyExportFixture,
      'settings': {
        'weightUnit': 'lbs',
        'timerBeepMode': '5sec',
        'platesConfig': {
          'barWeight': 15,
          'availablePlates': [20, 10],
        },
      },
    });
    await harness.tapRow('data_import');

    expect(find.text('Import finished'), findsOneWidget);
    expect(find.text('P is now the program you follow.'), findsOneWidget);
    // The summary's own "Workouts", not the tab's.
    expect(
      find.descendant(
        of: find.byType(FloatingTabBar),
        matching: find.text('Workouts'),
      ),
      findsOneWidget,
    );
    expect(find.text('Workouts'), findsNWidgets(2));
    expect(find.text('4'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('Settings taken over'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final prefs = AppPrefs.fromMap(await harness.storedSettings());
    expect(prefs.weightUnit.name, 'lb');
    // The import offer and "Get started" count the history as brought along.
    expect(
      (await harness.storedSettings())[OnboardingProfile.keyHistory],
      HistorySource.imported.name,
    );
    expect(prefs.timerBeep, TimerBeep.last5);
    expect(prefs.plates.plates, [20, 10]);
    // The screen shows what came in without being opened again.
    await harness.reveal(find.text('Bars and plates'));
    expect(find.text('33.1 lb bar · 2 plates'), findsOneWidget);

    // Other screens load again, too.
    await harness.openTab(Icons.today_outlined);
    expect(find.textContaining('· WEEK 2 · DAY'), findsOneWidget);
  });

  testWidgets('the importer\'s remarks are shown with the result', (
    tester,
  ) async {
    final harness = await open(tester);
    final export =
        jsonDecode(jsonEncode(legacyExportFixture)) as Map<String, Object?>;
    final weeks =
        (export['program']! as Map<String, Object?>)['weeks']!
            as Map<String, Object?>;
    final day =
        (weeks['Week 2']! as Map<String, Object?>)['Day 1: A']!
            as List<Object?>;
    (day.first! as Map<String, Object?>)['youtube url'] = 'https://v/two';
    final other =
        (weeks['Week 1']! as Map<String, Object?>)['Day 1: A']!
            as List<Object?>;
    (other.first! as Map<String, Object?>)['youtube url'] = 'https://v/one';
    harness.pickedFile = jsonEncode(export);
    await harness.tapRow('data_import');

    expect(find.text('Import finished'), findsOneWidget);
    expect(find.textContaining('to check'), findsOneWidget);
  });

  testWidgets('a backup of this app is put back after everything is deleted', (
    tester,
  ) async {
    await importLegacyFixture(db);
    await SettingsRepository(db).put(AppPrefs.keyTimerStyle, 'mini');
    await SettingsRepository(db)
        .put(OnboardingProfile.keyHistory, HistorySource.imported.name);
    final backup = encodeBackup(await _exportOf(db).snapshot(at: testNow));
    final harness = await open(tester);

    await harness.tapRow('data_delete_everything');
    expect(find.text('Delete everything?'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('confirm_word')),
      'DELETE',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete for good'));
    await tester.pumpAndSettle();
    expect(find.text('All data deleted'), findsOneWidget);
    expect(await count(db.select(db.programs).get()), 0);
    expect(await count(db.select(db.exercises).get()), 0);
    expect(await count(db.select(db.workouts).get()), 0);
    // The settings are not part of "everything".
    expect((await harness.storedSettings())[AppPrefs.keyTimerStyle], 'mini');
    await throwNoticeAway(tester);

    harness.pickedFile = backup;
    await harness.tapRow('data_import');
    expect(find.text('Import finished'), findsOneWidget);
    expect(find.text('Programs'), findsOneWidget);
    // The row of the result; the library is no longer a tab.
    expect(find.text('Exercises'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(encodeBackup(await _exportOf(db).snapshot(at: testNow)), backup);
    await harness.openTab(Icons.today_outlined);
    expect(find.textContaining('· WEEK 2 · DAY'), findsOneWidget);
  });

  testWidgets('a restore tells how many routines and gyms came in', (
    tester,
  ) async {
    await importLegacyFixture(db);
    await RoutineRepository(db).save(
      const Routine(id: 'r', name: 'Upper'),
      at: testNow,
    );
    await GymRepository(db).save(const Gym(id: 'home', name: 'Home'));
    await GymRepository(db).save(const Gym(id: 'park', name: 'Park'));
    final harness = await open(tester);

    harness.pickedFile = encodeBackup(
      await _exportOf(db).snapshot(at: testNow),
    );
    await harness.tapRow('data_import');
    final sheet = find.byType(BottomSheet);
    Finder row(String label) => find.descendant(
      of: sheet,
      matching: find.ancestor(of: find.text(label), matching: find.byType(Row)),
    );
    String countIn(String label) => tester
        .widgetList<Text>(
          find.descendant(of: row(label).first, matching: find.byType(Text)),
        )
        .last
        .data!;
    expect(countIn('Routines'), '1');
    expect(countIn('Gyms'), '2');
  });

  testWidgets('a restore without routines or gyms has no rows for them', (
    tester,
  ) async {
    await importLegacyFixture(db);
    final harness = await open(tester);
    harness.pickedFile = encodeBackup(
      await _exportOf(db).snapshot(at: testNow),
    );
    await harness.tapRow('data_import');
    final sheet = find.byType(BottomSheet);
    expect(
      find.descendant(of: sheet, matching: find.text('Programs')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('Routines')),
      findsNothing,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('Gyms')),
      findsNothing,
    );
  });

  testWidgets('the history is deleted only after the word is typed', (
    tester,
  ) async {
    await importLegacyFixture(db);
    final harness = await open(tester);
    await harness.tapRow('data_delete_history');
    expect(find.text('Delete training history?'), findsOneWidget);
    expect(deleteButton(tester).onPressed, isNull);

    await tester.enterText(find.byKey(const ValueKey('confirm_word')), 'delet');
    await tester.pumpAndSettle();
    expect(deleteButton(tester).onPressed, isNull);

    // Small letters will do.
    await tester.enterText(
      find.byKey(const ValueKey('confirm_word')),
      'delete',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete for good'));
    await tester.pumpAndSettle();

    expect(find.text('Training history deleted'), findsOneWidget);
    expect(await count(db.select(db.workouts).get()), 0);
    expect(await count(db.select(db.loggedSets).get()), 0);
    expect(await count(db.select(db.programs).get()), 1);
    expect(await count(db.select(db.exerciseNotes).get()), 1);

    // The run is still there, with nothing trained in it.
    await harness.openTab(Icons.today_outlined);
    expect(find.textContaining('· WEEK 1 · DAY'), findsOneWidget);
    expect(find.text('Start workout'), findsOneWidget);
  });

  testWidgets('leaving the confirmation deletes nothing', (tester) async {
    await importLegacyFixture(db);
    final harness = await open(tester);
    await harness.tapRow('data_delete_everything');
    await tester.enterText(
      find.byKey(const ValueKey('confirm_word')),
      'DELETE',
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Delete everything?'), findsNothing);
    expect(await count(db.select(db.workouts).get()), 4);
  });

  testWidgets('files that are neither kind are turned down', (tester) async {
    await importLegacyFixture(db);
    final harness = await open(tester);

    harness.pickedFile = '{"hello": 1}';
    await harness.tapRow('data_import');
    expect(
      find.text(
        'This file is neither a Sore Today backup nor a SoreToday export',
      ),
      findsOneWidget,
    );
    await throwNoticeAway(tester);

    final backup = jsonDecode(
      encodeBackup(await _exportOf(db).snapshot(at: testNow)),
    ) as Map<String, Object?>;
    harness.pickedFile = jsonEncode({...backup, 'version': backupVersion + 1});
    await harness.tapRow('data_import');
    expect(find.textContaining('newer version of the app'), findsOneWidget);
    await throwNoticeAway(tester);

    harness.pickedFile = jsonEncode({...backup, 'workouts': 'many'});
    await harness.tapRow('data_import');
    expect(find.textContaining('damaged'), findsOneWidget);
    expect(await count(db.select(db.workouts).get()), 4);
    await throwNoticeAway(tester);

    // Picking no file at all says nothing.
    harness.pickedFile = null;
    await harness.tapRow('data_import');
    expect(find.text('Import finished'), findsNothing);
    expect(find.byKey(const ValueKey('notice_text')), findsNothing);
  });
}
