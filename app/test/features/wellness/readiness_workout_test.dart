import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/app.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/wellness/readiness_answer.dart';
import 'package:soretoday/domain/wellness/readiness_plan.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';
import 'package:soretoday/features/wellness/wellness.dart';

import '../../support/fake_health_store.dart';
import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/workout_builders.dart';
import '../body_weight/body_harness.dart';
import 'readiness_harness.dart';

/// Four sets of squats at two reps in reserve.
const _squats = Slot(
  id: 'lo.squat',
  exerciseId: 'squat',
  sets: [
    PlannedSet(rir: 2),
    PlannedSet(rir: 2),
    PlannedSet(rir: 2),
    PlannedSet(rir: 2),
  ],
);

/// Legs on Saturday, the day of [trainingNow].
const _program = Program(
  id: 'lp',
  name: 'Saturday Legs',
  days: [
    Routine(id: 'lo', name: 'Lower', slots: [_squats]),
  ],
  weeks: [ProgramWeek()],
  schedule: [ScheduleEntry(weekday: 6, dayId: 'lo')],
);

Future<void> _lowDay(AppDatabase db) =>
    watchNights(db, hrv: 30, nightHr: 70, asleepMinutes: 240);

Future<void> _holdDay(AppDatabase db) => watchNights(db, hrv: 53, nightHr: 55);

Future<ReadinessAnswer?> _answer(AppDatabase db) async =>
    AppPrefs.fromMap(await SettingsRepository(db).all()).wellness.planAnswers
        .on(readinessToday);

Future<Workout> _open(AppDatabase db) async {
  final repository = WorkoutRepository(db);
  final id = await repository.latestOpenWorkoutId(
    since: trainingNow.subtract(const Duration(hours: 12)),
  );
  return (await repository.find(id!))!;
}

List<num?> _rir(Slot slot) => [
  for (final set in slot.sets)
    if (set.type == SetType.working) set.rir,
];

Future<void> _startDay(WidgetTester tester) async {
  // The offer's notice goes away by itself first.
  await tester.pump(const Duration(seconds: 10));
  await tester.pumpAndSettle();
  await tapOn(tester, find.byKey(const ValueKey('today_start_day')));
}

String? _bannerText(WidgetTester tester, String level) {
  final banner = find.byKey(ValueKey('readiness_banner_$level'));
  if (banner.evaluate().isEmpty) return null;
  return tester
      .widgetList<Text>(
        find.descendant(of: banner, matching: find.byType(Text)),
      )
      .map((text) => text.data)
      .join(' ');
}

