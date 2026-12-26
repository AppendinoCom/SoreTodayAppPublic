import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/app.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/onboarding/onboarding_profile.dart';
import 'package:soretoday/features/today/import_controller.dart';
import 'package:soretoday/features/workout/set_row.dart';
import 'package:soretoday/hosting/hosting.dart';

import '../support/legacy_export_fixture.dart';
import '../support/test_database.dart';
import '../support/under_bars.dart';
import '../support/workouts_nav.dart';

/// The fixture leaves the lifter in cycle 2 with week 2, day 1 begun: Dip
/// (50 × 8 last time) still to do, Hammer logged.
const _openWorkout = 'p-c2-w2-d1';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    // Past the first start, with nothing on the device yet.
    await SettingsRepository(db).put(OnboardingProfile.keyCompleted, true);
  });
  tearDown(() => db.close());

  Future<void> pumpApp(WidgetTester tester, {String? export}) async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          hostedPartProvider.overrideWithValue(const NoHostedPart()),
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 5, 9)),
          pickExportFileProvider.overrideWithValue(() async => export),
        ],
        child: const SoreTodayApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// From Today's "Get started" list to the old app's file, picked.
  Future<void> chooseSoreTodayFile(WidgetTester tester) async {
    final importHistory = find.byKey(const ValueKey('gs_importHistory'));
    // The "Get started" list sits under the ways to train today.
    await revealClear(tester, importHistory);
    await tester.pumpAndSettle();
    await tester.tap(importHistory);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('src_soreToday')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('src_choose_file')));
    await tester.pumpAndSettle();
  }

  Future<void> importFixture(WidgetTester tester) async {
    await pumpApp(tester, export: jsonEncode(legacyExportFixture));
    await chooseSoreTodayFile(tester);
    expect(find.text('Imported from SoreToday (old app)'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
  }

  Future<WorkoutExercise> logged(String exerciseId) async {
    final workout = await WorkoutRepository(db).find(_openWorkout);
    return workout!.exercises.firstWhere(
      (exercise) => exercise.exerciseId == exerciseId,
    );
  }

  Finder fieldsOf(int row) => find.descendant(
    of: find.byType(SetRow).at(row),
    matching: find.byType(TextField),
  );

  Finder tickOf(int row) => find.descendant(
    of: find.byType(SetRow).at(row),
    matching: find.byIcon(Icons.check_rounded),
  );

  testWidgets('without a program the app offers the import', (tester) async {
    await pumpApp(tester);
    expect(find.text('Import your history'), findsOneWidget);

    // Leaving the file picker without a file changes nothing.
    await chooseSoreTodayFile(tester);
    expect(find.text('Choose export file'), findsOneWidget);
    expect(find.byKey(const ValueKey('src_imported')), findsNothing);
    expect(await db.select(db.workouts).get(), isEmpty);
  });

  testWidgets('a file that is no export is turned down', (tester) async {
    await pumpApp(tester, export: '{"hello": 1}');
    await chooseSoreTodayFile(tester);
    expect(find.text('This file is not a SoreToday export.'), findsOneWidget);
  });

  testWidgets('the import leads to the day that is up', (tester) async {
    await importFixture(tester);
    expect(
      find.text('Imported P: 4 workouts, 7 sets, 1 notes'),
      findsOneWidget,
    );
    expect(find.textContaining('· WEEK 2 · DAY'), findsOneWidget);
    expect(find.text('Dip'), findsOneWidget);
    expect(find.text('Hammer'), findsOneWidget);
    expect(find.text('Continue workout'), findsOneWidget);
    // Week 2 began in an earlier calendar week and still has days open.
    expect(find.byKey(const ValueKey('today_leftover')), findsOneWidget);
  });

  testWidgets('a set is logged by a tick, typed values and edits', (
    tester,
  ) async {
    await importFixture(tester);
    // The question about week 2's days left stands above the day.
    await tester.ensureVisible(find.text('Continue workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue workout'));
    await tester.pumpAndSettle();
    expect(find.text('Day 1: A'), findsOneWidget);
    expect(find.text('50 × 8'), findsOneWidget);

    // Rows: Dip warm-up, Dip working set, Hammer working set.
    // A tick on empty fields takes over last time's 50 × 8.
    await tester.tap(tickOf(1));
    await tester.pumpAndSettle();
    var dip = (await logged('dip')).sets.single;
    expect((dip.type, dip.weight, dip.reps), (SetType.working, 50, 8));
    expect(dip.loggedAt, DateTime.utc(2026, 12, 5, 9));

    // A logged set folds to a line; opened, it follows its fields and a
    // decimal comma is fine.
    await tester.tap(
      find.descendant(
        of: find.byType(SetRow).at(1),
        matching: find.byKey(const ValueKey('logged_set_line')),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(fieldsOf(1).at(0), '52,5');
    await tester.enterText(fieldsOf(1).at(2), '1');
    await tester.pumpAndSettle();
    dip = (await logged('dip')).sets.single;
    expect((dip.weight, dip.reps, dip.rir), (52.5, 8, 1));

    // Typed values are what a tick logs.
    await tester.enterText(fieldsOf(0).at(0), '20');
    await tester.enterText(fieldsOf(0).at(1), '10');
    await tester.tap(tickOf(0));
    await tester.pumpAndSettle();
    final warmup = (await logged('dip')).sets
        .firstWhere((set) => set.type == SetType.warmup);
    expect((warmup.weight, warmup.reps), (20, 10));

    // A second tick takes the set back.
    await tester.tap(tickOf(0));
    await tester.pumpAndSettle();
    expect((await logged('dip')).sets, hasLength(1));
  });

  testWidgets('finishing a workout moves the run on', (tester) async {
    await importFixture(tester);
    // The question about week 2's days left stands above the day.
    await tester.ensureVisible(find.text('Continue workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue workout'));
    await tester.pumpAndSettle();
    // The import's message lies over the button until it goes away.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await revealClear(tester, find.text('Finish workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish workout'));
    await tester.pumpAndSettle();
    // The summary of the workout comes up; closing it leaves the workout.
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final workout = await WorkoutRepository(db).find(_openWorkout);
    expect(workout!.completedAt, DateTime.utc(2026, 12, 5, 9));
    expect(find.text('Row'), findsOneWidget);
    expect(find.text('Start workout'), findsOneWidget);

    // The finished day is in the program, and its workout can be opened
    // again and reopened.
    await openProgramPage(tester);
    await tester.ensureVisible(find.text('Day 1: A'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Day 1: A'));
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsOneWidget);
    await tester.tap(find.text('Open workout'));
    await tester.pumpAndSettle();
    expect(find.text('Workout finished'), findsOneWidget);
    await tester.tap(find.text('Reopen'));
    await tester.pumpAndSettle();
    expect(find.text('Finish workout'), findsOneWidget);
  });

  testWidgets('a finished workout is finished in the history too', (
    tester,
  ) async {
    await importFixture(tester);
    await openHistory(tester);
    final unfinished = find.textContaining('Not finished');
    final before = tester.widgetList(unfinished).length;
    expect(before, greaterThan(0));

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    // The question about week 2's days left stands above the day.
    await tester.ensureVisible(find.text('Continue workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue workout'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await revealClear(tester, find.text('Finish workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    await openHistory(tester);
    expect(tester.widgetList(unfinished).length, before - 1);
  });
}
