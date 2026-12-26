import 'package:health/health.dart';

/// What the app reads and writes in the health store, with the access it
/// asks for. On [android] every permission behind it is declared in the
/// manifest too: Health Connect never grants one that is not.
Map<HealthDataType, HealthDataAccess> healthAccess({required bool android}) => {
  // Read too: workouts other apps and devices record come in as cardio.
  HealthDataType.WORKOUT: HealthDataAccess.READ_WRITE,
  // The distance of a workout is a record of its own in Health Connect,
  // and the plugin writes no workout with a distance it may not write.
  if (android) HealthDataType.DISTANCE_DELTA: HealthDataAccess.WRITE,
  // The GPS route of an outing, with its workout. The health store asks
  // for it as a type of its own, so the lifter can leave it out.
  HealthDataType.WORKOUT_ROUTE: HealthDataAccess.WRITE,
  HealthDataType.WEIGHT: HealthDataAccess.READ_WRITE,
  // Read too: a smart scale's body fat and lean mass show on Body.
  HealthDataType.BODY_FAT_PERCENTAGE: HealthDataAccess.READ_WRITE,
  HealthDataType.LEAN_BODY_MASS: HealthDataAccess.READ,
  HealthDataType.RESTING_HEART_RATE: HealthDataAccess.READ,
  // The heart rate during workouts other apps recorded: how hard they were.
  HealthDataType.HEART_RATE: HealthDataAccess.READ,
  HealthDataType.SLEEP_ASLEEP: HealthDataAccess.READ,
  HealthDataType.SLEEP_LIGHT: HealthDataAccess.READ,
  HealthDataType.SLEEP_DEEP: HealthDataAccess.READ,
  HealthDataType.SLEEP_REM: HealthDataAccess.READ,
};

/// The read-only types of Wellness (docs/WELLNESS.md §1.1) besides sleep,
/// the night's temperature, heart rate and resting heart rate, which the
/// app read before.
const wellnessSignalTypes = [
  HealthDataType.HEART_RATE_VARIABILITY_SDNN,
  HealthDataType.HEART_RATE_VARIABILITY_RMSSD,
  HealthDataType.RESPIRATORY_RATE,
  HealthDataType.BLOOD_OXYGEN,
  HealthDataType.STEPS,
  HealthDataType.ACTIVE_ENERGY_BURNED,
  HealthDataType.VO2_MAX,
];
