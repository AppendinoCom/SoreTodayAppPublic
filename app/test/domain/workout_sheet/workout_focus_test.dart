import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/watch/watch_view_builder.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/sheet_progress.dart';
import 'package:soretoday/domain/workout_sheet/workout_focus.dart';

const _one = 'd.one/one';
const _two = 'd.two/two';
const _three = 'd.three/three';

final _start = DateTime.utc(2026, 12, 10, 10);

Slot _slot(String id) => Slot.fromJson({
  'id': 'd.$id',
  'exercise': id,
  'warmups': [
    {'reps': '10'},
  ],
  'sets': [
    {'reps': '6-8', 'rest': 120},
    {'reps': '6-8', 'rest': 120},
  ],
});

final _plan = Routine(
  id: 'd',
  name: 'Lower',
  slots: [_slot('one'), _slot('two'), _slot('three')],
);

/// [logged] per exercise id: how many sets (warm-up first) are done, each
/// a minute after the one before, in the order given.
List<ExerciseSheet> _sheets(List<(String, int)> logged) {
  var minute = 0;
  final sets = <String, List<LoggedSet>>{};
  for (final (id, count) in logged) {
    final done = sets[id] ??= [];
    final from = done.length;
    for (var i = from; i < from + count; i++) {
      done.add(
        LoggedSet(
          type: i == 0 ? SetType.warmup : SetType.working,
          index: i == 0 ? 0 : i - 1,
          loggedAt: _start.add(Duration(minutes: ++minute)),
          weight: 50,
          reps: 8,
        ),
      );
    }
  }
  return buildWorkoutSheets(
    plan: _plan,
    workout: Workout(
      id: 'w',
      startedAt: _start,
      exercises: [
        for (final MapEntry(:key, :value) in sets.entries)
          WorkoutExercise(exerciseId: key, slotId: 'd.$key', sets: value),
      ],
    ),
    previous: const {},
  );
}

String? _watchCurrent(List<ExerciseSheet> sheets, String? focusKey) =>
    buildWatchWorkout(
      workout: Workout(id: 'w', startedAt: _start),
      name: 'Lower',
      sheets: sheets,
      exerciseNames: const {},
      unit: WeightUnit.kg,
      focusKey: focusKey,
    ).current?.exerciseKey;

void main() {
  group('the reported workout: 1, then 3 out of order, then 2', () {
    test('the watch shows exercise 3 once its card is open', () {
      final sheets = _sheets([('one', 3)]);
      // The plan's first open exercise is 2; the lifter opened 3.
      expect(activeSheetKey(sheets), _two);
      final focus = focusSheetKey(sheets, openKey: _three);
      expect(focus, _three);
      expect(_watchCurrent(sheets, focus), _three);
    });

    test('sets of 3 keep the watch on 3, the next one of its own', () {
      final sheets = _sheets([('one', 3), ('three', 2)]);
      final focus = focusSheetKey(sheets, openKey: _three);
      final workout = buildWatchWorkout(
        workout: Workout(id: 'w', startedAt: _start),
        name: 'Lower',
        sheets: sheets,
        exerciseNames: const {},
        unit: WeightUnit.kg,
        focusKey: focus,
      );
      expect(workout.current?.exerciseKey, _three);
      expect(workout.current?.type, SetType.working);
      expect(workout.current?.index, 1);
    });

    test('3 done: focus goes back to 2, the one left', () {
      final sheets = _sheets([('one', 3), ('three', 3)]);
      expect(nextSheetKey(sheets, _three), _two);
      // Even with the finished 3 still open on the phone.
      expect(
        focusSheetKey(sheets, openKey: _three, lastFocusKey: _three),
        _two,
      );
      expect(_watchCurrent(sheets, _three), _two);
    });
  });

  group('focusSheetKey', () {
    test('with no card open the last focus stays', () {
      final sheets = _sheets([('one', 3), ('three', 1)]);
      expect(focusSheetKey(sheets, lastFocusKey: _three), _three);
    });

    test('a finished card opened to look at it keeps the last focus', () {
      final sheets = _sheets([('one', 3), ('three', 1)]);
      expect(
        focusSheetKey(sheets, openKey: _one, lastFocusKey: _three),
        _three,
      );
    });

    test('knowing nothing, the exercise logged in last with sets left', () {
      // The app started again in the middle of 3.
      final sheets = _sheets([('one', 1), ('three', 1)]);
      expect(focusSheetKey(sheets), _three);
    });

    test('nothing logged: the first exercise of the plan', () {
      expect(focusSheetKey(_sheets(const [])), _one);
    });

    test('nothing left: none', () {
      final sheets = _sheets([('one', 3), ('two', 3), ('three', 3)]);
      expect(focusSheetKey(sheets, openKey: _two), isNull);
      expect(_watchCurrent(sheets, _two), isNull);
    });
  });
}
