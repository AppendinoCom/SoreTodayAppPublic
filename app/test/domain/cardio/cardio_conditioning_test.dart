import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_catalogue.dart';
import 'package:soretoday/domain/generator/workout_focus.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/domain/cardio/after_lifting.dart';
import 'package:soretoday/domain/cardio/cardio_conditioning.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/generator/conditioning.dart';
import 'package:soretoday/domain/generator/smart_generator.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/recovery/muscle_load.dart';
import 'package:soretoday/domain/recovery/recovery.dart';

import '../generator/smart_support.dart';

/// The cardio coach plugged into the Smart workout's conditioning seam.
void main() {
  const planner = CardioConditioning();
  const fatLoss = TrainingProfile(goal: TrainingGoal.loseFat);
  final rowerGym = Gym(
    id: 'g',
    name: 'Rower gym',
    equipment: {GymItem.rowingMachine, GymItem.dumbbell},
  );

  ConditioningBlock? planFor(
    TrainingProfile profile, {
    int minutes = 60,
    Gym? gym,
    RecoveryState? recovery,
  }) => planner.plan(
    ConditioningRequest(
      profile: profile,
      sessionMinutes: minutes,
      gym: gym,
      recovery: recovery,
    ),
  );

  test('no block where the default has none', () {
    expect(planFor(const TrainingProfile(), minutes: 45), isNull);
    expect(planFor(const TrainingProfile(), minutes: 90), isNull);
    expect(planFor(fatLoss, minutes: 20), isNull);
  });

  test('a chosen warm-up opens the session easy, without RIR', () {
    final block = planner.plan(
      ConditioningRequest(
        profile: const TrainingProfile(),
        sessionMinutes: 60,
        gym: rowerGym,
        choice: CardioBlockChoice.warmUp,
      ),
    )!;
    expect(block.placement, CardioBlockPlacement.warmUp);
    expect(block.minutes, 5);
    expect(block.slot!.sets.single.type, SetType.warmup);
    expect(block.slot!.sets.single.rir, isNull);
  });

  test('a long fat-loss session ends with a zone 2 block', () {
    final block = planFor(fatLoss, minutes: 90, gym: rowerGym)!;
    expect(block.placement, CardioBlockPlacement.zone2);
    expect(block.minutes, inInclusiveRange(15, 20));
    expect(block.slot!.sets.every((set) => set.cardio!.effort <= 4), isTrue);
  });

  test('the lifter\'s choice wins over the goal', () {
    ConditioningBlock? chosen(CardioBlockChoice choice) => planner.plan(
      ConditioningRequest(
        profile: const TrainingProfile(goal: TrainingGoal.getStronger),
        sessionMinutes: 45,
        gym: rowerGym,
        choice: choice,
      ),
    );
    expect(
      chosen(CardioBlockChoice.zone2)!.placement,
      CardioBlockPlacement.zone2,
    );
    // Never a hard finisher for a lifting-first goal.
    final finisher = chosen(CardioBlockChoice.finisher)!;
    expect(finisher.slot!.sets.every((s) => s.cardio!.effort <= 4), isTrue);
    expect(planFor(fatLoss, gym: rowerGym), isNotNull);
    expect(
      planner.plan(
        ConditioningRequest(
          profile: fatLoss,
          sessionMinutes: 60,
          choice: CardioBlockChoice.none,
        ),
      ),
      isNull,
    );
  });

  test('fresh legs and fat loss: a HIIT finisher on the gym machine', () {
    final block = planFor(fatLoss, gym: rowerGym)!;
    final rowing = cardioExerciseId(CardioModality.rowing);
    expect(block.exerciseId, rowing);
    expect(block.minutes, inInclusiveRange(8, 15));
    final slot = block.slot!;
    expect(slot.id, conditioningSlotId);
    expect(slot.exerciseId, rowing);
    expect(slot.inputMode, SetInputMode.distance);
    expect(slot.sets.where((set) => set.cardio?.effort == 9), isNotEmpty);
    // Never a target RIR on cardio.
    expect(slot.sets.every((set) => set.rir == null), isTrue);
  });

  test('tired legs: easy minutes on the gentlest machine', () {
    final tired = RecoveryState(now, {
      for (final muscle in recoveryMuscles)
        muscle: MuscleRecovery(
          muscle: muscle,
          freshness: muscle == Muscle.quads ? 0.3 : 1,
        ),
    });
    final block = planFor(fatLoss, gym: rowerGym, recovery: tired)!;
    expect(block.slot!.sets.every((set) => set.cardio!.effort <= 4), isTrue);
  });

  test('outside only when the gym has no cardio machine', () {
    final bare = Gym(id: 'b', name: 'Bare', equipment: {GymItem.dumbbell});
    final block = planFor(fatLoss, gym: bare)!;
    expect(
      block.exerciseId,
      anyOf(
        cardioExerciseId(CardioModality.outdoorRun),
        cardioExerciseId(CardioModality.walk),
      ),
    );
  });

  test('the Smart workout ends with the block when it starts', () {
    final workout = generateSmartWorkout(
      SmartRequest(
        exercises: library,
        workouts: const [],
        now: now,
        minutes: 60,
        profile: fatLoss,
        gym: commercial,
        conditioning: const CardioConditioning(),
      ),
    );
    final block = workout.conditioning!;
    final plan = workout.planToStart('Smart');
    expect(plan.slots.last.id, conditioningSlotId);
    expect(plan.slots.last.exerciseId, block.exerciseId);
    expect(plan.slots.where((s) => s.id == conditioningSlotId), hasLength(1));
    // Lifting plus the block still fits the hour.
    expect(workout.estimatedMinutes, lessThanOrEqualTo(66));
    // The lifts before it are the generator's own.
    expect(
      plan.slots.take(plan.slots.length - 1).map((Slot s) => s.id),
      everyElement(startsWith('s')),
    );
  });

  group('with the lifter\'s settings', () {
    const prefs = CardioPrefs(
      weeklyMinutes: 90,
      afterLifting: CardioShape(
        on: true,
        minutes: 12,
        activity: CardioModality.rowing,
      ),
    );
    ConditioningBlock? block(
      CardioPrefs prefs, {
      int? minutesLeft,
      WorkoutFocus? focus,
      CardioBlockChoice choice = CardioBlockChoice.auto,
    }) => CardioConditioning(prefs: prefs, minutesLeft: minutesLeft).plan(
      ConditioningRequest(
        profile: const TrainingProfile(),
        sessionMinutes: 60,
        gym: rowerGym,
        focus: focus,
        choice: choice,
      ),
    );

    test('a lifting day gets the block at its length and activity', () {
      final b = block(prefs, minutesLeft: 60)!;
      expect(b.minutes, 12);
      expect(b.placement, CardioBlockPlacement.zone2);
      expect(b.exerciseId, cardioExerciseId(CardioModality.rowing));
    });

    test('a leg day caps it at $legDayBlockMinutes minutes', () {
      final long = prefs.copyWith(
        afterLifting: const CardioShape(on: true, minutes: 25),
      );
      expect(
        block(long, minutesLeft: 60, focus: WorkoutFocus.legs)!.minutes,
        legDayBlockMinutes,
      );
      expect(
        block(long, minutesLeft: 60, focus: WorkoutFocus.upper)!.minutes,
        25,
      );
    });

    test('none when the kind is off or the target is met', () {
      expect(block(prefs, minutesLeft: 0), isNull);
      expect(
        block(
          prefs.copyWith(afterLifting: const CardioShape(minutes: 12)),
          minutesLeft: 60,
        ),
        isNull,
      );
    });

    test("the week plan's block for the day sets its length", () {
      ConditioningBlock? planned(int? left, {WorkoutFocus? focus}) =>
          CardioConditioning(
            prefs: prefs,
            minutesLeft: left,
            plannedMinutes: 30,
          ).plan(
            ConditioningRequest(
              profile: const TrainingProfile(),
              sessionMinutes: 60,
              gym: rowerGym,
              focus: focus,
            ),
          );
      expect(planned(60)!.minutes, 30);
      expect(planned(60, focus: WorkoutFocus.legs)!.minutes, 15);
      expect(planned(0), isNull);
    });

    test('zone 2 asked for (a leg day ahead) is the lifter\'s own block', () {
      final b = block(prefs, minutesLeft: 60, choice: CardioBlockChoice.zone2);
      expect(b!.minutes, 12);
      expect(b.exerciseId, cardioExerciseId(CardioModality.rowing));
    });

    test('a block chosen by hand is still given after the target', () {
      final b = block(prefs, minutesLeft: 0, choice: CardioBlockChoice.zone2);
      expect(b, isNotNull);
    });
  });
}
