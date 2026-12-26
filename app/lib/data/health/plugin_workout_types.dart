import 'package:health/health.dart';

import '../../domain/health/health_store.dart';

/// The distance of a workout in metres; `null` without one or in a unit
/// not known.
int? metersOf(WorkoutHealthValue value) {
  final distance = value.totalDistance;
  if (distance == null || distance <= 0) return null;
  return switch (value.totalDistanceUnit) {
    null || HealthDataUnit.METER => distance,
    HealthDataUnit.MILE => (distance * 1609.344).round(),
    _ => null,
  };
}

/// Whether the store says a workout was done indoors: a treadmill run or
/// a stationary ride by its type (Health Connect; the plugin also names an
/// Apple Health run with the indoor flag RUNNING_TREADMILL), or the flag
/// itself.
bool isIndoor(WorkoutHealthValue value) =>
    value.indoorWorkout == true ||
    switch (value.workoutActivityType) {
      HealthWorkoutActivityType.RUNNING_TREADMILL ||
      HealthWorkoutActivityType.WALKING_TREADMILL ||
      HealthWorkoutActivityType.BIKING_STATIONARY => true,
      _ => false,
    };

/// How a workout the store files as [type] is read here.
HealthWorkoutType workoutTypeOf(HealthWorkoutActivityType type) =>
    switch (type) {
      HealthWorkoutActivityType.TRADITIONAL_STRENGTH_TRAINING ||
      HealthWorkoutActivityType.FUNCTIONAL_STRENGTH_TRAINING ||
      HealthWorkoutActivityType.STRENGTH_TRAINING ||
      HealthWorkoutActivityType.WEIGHTLIFTING ||
      HealthWorkoutActivityType.CALISTHENICS ||
      HealthWorkoutActivityType.CORE_TRAINING => HealthWorkoutType.strength,
      HealthWorkoutActivityType.RUNNING ||
      HealthWorkoutActivityType.RUNNING_TREADMILL ||
      HealthWorkoutActivityType.TRACK_AND_FIELD => HealthWorkoutType.running,
      HealthWorkoutActivityType.WALKING ||
      HealthWorkoutActivityType.WALKING_TREADMILL => HealthWorkoutType.walking,
      HealthWorkoutActivityType.BIKING ||
      HealthWorkoutActivityType.BIKING_STATIONARY ||
      HealthWorkoutActivityType.HAND_CYCLING => HealthWorkoutType.cycling,
      HealthWorkoutActivityType.ROWING ||
      HealthWorkoutActivityType.ROWING_MACHINE => HealthWorkoutType.rowing,
      HealthWorkoutActivityType.SWIMMING ||
      HealthWorkoutActivityType.SWIMMING_POOL ||
      HealthWorkoutActivityType.SWIMMING_OPEN_WATER =>
        HealthWorkoutType.swimming,
      HealthWorkoutActivityType.ELLIPTICAL => HealthWorkoutType.elliptical,
      HealthWorkoutActivityType.STAIRS ||
      HealthWorkoutActivityType.STAIR_CLIMBING ||
      HealthWorkoutActivityType.STAIR_CLIMBING_MACHINE ||
      HealthWorkoutActivityType.STEP_TRAINING => HealthWorkoutType.stairs,
      HealthWorkoutActivityType.HIGH_INTENSITY_INTERVAL_TRAINING ||
      HealthWorkoutActivityType.CROSS_TRAINING => HealthWorkoutType.hiit,
      HealthWorkoutActivityType.HIKING ||
      HealthWorkoutActivityType.SNOWSHOEING => HealthWorkoutType.hiking,
      HealthWorkoutActivityType.SOCCER => HealthWorkoutType.soccer,
      HealthWorkoutActivityType.TENNIS => HealthWorkoutType.tennis,
      HealthWorkoutActivityType.YOGA => HealthWorkoutType.yoga,
      HealthWorkoutActivityType.DOWNHILL_SKIING ||
      HealthWorkoutActivityType.CROSS_COUNTRY_SKIING ||
      HealthWorkoutActivityType.SKIING ||
      HealthWorkoutActivityType.SNOWBOARDING => HealthWorkoutType.skiing,
      HealthWorkoutActivityType.MIXED_CARDIO => HealthWorkoutType.mixedCardio,
      _ => HealthWorkoutType.other,
    };

/// The plugin's activity type of [type].
HealthWorkoutActivityType activityTypeOf(HealthWorkoutType type) =>
    switch (type) {
      HealthWorkoutType.strength =>
        HealthWorkoutActivityType.TRADITIONAL_STRENGTH_TRAINING,
      HealthWorkoutType.running => HealthWorkoutActivityType.RUNNING,
      HealthWorkoutType.cycling => HealthWorkoutActivityType.BIKING,
      HealthWorkoutType.rowing => HealthWorkoutActivityType.ROWING,
      HealthWorkoutType.walking => HealthWorkoutActivityType.WALKING,
      HealthWorkoutType.swimming => HealthWorkoutActivityType.SWIMMING,
      HealthWorkoutType.elliptical => HealthWorkoutActivityType.ELLIPTICAL,
      HealthWorkoutType.stairs => HealthWorkoutActivityType.STAIRS,
      HealthWorkoutType.hiit =>
        HealthWorkoutActivityType.HIGH_INTENSITY_INTERVAL_TRAINING,
      HealthWorkoutType.hiking => HealthWorkoutActivityType.HIKING,
      HealthWorkoutType.soccer => HealthWorkoutActivityType.SOCCER,
      HealthWorkoutType.tennis => HealthWorkoutActivityType.TENNIS,
      HealthWorkoutType.yoga => HealthWorkoutActivityType.YOGA,
      HealthWorkoutType.skiing => HealthWorkoutActivityType.DOWNHILL_SKIING,
      HealthWorkoutType.other => HealthWorkoutActivityType.OTHER,
      HealthWorkoutType.mixedCardio => HealthWorkoutActivityType.MIXED_CARDIO,
    };
