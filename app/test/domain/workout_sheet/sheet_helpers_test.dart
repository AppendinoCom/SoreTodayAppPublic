import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/exercise_swap.dart';
import 'package:soretoday/domain/workout_sheet/sheet_progress.dart';
import 'package:soretoday/domain/workout_sheet/weight_hint.dart';
import 'package:soretoday/domain/workout_sheet/workout_summary.dart';

final _at = DateTime.utc(2026, 12, 5, 9);

LoggedSet _set(SetType type, int index, {num? weight, int? reps = 8}) =>
    LoggedSet(
      type: type,
      index: index,
      loggedAt: _at,
      weight: weight,
      reps: reps,
    );

Slot _slot(String exercise, {int sets = 2, String? superset}) => Slot(
  id: 's.$exercise',
  exerciseId: exercise,
  sets: [for (var i = 0; i < sets; i++) const PlannedSet()],
  supersetGroup: superset,
);

List<ExerciseSheet> _sheets(
  List<Slot> slots, [
  List<WorkoutExercise> done = const [],
]) => buildWorkoutSheets(
  plan: Routine(id: 'd', name: 'Day', slots: slots),
  workout: Workout(id: 'w', startedAt: _at, exercises: done),
);

WorkoutExercise _done(String exercise, int sets, {bool isSkipped = false}) =>
    WorkoutExercise(
      exerciseId: exercise,
      slotId: 's.$exercise',
      isSkipped: isSkipped,
      sets: [for (var i = 0; i < sets; i++) _set(SetType.working, i)],
    );

