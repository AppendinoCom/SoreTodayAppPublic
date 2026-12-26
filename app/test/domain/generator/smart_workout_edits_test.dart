import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/generator/adapted_day.dart';
import 'package:soretoday/domain/generator/conditioning.dart';
import 'package:soretoday/domain/generator/load_advice.dart';
import 'package:soretoday/domain/generator/session_target.dart';
import 'package:soretoday/domain/generator/smart_workout.dart';
import 'package:soretoday/domain/generator/workout_focus.dart';
import 'package:soretoday/domain/gym/gym_fit.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/profile/training_profile.dart';

import 'smart_support.dart';

int _working(Slot slot) =>
    slot.sets.where((s) => s.type != SetType.warmup).length;

void main() {
  group('changing a smart workout', () {
    final workout = smart(choice: const SplitSession(WorkoutFocus.upper));

    test('an exercise can be removed', () {
      final fewer = workout.without(1);
      expect(fewer.picks.length, workout.picks.length - 1);
      expect(fewer.routine.slots.map((s) => s.id), isNot(contains('s2')));
    });

    test('an exercise can be replaced and keeps its sets and id', () {
      final dips = named('Chest Dip');
      final advisor = LoadAdvisor(
        workouts: const [],
        exercises: library,
        now: now,
      );
      final changed = workout.replaced(0, dips, advisor: advisor);
      final slot = changed.routine.slots.first;
      expect(slot.id, workout.routine.slots.first.id);
      expect(slot.exerciseId, dips.id);
      expect(_working(slot), _working(workout.routine.slots.first));
      expect(changed.picks.first.muscle, workout.picks.first.muscle);
    });

    test('exercises can be moved', () {
      final moved = workout.moved(0, 2);
      expect(moved.routine.slots[2].id, workout.routine.slots[0].id);
      expect(moved.picks[2].exercise.id, workout.picks[0].exercise.id);
    });

    test('a superset comes apart when one of it goes', () {
      final short = smart(
        minutes: 30,
        choice: const SplitSession(WorkoutFocus.upper),
      );
      final paired = short.routine.slots.indexWhere(
        (s) => s.supersetGroup != null,
      );
      expect(paired, isNot(-1));
      final apart = short.without(paired);
      expect(apart.routine.slots[paired].supersetGroup, isNull);
    });

    test('sets can be changed and the time follows', () {
      final more = workout.withWorkingSets(0, 6);
      expect(_working(more.routine.slots.first), 6);
      expect(more.seconds, greaterThan(workout.seconds));
      expect(workout.withWorkingSets(0, 0).seconds, workout.seconds);
    });

    test('an exercise can be added with the goal\'s sets', () {
      final curl = named('Dumbbell Hammer Curl');
      final added = workout.added(curl);
      expect(added.routine.slots.last.exerciseId, curl.id);
      expect(_working(added.routine.slots.last), 3);
      final ids = added.routine.slots.map((s) => s.id).toSet();
      expect(ids.length, added.routine.slots.length);
    });

    test('the plan to start carries the rule and the notes', () {
      final plan = workout.planToStart(
        'Upper',
        noteOf: (pick) => pick.isCompound ? 'heavy' : null,
      );
      expect(plan.name, 'Upper');
      expect(plan.progression, workout.prescription.rule);
      expect(plan.slots.first.note, 'heavy');
    });

    test('conditioning can be dropped', () {
      final fat = smart(
        profile: const TrainingProfile(goal: TrainingGoal.loseFat),
      );
      expect(fat.conditioning, isNotNull);
      final without = fat.withoutConditioning();
      expect(without.conditioning, isNull);
      expect(without.seconds, fat.seconds - fat.conditioning!.seconds);
    });
  });

  group('conditioning', () {
    ConditioningBlock? plan(TrainingGoal goal, int minutes) =>
        const DefaultConditioning().plan(
          ConditioningRequest(
            profile: TrainingProfile(goal: goal),
            sessionMinutes: minutes,
          ),
        );

    test('the default suits fat loss and general fitness only', () {
      expect(plan(TrainingGoal.loseFat, 45)?.minutes, 10);
      expect(plan(TrainingGoal.loseFat, 20), isNull);
      expect(plan(TrainingGoal.generalFitness, 60)?.minutes, 10);
      expect(plan(TrainingGoal.buildMuscle, 90), isNull);
      expect(plan(TrainingGoal.getStronger, 90), isNull);
    });

    test('a warm-up block opens the workout, a finisher ends it', () {
      final base = smart(choice: const SplitSession(WorkoutFocus.upper));
      SmartWorkout withBlock(CardioBlockPlacement placement) => SmartWorkout(
        target: base.target,
        routine: base.routine,
        picks: base.picks,
        prescription: base.prescription,
        withRir: base.withRir,
        minutes: base.minutes,
        conditioning: ConditioningBlock(
          minutes: 5,
          placement: placement,
          slot: const Slot(id: 'conditioning', exerciseId: 'bike'),
        ),
      );
      final warm = withBlock(CardioBlockPlacement.warmUp).planToStart('W');
      expect(warm.slots.first.id, 'conditioning');
      final end = withBlock(CardioBlockPlacement.zone2).planToStart('W');
      expect(end.slots.last.id, 'conditioning');
    });
  });

  group('hand-picked muscles', () {
    test('each muscle gets its big lift before any small one', () {
      final needs = needsForMuscles([Muscle.chest, Muscle.quads]);
      expect(needs[0].muscles.first, Muscle.chest);
      expect(needs[0].isCompound, isTrue);
      expect(needs[1].muscles.first, Muscle.quads);
      expect(needs[1].isCompound, isTrue);
    });
  });

  group('a program day in another gym', () {
    final bench = named('Barbell Bench Press');
    final squat = named('Barbell Full Squat');
    final curl = named('Dumbbell Hammer Curl');
    const sets = [
      PlannedSet(type: SetType.warmup, reps: RepTarget.range(10, 10)),
      PlannedSet(reps: RepTarget.range(6, 8)),
      PlannedSet(reps: RepTarget.range(6, 8)),
    ];
    final day = Routine(
      id: 'd1',
      name: 'Day 1',
      slots: [
        Slot(id: 'a', exerciseId: bench.id, sets: sets),
        Slot(id: 'b', exerciseId: squat.id, sets: sets),
        Slot(id: 'c', exerciseId: curl.id, sets: sets),
      ],
    );

    test('what the gym cannot do is swapped, the rest kept', () {
      final adapted = adaptDayToGym(day, library, home);
      expect(adapted.changesAnything, isTrue);
      expect(adapted.swaps.map((s) => s.slotId), containsAll(['a', 'b']));
      expect(adapted.routine.slots[2].exerciseId, curl.id);
      for (final (index, slot) in adapted.routine.slots.indexed) {
        expect(slot.id, day.slots[index].id);
        expect(slot.sets, day.slots[index].sets);
        expect(gymFitOf(library[slot.exerciseId]!, home), GymFit.possible);
      }
      final chest = adapted.made.firstWhere((s) => s.slotId == 'a');
      expect(
        chest.replacement!.primaryMuscles.any(
          (m) => muscleMatches(Muscle.chest, m),
        ),
        isTrue,
      );
    });

    test('a gym with everything changes nothing', () {
      final adapted = adaptDayToGym(day, library, commercial);
      expect(adapted.changesAnything, isFalse);
      expect(adapted.routine.slots.map((s) => s.exerciseId), [
        bench.id,
        squat.id,
        curl.id,
      ]);
    });

    test('an excluded exercise does not stand in', () {
      final first = adaptDayToGym(day, library, home);
      final excluded = {for (final s in first.made) s.replacement!.id};
      final again = adaptDayToGym(day, library, home, excluded: excluded);
      for (final swap in again.made) {
        expect(excluded, isNot(contains(swap.replacement!.id)));
      }
    });
  });
}
