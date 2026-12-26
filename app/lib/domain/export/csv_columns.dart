import '../model/planned_set.dart';

/// The columns of `workouts.csv`, in the order they are written. The
/// reader of the file (`domain/import/sore_today_reader.dart`) finds them
/// by these names, so a column moved or added by hand in a spreadsheet
/// still reads. `docs/CSV_EXPORT.md` says what each one holds.
abstract final class WorkoutColumns {
  static const workoutId = 'workout_id';
  static const startTime = 'start_time';
  static const endTime = 'end_time';
  static const durationSeconds = 'duration_seconds';
  static const workoutName = 'workout_name';
  static const program = 'program';
  static const programWeek = 'program_week';
  static const exercise = 'exercise';
  static const setType = 'set_type';
  static const setOrder = 'set_order';
  static const weight = 'weight';
  static const weightUnit = 'weight_unit';
  static const weightText = 'weight_text';
  static const reps = 'reps';
  static const rir = 'rir';
  static const rpe = 'rpe';
  static const seconds = 'seconds';
  static const distance = 'distance';
  static const distanceUnit = 'distance_unit';
  static const restSeconds = 'rest_seconds';
  static const incline = 'incline_percent';
  static const level = 'level';
  static const cadence = 'cadence';
  static const heartRate = 'heart_rate';
  static const calories = 'calories';
  static const elevation = 'elevation_m';
  static const poolLength = 'pool_length_m';
  static const laps = 'laps';
  static const stroke = 'stroke';
  static const effort = 'effort';
  static const exerciseNotes = 'exercise_notes';

  /// The level of the workout's Readiness mark (`hold` or `lighter`);
  /// empty for an ordinary workout (READINESS_PLAN.md §11.8).
  static const readiness = 'readiness';

  static const all = [
    workoutId,
    startTime,
    endTime,
    durationSeconds,
    workoutName,
    program,
    programWeek,
    exercise,
    setType,
    setOrder,
    weight,
    weightUnit,
    weightText,
    reps,
    rir,
    rpe,
    seconds,
    distance,
    distanceUnit,
    restSeconds,
    incline,
    level,
    cadence,
    heartRate,
    calories,
    elevation,
    poolLength,
    laps,
    stroke,
    effort,
    exerciseNotes,
    readiness,
  ];
}

/// The columns of `body_weight.csv`.
abstract final class BodyWeightColumns {
  static const all = ['date', 'weight', 'unit'];
}

/// The columns of `measurements.csv`.
abstract final class MeasurementColumns {
  static const all = ['date', 'kind', 'value', 'unit'];
}

/// How a kind of set is written in the `set_type` column.
String setTypeLabel(SetType type) => switch (type) {
  SetType.warmup => 'warmup',
  SetType.working => 'working',
  SetType.drop => 'drop',
  SetType.partial => 'partial',
  SetType.hold => 'hold',
  SetType.myoRep => 'myo_rep',
  SetType.extension => 'extension',
};