void main() {
  group('progress', () {
    final slots = [_slot('a'), _slot('b'), _slot('c')];

    test('counts the sets done of all planned ones', () {
      final progress = WorkoutProgress.of(
        _sheets(slots, [_done('a', 2), _done('b', 1)]),
      );
      expect((progress.doneSets, progress.totalSets), (3, 6));
      expect(progress.fraction, 0.5);
      expect(WorkoutProgress.of(const []).fraction, 0);
    });

    test('the exercise that is up is the first one not settled', () {
      expect(activeSheetKey(_sheets(slots)), 's.a/a');
      expect(activeSheetKey(_sheets(slots, [_done('a', 2)])), 's.b/b');
      expect(
        activeSheetKey(
          _sheets(slots, [_done('a', 2), _done('b', 0, isSkipped: true)]),
        ),
        's.c/c',
      );
      expect(
        activeSheetKey(
          _sheets(slots, [_done('a', 2), _done('b', 2), _done('c', 2)]),
        ),
        isNull,
      );
    });

    test('after an exercise comes the next open one, then the first', () {
      final sheets = _sheets(slots, [_done('b', 2)]);
      expect(nextSheetKey(sheets, 's.b/b'), 's.c/c');
      expect(nextSheetKey(_sheets(slots, [_done('c', 2)]), 's.c/c'), 's.a/a');
    });

    test('supersets are blocks of their neighbouring members', () {
      final sheets = _sheets([
        _slot('a'),
        _slot('b', superset: 'A'),
        _slot('c', superset: 'A'),
        _slot('d', superset: 'B'),
        _slot('e'),
      ]);
      expect(
        [
          for (final block in sheetBlocks(sheets))
            [for (final sheet in block) sheet.exerciseId],
        ],
        [
          ['a'],
          ['b', 'c'],
          ['d'],
          ['e'],
        ],
      );
      expect(
        [for (final s in supersetMembers(sheets, sheets[1])) s.exerciseId],
        ['b', 'c'],
      );
      expect(supersetMembers(sheets, sheets[3]), isEmpty);
      expect(supersetMembers(sheets, sheets[0]), isEmpty);
    });
  });

  group('the weight carried into a set extension', () {
    test('a planned change is a share or an amount', () {
      expect(applyWeightChange(80, '-25%'), 60);
      expect(applyWeightChange(80, '+10%'), closeTo(88, 1e-9));
      expect(applyWeightChange(80, '-5'), 75);
      expect(applyWeightChange(80, '+2,5'), 82.5);
      expect(applyWeightChange(80, ' - 50 % '), 40);
      expect(applyWeightChange(4, '-10'), 0);
      expect(applyWeightChange(80, '-5 kg'), 75);
      expect(applyWeightChange(80, '-5 lbs'), closeTo(77.7, 0.05));
      expect(applyWeightChange(80, null), 80);
      expect(applyWeightChange(80, 'lighter'), 80);
    });

    final slot = Slot.fromJson({
      'id': 's.fly',
      'exercise': 'fly',
      'warmups': [<String, Object?>{}],
      'sets': [<String, Object?>{}, <String, Object?>{}],
      'extensions': [
        {'type': 'drop', 'weightChange': '-25%'},
        {'type': 'drop', 'weightChange': '-25%'},
        {'type': 'partial'},
      ],
    });

    ExerciseSheet fly(List<LoggedSet> sets) => _sheets(
      [slot],
      [WorkoutExercise(exerciseId: 'fly', slotId: 's.fly', sets: sets)],
    ).single;

    SetLine line(ExerciseSheet sheet, SetType type, int index) =>
        sheet.lines.firstWhere((l) => l.type == type && l.index == index);

    test('drops chain from the last working set', () {
      final sheet = fly([
        _set(SetType.warmup, 0, weight: 20),
        _set(SetType.working, 0, weight: 40),
        _set(SetType.working, 1, weight: 32),
      ]);
      expect(carriedWeight(sheet, line(sheet, SetType.drop, 0)), 24);
      expect(carriedWeight(sheet, line(sheet, SetType.drop, 1)), 18);
      // Partials keep the load of the set before them.
      expect(carriedWeight(sheet, line(sheet, SetType.partial, 0)), 18);
      expect(carriedWeight(sheet, line(sheet, SetType.working, 1)), isNull);
    });

    test('a logged drop set is what the next one starts from', () {
      final sheet = fly([
        _set(SetType.working, 1, weight: 32),
        _set(SetType.drop, 0, weight: 22.5),
      ]);
      expect(
        carriedWeight(sheet, line(sheet, SetType.drop, 1)),
        closeTo(16.875, 1e-9),
      );
    });

    test('there is nothing to carry before a set has a weight', () {
      final sheet = fly([_set(SetType.warmup, 0, weight: 20)]);
      expect(carriedWeight(sheet, line(sheet, SetType.drop, 0)), isNull);
    });

    test('rounds to the step of the bar', () {
      expect(roundToStep(16.8, 1.25), 16.25);
      expect(roundToStep(18.2, 2.5), 17.5);
      expect(roundToStep(18.2, 0), 18.2);
    });
  });

  group('the summary', () {
    final workout = Workout(
      id: 'w',
      startedAt: _at,
      completedAt: _at.add(const Duration(minutes: 52)),
      exercises: [
        WorkoutExercise(
          exerciseId: 'press',
          sets: [
            _set(SetType.warmup, 0, weight: 40),
            _set(SetType.working, 0, weight: 80),
            _set(SetType.working, 1, weight: 82.5, reps: 6),
          ],
        ),
        WorkoutExercise(
          exerciseId: 'curl',
          sets: [_set(SetType.working, 0, weight: 15, reps: 10)],
        ),
        WorkoutExercise(exerciseId: 'stretch', sets: [_set(SetType.warmup, 0)]),
        const WorkoutExercise(exerciseId: 'skipped', isSkipped: true),
      ],
    );

    test('adds up time, sets and volume, warm-ups aside', () {
      final summary = WorkoutSummary.of(workout, now: _at);
      expect(summary.duration, const Duration(minutes: 52));
      expect((summary.exerciseCount, summary.setCount), (2, 3));
      expect(summary.volume, 80 * 8 + 82.5 * 6 + 15 * 10);
      expect(summary.recordExerciseIds, isEmpty);
    });

    test('a record is a weight above the best before', () {
      final summary = WorkoutSummary.of(
        workout,
        now: _at,
        bestBefore: {'press': 80, 'curl': 15},
      );
      expect(summary.recordExerciseIds, ['press']);
    });

    test('a workout of warm-ups alone names them, with no volume', () {
      final warmedUp = Workout(
        id: 'w',
        startedAt: _at,
        completedAt: _at.add(const Duration(minutes: 3)),
        exercises: [
          WorkoutExercise(
            exerciseId: 'press',
            sets: [_set(SetType.warmup, 0, weight: 40)],
          ),
        ],
      );
      final summary = WorkoutSummary.of(
        warmedUp,
        now: _at,
        bestBefore: {'press': 20},
      );
      expect(summary.isWarmupOnly, isTrue);
      expect((summary.exerciseCount, summary.warmupSetCount), (1, 1));
      expect((summary.setCount, summary.volume), (0, 0));
      expect(summary.recordExerciseIds, isEmpty);
      // With work done, warm-ups stay apart and exercises count work only.
      final full = WorkoutSummary.of(workout, now: _at);
      expect(full.isWarmupOnly, isFalse);
      expect((full.exerciseCount, full.warmupSetCount), (2, 2));
    });

    test('an open workout runs until now', () {
      final open = Workout(id: 'w', startedAt: _at);
      final summary = WorkoutSummary.of(
        open,
        now: _at.add(const Duration(minutes: 5)),
      );
      expect(summary.duration, const Duration(minutes: 5));
      expect(summary.setCount, 0);
    });
  });

  test('a swap keeps the sets and drops the slot note', () {
    expect(swapExercisePatch('dip'), {'exercise': 'dip', 'note': null});
  });
}
