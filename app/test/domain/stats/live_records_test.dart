import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/live_records.dart';

final _start = DateTime.utc(2026, 12, 21, 8);

LoggedSet _set(
  int index,
  num weight, {
  int reps = 5,
  SetType type = SetType.working,
}) => LoggedSet(
  type: type,
  index: index,
  loggedAt: _start.add(Duration(minutes: index)),
  weight: weight,
  reps: reps,
);

Workout _workout(List<LoggedSet> sets, {String exercise = 'bench'}) => Workout(
  id: 'w',
  startedAt: _start,
  exercises: [WorkoutExercise(exerciseId: exercise, slotId: 's', sets: sets)],
);

void main() {
  test(
    'a set heavier than ever, and each heavier one after it, is a record',
    () {
      final records = liveRecords(
        _workout([_set(1, 100), _set(2, 102.5), _set(3, 102.5), _set(4, 105)]),
        {'bench': 100},
      );
      expect(records.keys, [
        liveRecordKey('bench', 's', _set(2, 102.5)),
        liveRecordKey('bench', 's', _set(4, 105)),
      ]);
    },
  );

  test('warm-ups, sets without reps and a first-ever exercise set none', () {
    expect(
      liveRecords(
        _workout([_set(1, 120, type: SetType.warmup), _set(2, 120, reps: 0)]),
        {'bench': 100},
      ),
      isEmpty,
    );
    expect(liveRecords(_workout([_set(1, 60)]), const {}), isEmpty);
  });
}
