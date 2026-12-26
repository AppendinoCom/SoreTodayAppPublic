import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soretoday/data/history_repository.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/cardio/cardio_block.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/cardio/cardio_plan.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_template.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/common/stats/set_lines.dart';
import 'package:soretoday/features/common/stats/stats_widgets.dart';
import 'package:soretoday/features/exercises/exercise_detail_screen.dart';
import 'package:soretoday/features/history/history_workout_card.dart';
import 'package:soretoday/features/history/history_workout_screen.dart';
import 'package:soretoday/features/workout/workout_screen.dart';

import '../support/plan_builders.dart';
import '../support/test_database.dart';
import '../support/training_app.dart';
import '../support/workout_builders.dart';
import '../support/under_bars.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  // Read from the table: the history leaves out a workout with no sets yet.
  Future<List<WorkoutRow>> openWorkouts() =>
      (db.select(db.workouts)..where((w) => w.completedAt.isNull())).get();

  tearDown(() => db.close());

  Finder tile(String label) => find.widgetWithText(StatTile, label);

  testWidgets('without workouts the history says so', (tester) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final empty = testDatabase();
    addTearDown(empty.close);
    await pumpTrainingApp(tester, empty);
    await openHistory(tester);
    expect(find.text('No workouts yet'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('workouts are listed by month under a summary', (tester) async {
    await pumpTrainingApp(tester, db);
    await openHistory(tester);

    // The week runs from Sunday 29 November in English.
    expect(
      find.descendant(of: tile('THIS WEEK'), matching: find.text('2')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tile('THIS MONTH'), matching: find.text('1')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tile('TOTAL'), matching: find.text('3')),
      findsOneWidget,
    );

    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('2 workouts'), findsOneWidget);
    expect(find.byType(HistoryWorkoutCard), findsNWidgets(3));

    // The program day by its name and place, with time, sets and volume.
    final first = find.widgetWithText(HistoryWorkoutCard, 'Push');
    expect(first, findsOneWidget);
    for (final fact in ['Cycle 1 · Week 2', '50 min', '2 sets', '1,200 kg']) {
      expect(
        find.descendant(of: first, matching: find.text(fact)),
        findsOneWidget,
        reason: fact,
      );
    }
    // The free workout beat the press twice: heaviest and estimated 1RM.
    final second = find.widgetWithText(HistoryWorkoutCard, '1 h 05 min');
    expect(
      find.descendant(of: second, matching: find.text('Free workout')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: second, matching: find.widgetWithText(InfoPill, '2')),
      findsOneWidget,
    );
    await closeApp(tester);
  });

  testWidgets('a workout of warm-ups alone says what was done', (tester) async {
    await WorkoutRepository(db).saveAll([
      workoutOn(DateTime(2026, 12, 4), {
        'squat': [loggedSet(40, 10, type: SetType.warmup)],
      }, id: 'warm'),
    ]);
    await pumpTrainingApp(tester, db);
    await openHistory(tester);

    final card = find.ancestor(
      of: find.text('1 warm-up'),
      matching: find.byType(HistoryWorkoutCard),
    );
    expect(card, findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.text('0 sets')),
      findsNothing,
    );

    // Its page says the same, with no volume rather than "0 kg".
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.byType(HistoryWorkoutScreen), findsOneWidget);
    expect(find.text('0 kg'), findsNothing);
    expect(find.text('–'), findsWidgets);
    await closeApp(tester);
  });

  // A built run read as weights: "15 sets", "0 kg" and set rows with RIR.
  testWidgets('a past built run reads as a session of phases', (tester) async {
    final planned = plannedSetsOf(
      segmentsOfBlocks([
        newStepBlock(SegmentKind.warmup),
        newIntervalBlock().copyWith(rounds: 3),
        newStepBlock(SegmentKind.cooldown),
      ]),
    );
    final start = DateTime(2026, 12, 4, 7);
    LoggedSet ran(SetType type, int index, int seconds, int heart) => LoggedSet(
      type: type,
      index: index,
      loggedAt: start,
      seconds: seconds,
      meters: seconds * 3,
      cardio: CardioMetrics(heartRate: heart),
    );
    await WorkoutRepository(db).saveAll([
      Workout(
        id: 'run',
        startedAt: start,
        completedAt: start.add(const Duration(minutes: 16)),
        name: 'Custom · 13 min',
        plan: Routine(
          id: 'r',
          name: 'Custom · 13 min',
          slots: [
            Slot(
              id: 's.run',
              exerciseId: 'run',
              inputMode: SetInputMode.distance,
              sets: planned,
            ),
          ],
        ),
        exercises: [
          WorkoutExercise(
            exerciseId: 'run',
            slotId: 's.run',
            sets: [
              ran(SetType.warmup, 0, 300, 110),
              ran(SetType.working, 0, 30, 160),
              ran(SetType.working, 1, 30, 130),
            ],
          ),
        ],
      ),
    ]);
    await pumpTrainingApp(tester, db);
    await openHistory(tester);

    final card = find.ancestor(
      of: find.text('Custom · 13 min'),
      matching: find.byType(HistoryWorkoutCard),
    );
    expect(
      find.descendant(of: card, matching: find.textContaining('sets')),
      findsNothing,
    );
    expect(
      find.descendant(of: card, matching: find.text('1 of 3 blocks')),
      findsOneWidget,
    );

    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.byType(HistoryWorkoutScreen), findsOneWidget);
    expect(find.text('SETS'), findsNothing);
    expect(find.text('VOLUME'), findsNothing);
    // The workout's own time (16 min), as its header showed it.
    expect(find.text('16:00'), findsOneWidget);
    expect(find.text('INTERVALS'), findsOneWidget);
    expect(find.text('1 of 3 rounds'), findsOneWidget);
    // No records is no news, and an interval set folds to one row.
    expect(find.text('RECORDS'), findsNothing);
    final fold = find.byKey(const ValueKey('history_phase_set_1'));
    expect(
      find.descendant(
        of: fold,
        matching: find.text('Intervals · 1 of 3 rounds'),
      ),
      findsOneWidget,
    );
    expect(find.text('Work 1/3'), findsNothing);
    await tester.ensureVisible(fold);
    await tester.tap(fold);
    await tester.pumpAndSettle();
    expect(find.text('Work 1/3'), findsOneWidget);
    expect(find.text('Rest 2/3'), findsOneWidget);
    expect(find.text('Not run'), findsWidgets);
    expect(find.textContaining('160 bpm'), findsOneWidget);
    expect(find.byType(LoggedSetLine), findsNothing);
    await closeApp(tester);
  });

  testWidgets('a past workout shows every set, its records and notes', (
    tester,
  ) async {
    await pumpTrainingApp(tester, db);
    await openHistory(tester);
    await tester.tap(find.text('1 h 05 min'));
    await tester.pumpAndSettle();

    expect(find.byType(HistoryWorkoutScreen), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Back Squat'), findsOneWidget);
    expect(find.text('40 kg × 10'), findsOneWidget);
    expect(find.text('85 kg × 6'), findsOneWidget);
    expect(find.text('100 kg × 5'), findsOneWidget);
    expect(find.text('RIR 1'), findsOneWidget);
    expect(find.byType(LoggedSetLine), findsNWidgets(3));
    expect(find.text('Heaviest'), findsOneWidget);
    expect(find.text('Est. 1RM'), findsOneWidget);
    expect(find.text('Seat 4'), findsOneWidget);
    // Sets, volume without the warm-up, records.
    expect(find.text('1,010 kg'), findsOneWidget);

    // An exercise leads to its page.
    await tester.tap(find.text('Back Squat'));
    await tester.pumpAndSettle();
    expect(find.byType(ExerciseDetailScreen), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a past workout shows its note and can be done again as a '
      'free workout', (tester) async {
    for (final id in ['first', 'second', 'third']) {
      await WorkoutRepository(db).setNote(id, 'Felt fast');
    }
    // No workout in progress: Do again starts one at once.
    await WorkoutRepository(db)
        .setCompleted('third', DateTime(2026, 12, 3, 13));
    await pumpTrainingApp(tester, db);
    await openHistory(tester);
    await tester.tap(find.text('1 h 05 min'));
    await tester.pumpAndSettle();
    expect(find.text('Felt fast'), findsOneWidget);

    final button = find.byKey(const ValueKey('history_do_again'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    // The workout's clock runs: it never settles.
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.byType(WorkoutScreen), findsOneWidget);

    // Its exercises, in a free workout of no routine.
    expect(find.text('Bench Press'), findsWidgets);
    expect(find.text('Back Squat'), findsWidgets);
    final open = (await tester.runAsync(openWorkouts))!.single;
    expect((open.programId, open.routineId), (null, null));
    await closeApp(tester);
  });

  testWidgets('a workout of a stored routine is done again under that '
      'routine', (tester) async {
    final routine = Routine(
      id: 'r.push',
      name: 'Push day',
      slots: [planSlot('s', exercise: 'press')],
    );
    await RoutineRepository(db).save(routine, at: DateTime(2026, 12, 1));
    await WorkoutRepository(db)
        .setCompleted('third', DateTime(2026, 12, 3, 13));
    final done = workoutOn(
      DateTime(2026, 12, 6),
      {
        'press': [loggedSet(90, 5)],
      },
      id: 'pushed',
      lasted: const Duration(minutes: 40),
    );
    await WorkoutRepository(db).saveAll([
      Workout(
        id: done.id,
        startedAt: done.startedAt,
        completedAt: done.completedAt,
        plan: routine,
        routineId: routine.id,
        name: routine.name,
        exercises: done.exercises,
      ),
    ]);
    await pumpTrainingApp(tester, db);
    await openHistory(tester);
    await tester.tap(find.text('Push day'));
    await tester.pumpAndSettle();
    final button = find.byKey(const ValueKey('history_do_again'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.byType(WorkoutScreen), findsOneWidget);
    final open = (await tester.runAsync(openWorkouts))!.single;
    expect(open.routineId, 'r.push');
    await closeApp(tester);
  });

  testWidgets('Do again starts the workout while the first sync renews the '
      'data', (tester) async {
    await WorkoutRepository(db)
        .setCompleted('third', DateTime(2026, 12, 3, 13));
    await pumpTrainingApp(tester, db);
    await openHistory(tester);
    await tester.tap(find.text('1 h 05 min'));
    await tester.pumpAndSettle();
    final button = find.byKey(const ValueKey('history_do_again'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    // The sync finishes right after the tap and renews every reader.
    ProviderScope.containerOf(tester.element(button))
        .read(dataEpochProvider.notifier)
        .bump();
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.byType(WorkoutScreen), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('weights follow the unit of the settings', (tester) async {
    await SettingsRepository(db).put(AppPrefs.keyWeightUnit, 'lb');
    await pumpTrainingApp(tester, db);
    await openHistory(tester);
    await tester.tap(find.text('1 h 05 min'));
    await tester.pumpAndSettle();
    expect(find.text('187.4 lb × 6'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a workout is deleted only after a confirmation', (tester) async {
    await pumpTrainingApp(tester, db);
    await openHistory(tester);
    await tester.tap(find.text('Push'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete workout'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this workout?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await HistoryRepository(db).workouts(), hasLength(3));

    await tester.tap(find.byTooltip('Delete workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    // Back in the list, which no longer has it.
    expect(find.byType(HistoryWorkoutScreen), findsNothing);
    expect(find.text('Push'), findsNothing);
    expect(find.byType(HistoryWorkoutCard), findsNWidgets(2));
    final left = await HistoryRepository(db).workouts();
    expect(left.map((w) => w.id), ['third', 'second']);
    await closeApp(tester);
  });

  testWidgets('the calendar marks training days month by month', (
    tester,
  ) async {
    await pumpTrainingApp(tester, db);
    await openHistory(tester);
    await tester.tap(find.byKey(const ValueKey('history_calendar_toggle')));
    await tester.pumpAndSettle();

    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('1 day'), findsOneWidget);
    expect(find.byType(HistoryWorkoutCard), findsOneWidget);

    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('2 days'), findsOneWidget);
    expect(find.byType(HistoryWorkoutCard), findsNWidgets(2));

    // Picking a day narrows the list to it; picking it again widens it.
    await tester.tap(find.text('23').first);
    await tester.pumpAndSettle();
    expect(find.byType(HistoryWorkoutCard), findsOneWidget);
    expect(find.text('Push'), findsOneWidget);
    await tester.tap(find.text('23').first);
    await tester.pumpAndSettle();
    expect(find.byType(HistoryWorkoutCard), findsNWidgets(2));
    await closeApp(tester);
  });

  testWidgets('the Progress groups show consistency, volume and the way '
      'to the activity map and the muscle volume', (tester) async {
    await pumpTrainingApp(tester, db);
    await openTab(tester, 'Progress');

    Future<void> openGroup(String group) async {
      final card = find.byKey(Key('progress_group_$group'));
      await scrollClear(
        tester,
        card,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(card);
      await tester.pumpAndSettle();
    }

    await openGroup('cardio');
    expect(
      find.descendant(of: tile('TRAINING DAYS'), matching: find.text('3')),
      findsOneWidget,
    );
    // Trained last week and this week.
    expect(
      find.descendant(of: tile('WEEK STREAK'), matching: find.text('2')),
      findsOneWidget,
    );
    expect(find.text('3 workouts this year'), findsOneWidget);
    expect(find.text('2 weeks in a row'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await openGroup('strength');
    // This week: one work set each of press, squat and curl.
    await scrollClear(
      tester,
      find.text('This week: Biceps 1, Chest 1, Quads 1'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('This week: Biceps 1, Chest 1, Quads 1'), findsOneWidget);
    await scrollClear(
      tester,
      find.text('Weekly volume'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Weekly volume'), findsOneWidget);
    await closeApp(tester);
  });
}
