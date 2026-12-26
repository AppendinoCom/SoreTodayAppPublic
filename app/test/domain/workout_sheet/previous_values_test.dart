import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/tips/tip_history.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/previous_values.dart';

import '../tips/tips_support.dart';

LoggedSet? _working(ExerciseHistory history, int index) =>
    previousValueOf(history, SetType.working, index);

void main() {
  group('the placeholder of a set, as the old app chose it', () {
    test('is the heaviest earlier set of the same position', () {
      final history = ExerciseHistory(
        sessions: [
          session(9, [logged(0, 50, 10, daysAgo: 9), logged(1, 60, 6)]),
          session(6, [logged(0, 55, 8, daysAgo: 6)]),
          session(3, [logged(0, 52.5, 12, daysAgo: 3)]),
        ],
      );

      expect(_working(history, 0)!.weight, 55);
      expect(_working(history, 1)!.weight, 60);
    });

    test('at the same weight has the most reps, then is the latest', () {
      final history = ExerciseHistory(
        sessions: [
          session(9, [logged(0, 50, 10, daysAgo: 9)]),
          session(6, [logged(0, 50, 8, daysAgo: 6)]),
          session(3, [logged(0, 50, 10, daysAgo: 3, rir: 1)]),
        ],
      );

      expect(_working(history, 0)!.reps, 10);
      expect(_working(history, 0)!.rir, 1);
    });

    test('leaves out deload sets and sets kept without a value', () {
      final history = ExerciseHistory(
        sessions: [
          session(9, [logged(0, 50, 10, daysAgo: 9)]),
          session(6, [logged(0, 70, 10, daysAgo: 6, rir: 3)]),
          session(3, [logged(0, null, null, daysAgo: 3)]),
        ],
      );

      expect(_working(history, 0)!.weight, 50);
    });

    test('is empty when only deload sets were done', () {
      final history = ExerciseHistory(
        sessions: [
          session(6, [logged(0, 70, 10, daysAgo: 6, rir: 4)]),
        ],
      );

      expect(_working(history, 0), isNull);
    });

    test('ignores what came before the progress reference', () {
      final history = ExerciseHistory(
        sessions: [
          session(9, [logged(0, 80, 8, daysAgo: 9)]),
          session(6, [logged(0, 60, 8, daysAgo: 6)]),
          session(3, [logged(0, 62.5, 8, daysAgo: 3)]),
        ],
        resetAt: now.subtract(const Duration(days: 5)),
      );

      // The reference is the session of six days ago and what followed.
      expect(_working(history, 0)!.weight, 62.5);
    });

    test('keeps warm-ups and working sets apart', () {
      final history = ExerciseHistory(
        sessions: [
          session(3, [
            logged(0, 40, 10, type: SetType.warmup, daysAgo: 3),
            logged(0, 100, 5, daysAgo: 3),
          ]),
        ],
      );

      expect(previousValueOf(history, SetType.warmup, 0)!.weight, 40);
    });

    test('of a text exercise is the latest, not the "best" text', () {
      final history = ExerciseHistory(
        sessions: [
          session(9, [_text('red', daysAgo: 9)]),
          session(3, [_text('blue', daysAgo: 3)]),
        ],
      );

      final value = previousValueOf(history, SetType.working, 0, byText: true);

      expect(value!.weightText, 'blue');
    });

    test('without any weight (body weight) is the latest', () {
      final history = ExerciseHistory(
        sessions: [
          session(9, [logged(0, null, 15, daysAgo: 9)]),
          session(3, [logged(0, null, 12, daysAgo: 3)]),
        ],
      );

      expect(_working(history, 0)!.reps, 12);
    });
  });

  group('workout sheets with a history', () {
    final plan = Routine(
      id: 'r',
      name: 'Day',
      slots: [
        Slot(id: 's', exerciseId: 'bench', sets: [work('6-8'), work('6-8')]),
      ],
    );
    final earlier = [
      Workout(
        id: 'w1',
        startedAt: now.subtract(const Duration(days: 9)),
        exercises: [
          WorkoutExercise(
            exerciseId: 'bench',
            slotId: 's',
            sets: [logged(0, 80, 8, daysAgo: 9), logged(1, 80, 7, daysAgo: 9)],
          ),
        ],
      ),
      Workout(
        id: 'w2',
        startedAt: now.subtract(const Duration(days: 2)),
        exercises: [
          WorkoutExercise(
            exerciseId: 'bench',
            slotId: 's',
            sets: [logged(0, 75, 8, daysAgo: 2), logged(1, 82.5, 6)],
          ),
        ],
      ),
    ];
    final today = Workout(id: 'w3', startedAt: now);

    test('show the best earlier set on each row', () {
      final sheets = buildWorkoutSheets(
        plan: plan,
        workout: today,
        history: TrainingHistory(workouts: earlier),
      );

      final lines = sheets.single.lines;
      expect(lines[0].reference!.weight, 80);
      expect(lines[1].reference!.weight, 82.5);
    });

    test('without a history fall back to last time', () {
      final sheets = buildWorkoutSheets(
        plan: plan,
        workout: today,
        previous: {
          'bench': session(2, [logged(0, 75, 8, daysAgo: 2)]),
        },
      );

      expect(sheets.single.lines[0].reference!.weight, 75);
    });
  });
}

LoggedSet _text(String text, {required int daysAgo}) => LoggedSet(
  type: SetType.working,
  index: 0,
  loggedAt: now.subtract(Duration(days: daysAgo)),
  weightText: text,
  reps: 10,
);
