import 'dart:io';

import 'package:soretoday/domain/generator/ahead_plan.dart';
import 'package:soretoday/domain/generator/conditioning.dart';
import 'package:soretoday/domain/generator/smart_readiness.dart';
import 'package:soretoday/domain/generator/smart_generator.dart';
import 'package:soretoday/domain/generator/session_target.dart';
import 'package:soretoday/domain/generator/smart_workout.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/profile/exercise_preference.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/recovery/recovery.dart';

import '../../support/workout_builders.dart';

/// The library the app ships with, by id.
final Map<String, Exercise> library = {
  for (final entry in decodeExerciseLibrary(
    File('assets/library/exercises.json').readAsStringSync(),
  ).entries)
    entry.toExercise().id: entry.toExercise(),
};

/// The library exercise called exactly [name].
Exercise named(String name) => library.values.firstWhere(
  (e) => e.name == name,
  orElse: () {
    throw StateError('no exercise called $name');
  },
);

final commercial = Gym(
  id: 'big',
  name: 'Big',
  equipment: GymPreset.commercial.equipment,
);
final home = Gym(id: 'home', name: 'Home', equipment: GymPreset.home.equipment);

final now = DateTime(2026, 12, 8, 17);

SmartWorkout smart({
  int minutes = 60,
  TrainingProfile profile = const TrainingProfile(),
  ExercisePreferences preferences = const ExercisePreferences(),
  SessionChoice choice = const AutoSession(),
  Gym? gym,
  List<Workout> workouts = const [],
  RecoveryState? recovery,
  int seed = 1,
  AheadAdjustment ahead = AheadAdjustment.none,
  ReadinessAdjustment readiness = ReadinessAdjustment.none,
  ConditioningPlanner conditioning = const DefaultConditioning(),
  CardioBlockChoice cardio = CardioBlockChoice.auto,
}) => generateSmartWorkout(
  SmartRequest(
    exercises: library,
    workouts: workouts,
    now: now,
    minutes: minutes,
    profile: profile,
    preferences: preferences,
    choice: choice,
    gym: gym ?? commercial,
    recovery: recovery,
    ahead: ahead,
    readiness: readiness,
    conditioning: conditioning,
    cardio: cardio,
    seed: seed,
  ),
);

List<String> idsOf(SmartWorkout workout) => [
  for (final slot in workout.routine.slots) slot.exerciseId,
];

/// A workout [daysAgo] days before [now] with [sets] of `weight × reps`
/// for [exerciseId].
Workout trained(
  String exerciseId,
  int daysAgo,
  List<(num, int)> sets, {
  String? id,
}) => workoutOn(now.subtract(Duration(days: daysAgo)), {
  exerciseId: [for (final (weight, reps) in sets) loggedSet(weight, reps)],
}, id: id ?? 'w$daysAgo-$exerciseId');
