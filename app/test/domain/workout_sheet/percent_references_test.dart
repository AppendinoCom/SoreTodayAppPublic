import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/tips/tip_history.dart';
import 'package:soretoday/domain/watch/watch_start.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/percent_references.dart';
import 'package:soretoday/domain/workout_sheet/weight_hint.dart';

import '../tips/tips_support.dart';

/// Bench press of 100 × 6 last time: a maximum of 120 kg.
Workout _before(String exerciseId, {String slotId = 's'}) => Workout(
  id: 'before-$exerciseId',
  startedAt: now.subtract(const Duration(days: 4)),
  exercises: [
    WorkoutExercise(
      exerciseId: exerciseId,
      slotId: slotId,
      sets: [
        logged(0, 60, 8, type: SetType.warmup, daysAgo: 4),
        logged(0, 100, 6, daysAgo: 4),
      ],
    ),
  ],
);

ExerciseSheet _sheet(
  Map<String, Object?> slot, {
  List<Workout> log = const [],
  Workout? today,
}) {
  final history = TrainingHistory(workouts: log);
  return withPercentReferences(
    buildWorkoutSheets(
      plan: Routine(
        id: 'r',
        name: 'R',
        slots: [
          Slot.fromJson({'id': 's', 'exercise': 'bench', ...slot}),
        ],
      ),
      workout: today ?? Workout(id: 'w', startedAt: now),
      history: history,
    ),
    exercises: const {
      'bench': Exercise(id: 'bench', name: 'Bench Press'),
      'pause': Exercise(id: 'pause', name: 'Pause Bench Press'),
      'pull-up': Exercise(
        id: 'pull-up',
        name: 'Pull-up',
        equipment: ['bodyweight'],
      ),
    },
    prefs: const AppPrefs(),
    gym: null,
    history: history,
    now: now,
  ).single;
}

(num?, int?) _shown(SetLine line) =>
    (line.reference?.weight, line.reference?.reps);

void main() {
  final log = [_before('bench')];

  test('an empty set starts from its percentage, not from last time', () {
    final sheet = _sheet({
      'warmups': [
        {'reps': '5', 'percent': '50'},
      ],
      'sets': [
        {'reps': '3', 'percent': '80'},
        {'reps': '3'},
      ],
    }, log: log);
    expect(
      [for (final line in sheet.lines) _shown(line)],
      [(60, 5), (95, 3), (null, null)],
    );
    expect(sheet.lines[1].hasPlannedLoad, isTrue);
    expect(sheet.lines[2].hasPlannedLoad, isFalse);
  });

  test('a range of percent starts at its lower end; last time stays', () {
    final sheet = _sheet({
      'sets': [
        {'reps': '5', 'percent': '75-80'},
      ],
    }, log: log);
    expect(_shown(sheet.lines.single), (90, 5));
    expect(sheet.key, 's/bench');
  });

  test('reps in a range are last time\'s, held in it', () {
    (num?, int?) of(String reps) => _shown(
      _sheet({
        'sets': [
          {'reps': reps, 'percent': '75'},
        ],
      }, log: log).lines.single,
    );
    expect(of('5-8'), (90, 6));
    expect(of('8-10'), (90, 8));
    expect(of('AMRAP'), (90, 6));
    // Nothing done before in the set itself: the plan's lower end.
    final second = _sheet({
      'sets': [
        {'x': 2, 'reps': '5-8', 'percent': '75'},
      ],
    }, log: log).lines.last;
    expect(_shown(second), (90, 5));
  });

  test('the maximum may be of another exercise', () {
    final sheet = _sheet({
      'exercise': 'pause',
      'percentOf': 'bench',
      'sets': [
        {'reps': '4', 'percent': '75'},
      ],
    }, log: log);
    expect(_shown(sheet.lines.single), (90, 4));
  });

  test('without a known maximum nothing changes', () {
    final plan = {
      'sets': [
        {'reps': '5', 'percent': '75'},
      ],
    };
    expect(_shown(_sheet(plan).lines.single), (null, null));
    final longAgo = Workout(
      id: 'old',
      startedAt: now.subtract(const Duration(days: 200)),
      exercises: [
        WorkoutExercise(
          exerciseId: 'bench',
          slotId: 's',
          sets: [logged(0, 100, 6, daysAgo: 200)],
        ),
      ],
    );
    expect(_shown(_sheet(plan, log: [longAgo]).lines.single), (100, 6));
    // The log of a bodyweight exercise has the added weight alone.
    expect(
      _shown(
        _sheet(
          {'exercise': 'pull-up', ...plan},
          log: [_before('pull-up')],
        ).lines.single,
      ),
      (100, 6),
    );
  });

  test('an extension planned as a percentage carries nothing over', () {
    final sheet = _sheet(
      {
        'sets': [
          {'reps': '5', 'percent': '75'},
          {'type': 'drop', 'reps': '10', 'percent': '50'},
          {'type': 'partial', 'reps': '10'},
        ],
      },
      log: log,
      today: Workout(
        id: 'w',
        startedAt: now,
        exercises: [
          WorkoutExercise(
            exerciseId: 'bench',
            slotId: 's',
            sets: [logged(0, 90, 5)],
          ),
        ],
      ),
    );
    expect(carriedWeight(sheet, sheet.lines[1]), isNull);
    expect(_shown(sheet.lines[1]), (60, 10));
    expect(carriedWeight(sheet, sheet.lines[2]), 90);
  });

  test('the watch starts from it, with the tips off, too', () {
    final sheet = _sheet({
      'sets': [
        {'reps': '3', 'percent': '80'},
      ],
    }, log: log);
    for (final source in [null, StartSource.suggested]) {
      final start = setStartOf(
        sheet,
        sheet.lines.single,
        tip: null,
        source: source,
      );
      expect((start.weight, start.reps), (95, 3));
    }
  });
}
