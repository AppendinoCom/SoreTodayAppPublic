import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/week_plan_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/cardio/cardio_entry.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/onboarding/onboarding_profile.dart';
import 'package:soretoday/domain/week_plan/week_plan.dart';

import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/workout_builders.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

const _run = Exercise(
  id: 'lib.0685',
  name: 'Run',
  primaryMuscles: ['Cardio'],
  libraryId: '0685',
  inputMode: SetInputMode.distance,
  source: ExerciseSource.library,
);

/// A run this morning: 5.2 km in 31 minutes.
Workout _runToday() => cardioEntryWorkout(
  CardioEntry(
    modality: CardioModality.outdoorRun,
    start: trainingNow.subtract(const Duration(hours: 2)),
    seconds: 31 * 60,
    meters: 5200,
  ),
  id: 'run',
  name: 'Run',
  exerciseId: _run.id,
);

/// Upper, lifted at noon today, heavier on the press than ever.
Workout _upperToday() => workoutOn(
  trainingNow,
  {
    'press': [loggedSet(90, 8), loggedSet(90, 8)],
  },
  id: 'upper',
  lasted: const Duration(minutes: 52),
);

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await SettingsRepository(db).put(OnboardingProfile.keyCompleted, true);
    await seedTraining(db);
    await ExerciseRepository(db).saveAll(const [_run]);
    await saveRoutine(db, upperRoutine);
    // Saturday, today: Upper.
    await WeekPlanRepository(db).savePlan(const WeekPlan({6: 'r.upper'}));
  });
  tearDown(() => db.close());

  testWidgets('nothing done: the plan alone, no summary', (tester) async {
    await pumpTrainingApp(tester, db);
    expect(_key('today_hero_planned'), findsOneWidget);
    expect(_key('today_day_summary'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('a run done with Upper still planned: Start first, the run '
      'summed up under it', (tester) async {
    await WorkoutRepository(db).saveAll([_runToday()]);
    await pumpTrainingApp(tester, db);
    expect(_key('today_hero_planned'), findsOneWidget);
    expect(_key('today_start_day'), findsOneWidget);
    await reveal(tester, _key('today_day_summary'));
    final card = _key('today_day_summary');
    expect(card, findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.text('31 min · 5.2 km')),
      findsOneWidget,
    );
    // The plan is above what is done.
    expect(
      tester.getTopLeft(_key('today_start_day')).dy,
      lessThan(tester.getTopLeft(card).dy),
    );
    // One session: no total.
    expect(_key('today_day_total'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('everything done: both sessions, their numbers, the records '
      'and the total, each a tap from its detail', (tester) async {
    await WorkoutRepository(db).saveAll([_runToday(), _upperToday()]);
    await pumpTrainingApp(tester, db);
    final hero = _key('today_hero_done');
    expect(hero, findsOneWidget);
    expect(_key('today_day_summary'), findsNothing, reason: 'said once');
    expect(
      find.descendant(of: hero, matching: find.text('2 sessions')),
      findsOneWidget,
    );
    expect(_key('today_day_session_run'), findsOneWidget);
    expect(_key('today_day_session_upper'), findsOneWidget);
    // Order: the run of the morning first.
    expect(
      tester.getTopLeft(_key('today_day_session_run')).dy,
      lessThan(tester.getTopLeft(_key('today_day_session_upper')).dy),
    );
    expect(find.text('52 min · 2 sets · 1,440 kg'), findsOneWidget);
    expect(
      find.text('Total: 1 h 23 min · 2 sets · 1,440 kg · 5.2 km'),
      findsOneWidget,
    );
    await reveal(tester, _key('today_day_records'));
    expect(
      tester.widget<Text>(_key('today_day_records')).data,
      contains('Bench Press'),
    );

    await tapOn(tester, _key('today_day_session_upper'));
    expect(_key('today_hero_done'), findsNothing, reason: 'opened its detail');
    await closeApp(tester);
  });

  testWidgets('an extra session on a day with nothing planned is the day '
      'done, summed up', (tester) async {
    await WeekPlanRepository(db).savePlan(const WeekPlan({}));
    await WorkoutRepository(db).saveAll([_runToday()]);
    await pumpTrainingApp(tester, db);
    final hero = _key('today_hero_done');
    expect(hero, findsOneWidget);
    expect(find.descendant(of: hero, matching: find.text('Run')), findsWidgets);
    expect(find.text('31 min · 5.2 km'), findsOneWidget);
    expect(_key('today_day_total'), findsNothing);
    await closeApp(tester);
  });
}
