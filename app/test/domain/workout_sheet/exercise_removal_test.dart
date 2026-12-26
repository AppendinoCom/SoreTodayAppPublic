import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/exercise_removal.dart';
import 'package:soretoday/domain/workout_sheet/workout_day.dart';

void main() {
  final at = DateTime.utc(2026, 12, 14, 10);
  LoggedSet set(int index) => LoggedSet(
    type: SetType.working,
    index: index,
    loggedAt: at,
    weight: 20,
    reps: 10,
  );
  const day = Routine(
    id: 'd1',
    name: 'Full Body',
    slots: [
      Slot(id: 's.squat', exerciseId: 'squat', sets: [PlannedSet()]),
      Slot(id: 's.abs', exerciseId: 'abs-straps', sets: [PlannedSet()]),
    ],
  );

  group('the removed marker of a slot patch', () {
    test('takes the slot out and keeps its other changes', () {
      final patches = withSlotRemoved({
        's.abs': {'note': 'Slow'},
        's.squat': {'restNote': '3 min'},
      }, 's.abs');
      expect(isRemovedSlot(patches['s.abs']), isTrue);
      expect(isRemovedSlot(patches['s.squat']), isFalse);
      expect(patches['s.abs']!['note'], 'Slow');
      expect(patches['s.squat'], {'restNote': '3 min'});
    });

    test('putting the slot back restores the patch it had', () {
      final before = {
        's.abs': <String, Object?>{'note': 'Slow'},
      };
      expect(
        withSlotRestored(withSlotRemoved(before, 's.abs'), 's.abs'),
        before,
      );
      // A slot without other changes leaves no patch behind.
      expect(withSlotRestored(withSlotRemoved({}, 's.abs'), 's.abs'), isEmpty);
    });

    test('the marker travels with the workout (sync, backup, export)', () {
      final workout = Workout(
        id: 'w',
        startedAt: at,
        slotPatches: withSlotRemoved({}, 's.abs'),
      );
      final back = Workout.fromJson(workout.toJson());
      expect(isRemovedSlot(back.slotPatches['s.abs']), isTrue);
    });

    test('a slot without a patch is not removed', () {
      expect(isRemovedSlot(null), isFalse);
      expect(isRemovedSlot({'removed': false}), isFalse);
    });
  });

  group('a workout without its removed slot', () {
    test('trains the day without it', () {
      final shown = withWorkoutChanges(day, withSlotRemoved({}, 's.abs'));
      expect([for (final slot in shown.slots) slot.id], ['s.squat']);
    });

    test('lays out no card for it, not even for what was done of it', () {
      final workout = Workout(
        id: 'w',
        startedAt: at,
        slotPatches: withSlotRemoved({}, 's.abs'),
      );
      final sheets = buildWorkoutSheets(
        plan: withWorkoutChanges(day, workout.slotPatches),
        workout: workout,
        previous: const {},
      );
      expect([for (final sheet in sheets) sheet.exerciseId], ['squat']);
    });

    test('a removed patch does not change the slots that stay', () {
      final shown = withWorkoutChanges(day, {
        ...withSlotRemoved({}, 's.abs'),
        's.squat': {'restNote': '3 min'},
      });
      expect(shown.slots.single.restNote, '3 min');
    });
  });

  group('what goes with an exercise', () {
    final workout = Workout(
      id: 'w',
      startedAt: at,
      exercises: [
        WorkoutExercise(exerciseId: 'squat', slotId: 's.squat', sets: [set(0)]),
        // Abs straps swapped for crunches after a set: both go with the slot.
        WorkoutExercise(
          exerciseId: 'abs-straps',
          slotId: 's.abs',
          sets: [set(0)],
        ),
        WorkoutExercise(
          exerciseId: 'crunch',
          slotId: 's.abs',
          sets: [set(0), set(1)],
        ),
        WorkoutExercise(exerciseId: 'curl', sets: [set(0)]),
      ],
    );

    test('a slot of the plan takes everything done for it', () {
      final gone = exercisesOfRemoval(
        workout,
        exerciseId: 'crunch',
        slotId: 's.abs',
      );
      expect([for (final e in gone) e.exerciseId], ['abs-straps', 'crunch']);
      expect(discardedSetCount(gone), 3);
    });

    test('an exercise outside the plan takes only itself', () {
      final gone = exercisesOfRemoval(workout, exerciseId: 'curl');
      expect([for (final e in gone) e.exerciseId], ['curl']);
      expect(discardedSetCount(gone), 1);
    });

    test('nothing logged discards nothing', () {
      expect(discardedSetCount(const []), 0);
      expect(
        discardedSetCount(const [WorkoutExercise(exerciseId: 'squat')]),
        0,
      );
    });
  });
}