/// The workout's mark, its banner and *Undo* after the start
/// (READINESS_PLAN.md §11.3, §11.8, §11.13 slice 3).
void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    final programs = ProgramRepository(db);
    await programs.save(_program);
    await programs.activate('lp', cycle: 1, at: trainingNow);
  });
  tearDown(() => db.close());

  testWidgets('Go lighter: the program day is marked, a set and a rep in '
      'reserve go, and the banner says so; Undo puts it back', (tester) async {
    await wellnessOn(db);
    await _lowDay(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await tapOn(tester, find.byKey(const ValueKey('low_day_lighter')));
    await _startDay(tester);

    var workout = await _open(db);
    final mark = workout.readiness!;
    expect(mark.level, ReadinessEase.lighter);
    expect(mark.removed, {
      'lo.squat': [3],
    });
    expect(mark.patched, ['lo.squat']);
    expect(workout.exercises.single.removedSets, {
      SetType.working: [3],
    });
    expect(workout.slotPatches.keys, ['lo.squat']);
    expect(
      _bannerText(tester, 'lighter'),
      contains('lighter today: one set fewer, no added weight.'),
    );
    expect(_bannerText(tester, 'lighter'), contains('Readiness ${mark.score}'));

    await tapOn(tester, find.byKey(const ValueKey('readiness_banner_undo')));
    workout = await _open(db);
    expect(workout.readiness, isNull);
    expect(workout.exercises.single.removedSets, isEmpty);
    expect(workout.slotPatches, isEmpty);
    expect(_bannerText(tester, 'lighter'), isNull);
    final answer = (await _answer(db))!;
    expect(answer.choice, ReadinessChoice.asPlanned);
  });

  testWidgets('Keep weights: the mark alone, and the hold banner', (
    tester,
  ) async {
    await wellnessOn(db);
    await _holdDay(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await tapOn(tester, find.byKey(const ValueKey('low_day_hold')));
    await _startDay(tester);

    final workout = await _open(db);
    expect(workout.readiness!.level, ReadinessEase.hold);
    expect(workout.exercises, isEmpty);
    expect(workout.slotPatches, isEmpty);
    expect(
      _bannerText(tester, 'hold'),
      contains('same weights as last time today.'),
    );
    expect((await _answer(db))!.applied, isTrue);
  });

  testWidgets('a free workout: the plan it carries gets the rep in reserve, '
      'and Undo takes it back', (tester) async {
    await wellnessOn(db);
    await _lowDay(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await tapOn(tester, find.byKey(const ValueKey('low_day_lighter')));
    const plan = Routine(id: 'r.legs', name: 'Legs', slots: [_squats]);
    await WorkoutRepository(db).start(plan: plan, at: trainingNow);
    await tester.pumpAndSettle();

    var workout = await _open(db);
    expect(workout.readiness!.level, ReadinessEase.lighter);
    expect(_rir(workout.plan!.slots.single), [3, 3, 3, 3]);
    expect(workout.exercises.single.removedSets, {
      SetType.working: [3],
    });

    final container = ProviderScope.containerOf(
      tester.element(find.byType(SoreTodayApp)),
    );
    await container.read(readinessApplierProvider).undo(workout.id);
    await tester.pumpAndSettle();
    workout = await _open(db);
    expect(workout.readiness, isNull);
    expect(_rir(workout.plan!.slots.single), [2, 2, 2, 2]);
    expect(workout.exercises.single.removedSets, isEmpty);
    expect((await _answer(db))!.choice, ReadinessChoice.asPlanned);
  });

  Future<void> answer(ReadinessAnswer answer) =>
      SettingsRepository(db)
          .put(ReadinessAnswers.settingsKeyOf(readinessToday), answer.toJson());

  const legs = Routine(id: 'r.legs', name: 'Legs', slots: [_squats]);
  const lighter = ReadinessAnswer(
    level: ReadinessLevel.lighter,
    choice: ReadinessChoice.lighter,
  );

  testWidgets('a second workout stays as it is, even when the answer came '
      'back from another device without saying it was applied', (tester) async {
    await wellnessOn(db);
    await answer(lighter);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    final workouts = WorkoutRepository(db);
    await workouts.start(plan: legs, at: trainingNow);
    await tester.pumpAndSettle();
    final first = await _open(db);
    expect(first.readiness!.level, ReadinessEase.lighter);
    await workouts.setCompleted(first.id, trainingNow);
    await answer(lighter);

    await workouts.start(plan: legs, at: trainingNow);
    await tester.pumpAndSettle();
    final second = await _open(db);
    expect(second.id, isNot(first.id));
    expect(second.readiness, isNull);
    expect(_rir(second.plan!.slots.single), [2, 2, 2, 2]);
  });

  testWidgets('a lighter workout thrown away gives the answer to the next '
      'one, not to one under way', (tester) async {
    await wellnessOn(db);
    await answer(lighter);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    final workouts = WorkoutRepository(db);
    await workouts.start(plan: legs, at: trainingNow);
    await tester.pumpAndSettle();
    final first = await _open(db);
    expect((await _answer(db))!.appliedTo, first.id);
    await workouts.delete(first.id);

    await workouts.start(plan: legs, at: trainingNow);
    await tester.pumpAndSettle();
    final second = await _open(db);
    expect(second.readiness!.level, ReadinessEase.lighter);
    await workouts.setCompleted(second.id, trainingNow);

    final third = await workouts.start(plan: legs, at: trainingNow);
    await workouts.logSet(
      third.id,
      exerciseId: legs.slots.single.exerciseId,
      slotId: legs.slots.single.id,
      set: loggedSet(100, 5),
    );
    await tester.pumpAndSettle();
    await workouts.delete(second.id);
    await tester.pumpAndSettle();
    expect((await _open(db)).id, third.id);
    expect((await _open(db)).readiness, isNull);
  });

  testWidgets('an answer given on the web once the workout was under way '
      'waits for the next one', (tester) async {
    await wellnessOn(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await WorkoutRepository(db).start(plan: legs, at: trainingNow);
    await tester.pumpAndSettle();
    await answer(
      ReadinessAnswer(
        level: ReadinessLevel.lighter,
        choice: ReadinessChoice.lighter,
        at: trainingNow.add(const Duration(minutes: 10)),
      ),
    );
    await tester.pumpAndSettle();
    expect((await _open(db)).readiness, isNull);
    expect((await _answer(db))!.applied, isFalse);
  });

  testWidgets('a workout with no plan leaves the lighter answer for the '
      'next one', (tester) async {
    await wellnessOn(db);
    await answer(lighter);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    final workouts = WorkoutRepository(db);
    await workouts.start(at: trainingNow);
    await tester.pumpAndSettle();
    final empty = await _open(db);
    expect(empty.readiness, isNull);
    expect((await _answer(db))!.applied, isFalse);
    await workouts.setCompleted(empty.id, trainingNow);

    await workouts.start(plan: legs, at: trainingNow);
    await tester.pumpAndSettle();
    expect((await _open(db)).readiness!.level, ReadinessEase.lighter);
  });

  testWidgets('On its own: applied at the start, answered as auto, and a '
      'notice says so', (tester) async {
    await wellnessOn(
      db,
      more: {WellnessPrefs.keyReadinessApplies: ReadinessApplies.auto.name},
    );
    await _lowDay(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    // Unanswered: starting the day applies the level without asking.
    expect(await _answer(db), isNull);
    await tapOn(tester, find.byKey(const ValueKey('today_start_day')));

    final workout = await _open(db);
    final mark = workout.readiness!;
    expect(mark.level, ReadinessEase.lighter);
    final answer = (await _answer(db))!;
    expect(answer.auto, isTrue);
    expect(answer.applied, isTrue);
    expect(answer.choice, ReadinessChoice.lighter);
    expect(
      find.text('Lower: Readiness ${mark.score}, made lighter'),
      findsOneWidget,
    );
  });
}
