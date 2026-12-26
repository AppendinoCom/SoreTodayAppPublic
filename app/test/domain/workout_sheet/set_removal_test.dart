import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/set_removal.dart';

final _at = DateTime.utc(2026, 12, 9, 9);

final _slot = Slot(
  id: 's.raise',
  exerciseId: 'raise',
  sets: const [
    PlannedSet(type: SetType.warmup),
    PlannedSet(reps: RepTarget.range(6, 8), rir: 1),
    PlannedSet(reps: RepTarget.range(8, 10), rir: 0),
  ],
);

final _plan = Routine(id: 'd', name: 'Day', slots: [_slot]);

ExerciseSheet _sheet({
  Map<SetType, List<int>> removed = const {},
  Map<SetType, int> extra = const {},
}) => buildWorkoutSheets(
  plan: _plan,
  workout: Workout(
    id: 'w',
    startedAt: _at,
    exercises: [
      WorkoutExercise(
        exerciseId: 'raise',
        slotId: 's.raise',
        extraSets: extra,
        removedSets: removed,
      ),
    ],
  ),
).single;

List<String> _lines(ExerciseSheet sheet) => [
  for (final line in sheet.lines) '${line.type.name}-${line.index}',
];

void main() {
  group('a set taken out of the workout', () {
    test('has no line, and the others keep their own targets', () {
      final sheet = _sheet(
        removed: {
          SetType.working: [0],
        },
      );
      expect(_lines(sheet), ['warmup-0', 'working-1']);
      expect(sheet.lines.last.planned?.rir, 0);
      expect(sheet.totalCount, 1);
    });

    test('leaves the plan as it was', () {
      _sheet(
        removed: {
          SetType.working: [0, 1],
        },
      );
      expect(_slot.sets, hasLength(3));
      expect(
        _plan.slots.single.sets.where((s) => s.type == SetType.working),
        hasLength(2),
      );
    });

    test('goes with the exercise to JSON and back', () {
      const exercise = WorkoutExercise(
        exerciseId: 'raise',
        removedSets: {
          SetType.working: [2, 0],
        },
      );
      final json = exercise.toJson();
      expect(json['removedSets'], {
        'working': [0, 2],
      });
      expect(WorkoutExercise.fromJson(json).removedSets, {
        SetType.working: [0, 2],
      });
      expect(
        const WorkoutExercise(exerciseId: 'raise').toJson(),
        isNot(contains('removedSets')),
      );
    });
  });

  group('removeSetAt', () {
    test('marks a set in between', () {
      final removal = removeSetAt(index: 0, count: 2, floor: 2, removed: []);
      expect(removal.dropped, 0);
      expect(removal.removed, [0]);
    });

    test('drops an added set at the end, and the ones out before it', () {
      final removal = removeSetAt(index: 3, count: 4, floor: 2, removed: [2]);
      expect(removal.dropped, 2);
      expect(removal.removed, isEmpty);
    });

    test('marks a planned set at the end: the plan is not the workout\'s', () {
      final removal = removeSetAt(index: 1, count: 2, floor: 2, removed: []);
      expect(removal.dropped, 0);
      expect(removal.removed, [1]);
    });

    test('cuts an own plan from the end', () {
      final removal = removeSetAt(index: 2, count: 3, floor: 0, removed: [1]);
      expect(removal.dropped, 2);
      expect(removal.removed, isEmpty);
    });
  });

  group('canRemoveLine', () {
    test('keeps the last set that counts', () {
      final sheet = _sheet(
        removed: {
          SetType.working: [0],
        },
      );
      expect(canRemoveLine(sheet, sheet.lines.last), isFalse);
      expect(canRemoveLine(sheet, sheet.lines.first), isTrue);
    });

    test('counts the places of sets out and added', () {
      final sheet = _sheet(
        removed: {
          SetType.working: [1],
        },
        extra: {SetType.working: 1},
      );
      expect(_lines(sheet), ['warmup-0', 'working-0', 'working-2']);
      expect(setPlacesOf(sheet, SetType.working), 3);
      expect(plannedCountOf(sheet, SetType.working), 2);
    });
  });
}
