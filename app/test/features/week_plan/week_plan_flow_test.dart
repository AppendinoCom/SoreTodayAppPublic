import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/week_plan_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/cardio/cardio_entry.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_plan/week_plan.dart';
import 'package:soretoday/features/workout/workout_screen.dart';

import '../../support/fitbod_app.dart' show pushRoute;
import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import 'week_harness.dart';

/// The run of the library.
const _run = Exercise(
  id: 'lib.0685',
  name: 'Run',
  primaryMuscles: ['Cardio'],
  libraryId: '0685',
  inputMode: SetInputMode.distance,
  source: ExerciseSource.library,
);

const _lowerRoutine = Routine(
  id: 'r.lower',
  name: 'Lower',
  slots: [
    Slot(id: 'l.squat', exerciseId: 'squat', sets: [PlannedSet()]),
  ],
);

/// The texts the flow looks for.
const _texts = (
  rest: 'Rest day',
  oneDay: '1 training day a week',
  moveAway: 'Move to another day',
  sundayRest: 'Sunday · Rest day',
  movedFrom: 'Moved from Wednesday',
  start: 'Start',
);

Finder _inSheet(String text) =>
    find.descendant(of: find.byType(BottomSheet), matching: find.text(text));

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    await saveRoutine(db, upperRoutine);
    await saveRoutine(db, _lowerRoutine);
  });
  tearDown(() => db.close());

  testWidgets('a week is planned, a day moved and today started', (
    tester,
  ) async {
    final wakes = <bool>[];
    await pumpWeekApp(tester, db, wakes: wakes);

    // Routines but no week yet: the routine week is planned on its page.
    await pushRoute(tester, weekPlanRoute);
    expect(find.text(_texts.rest), findsNWidgets(7));

    // Saturday (today) gets Upper, Wednesday Lower.
    await tapOn(tester, find.byKey(const Key('week_plan_day_6')));
    await tapOn(tester, _inSheet('Upper'));
    expect(find.text(_texts.oneDay), findsOneWidget);
    await tapOn(tester, find.byKey(const Key('week_plan_day_3')));
    await tapOn(tester, _inSheet('Lower'));
    expect((await WeekPlanRepository(db).plan()).routineByWeekday, {
      3: 'r.lower',
      6: 'r.upper',
    });
    await tapOn(tester, find.byType(BackButton));
    await tester.pumpAndSettle();

    // Today knows what is up.
    final hero = find.byKey(const Key('today_hero_planned'));
    expect(hero, findsOneWidget);
    expect(find.descendant(of: hero, matching: find.text('Upper')), findsOne);

    // Wednesday was missed: Lower goes to Sunday, this week only. The
    // week's days under Today's card open the day.
    await tapOn(tester, find.byKey(const Key('week_strip_2026-12-02')));
    await tapOn(tester, _inSheet(_texts.moveAway));
    await tapOn(tester, _inSheet(_texts.sundayRest));
    final moves = await WeekPlanRepository(db).moves();
    expect(
      (moves.single.from, moves.single.to),
      (CalendarDay(2026, 12, 2), CalendarDay(2026, 12, 6)),
    );
    expect((await WeekPlanRepository(db).plan()).routineOn(3), 'r.lower');
    await tapOn(tester, find.byKey(const Key('week_strip_2026-12-06')));
    expect(_inSheet('Lower'), findsOneWidget);
    expect(_inSheet(_texts.movedFrom), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    // One tap starts today's routine; the screen stays on meanwhile.
    await tapOn(tester, find.byKey(const Key('today_start_day')));
    expect(find.byType(WorkoutScreen), findsOneWidget);
    final started = (await WorkoutRepository(
      db,
    ).openFreeWorkout(since: trainingNow.subtract(const Duration(hours: 1))))!;
    expect((started.routineId, started.name), ('r.upper', 'Upper'));
    expect(wakes, [true]);
    await closeApp(tester);
    expect(wakes, [true, false]);
  });

  testWidgets('a run today leaves today\'s routine to start', (tester) async {
    // Regression: any workout of today marked the day done, so a run
    // hid the routine planned for today while Smart still called for it.
    await WeekPlanRepository(db).savePlan(const WeekPlan({6: 'r.upper'}));
    await ExerciseRepository(db).saveAll(const [_run]);
    await WorkoutRepository(db).saveAll([
      cardioEntryWorkout(
        CardioEntry(
          modality: CardioModality.outdoorRun,
          start: trainingNow.subtract(const Duration(hours: 2)),
          seconds: 31 * 60,
          meters: 5200,
        ),
        id: 'run',
        name: 'Run',
        exerciseId: _run.id,
      ),
    ]);
    await pumpWeekApp(tester, db);
    expect(find.byKey(const Key('today_hero_planned')), findsOneWidget);
    expect(find.byKey(const Key('today_start_day')), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a moved week can be put back', (tester) async {
    final weeks = WeekPlanRepository(db);
    await weeks.savePlan(const WeekPlan({3: 'r.lower'}));
    await weeks.addMove(
      DayMove(
        from: CalendarDay(2026, 12, 2),
        to: CalendarDay(2026, 12, 5),
        movedAt: trainingNow,
      ),
    );
    await pumpWeekApp(tester, db);
    // Lower moved to today: today's card holds it, its day says why.
    expect(find.byKey(const Key('today_hero_planned')), findsOneWidget);
    await tapOn(tester, find.byKey(const Key('week_strip_2026-12-05')));
    expect(_inSheet(_texts.movedFrom), findsOneWidget);
    await tapOn(tester, _inSheet('Undo this week\'s moves'));
    expect(await weeks.moves(), isEmpty);
    expect(find.byKey(const Key('today_hero_rest')), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a followed program keeps Today; pausing it shows the week', (
    tester,
  ) async {
    await WeekPlanRepository(db).savePlan(const WeekPlan({6: 'r.upper'}));
    final programs = ProgramRepository(db);
    await programs.activate('p', cycle: 1, at: DateTime(2026, 11, 20));
    await pumpWeekApp(tester, db);
    // The program speaks, not the routine week's Saturday: its cycle is
    // over.
    expect(find.byKey(const Key('today_hero_cycle_done')), findsOneWidget);
    await closeApp(tester);

    await programs.setPaused('p', DateTime(2026, 12, 4));
    await pumpWeekApp(tester, db);
    // Paused, the routine week's Saturday is today's.
    final hero = find.byKey(const Key('today_hero_planned'));
    expect(find.descendant(of: hero, matching: find.text('Upper')), findsOne);
    await closeApp(tester);
  });
}
