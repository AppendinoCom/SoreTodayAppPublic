import '../body/measurement.dart';
import '../body_weight/body_weight.dart';
import '../model/program.dart';
import '../model/routine.dart';
import '../model/workout.dart';
import '../settings/distance_unit.dart';
import '../settings/weight_unit.dart';
import '../week_plan/calendar_day.dart';
import '../wellness/check_in.dart';
import '../wellness/readiness_answer.dart';
import '../wellness/wellness_day.dart';
import 'csv_columns.dart';
import 'csv_format.dart';
import 'wellness_csv.dart';
import '../model/workout_time.dart';

/// Everything the CSV export is made of, as plain data: read from the
/// database first, so the files can be written away from the screen.
class CsvExportInput {
  const CsvExportInput({
    required this.workouts,
    required this.exerciseNames,
    this.programs = const {},
    this.notes = const [],
    this.weighIns = const [],
    this.measurements = const [],
    this.wellnessDays = const [],
    this.wellnessStrain = const {},
    this.wellnessSleep = const {},
    this.wellnessReadiness = const {},
    this.wellnessCheckIns = const [],
    this.wellnessAnswers = const {},
    this.weightUnit = WeightUnit.kg,
    this.distanceUnit = DistanceUnit.km,
  });

  /// Oldest first.
  final List<Workout> workouts;

  /// Exercise id to the name the lifter sees.
  final Map<String, String> exerciseNames;

  /// Program id to program, for the names of program days.
  final Map<String, Program> programs;
  final List<ExerciseNote> notes;
  final List<WeighIn> weighIns;
  final List<Measurement> measurements;

  /// The stored wellness days and the Strain of each, as calculated at
  /// export.
  final List<WellnessDay> wellnessDays;
  final Map<CalendarDay, int> wellnessStrain;

  /// The Sleep score of each day with a scored night, as calculated at
  /// export.
  final Map<CalendarDay, int> wellnessSleep;

  /// The Readiness of each day with a score, as calculated at export.
  final Map<CalendarDay, int> wellnessReadiness;

  /// The stored check-ins; their answers join the rows of their days.
  final List<CheckIn> wellnessCheckIns;

  /// What the lifter answered to each day's Readiness offer; it joins the
  /// row of its day.
  final Map<CalendarDay, ReadinessChoice> wellnessAnswers;
  final WeightUnit weightUnit;
  final DistanceUnit distanceUnit;
}

/// One file of the export.
class CsvFile {
  const CsvFile(this.name, this.text);

  final String name;
  final String text;
}

const workoutsFileName = 'workouts.csv';
const bodyWeightFileName = 'body_weight.csv';
const measurementsFileName = 'measurements.csv';

/// The files of the export that have at least one row, in a fixed order.
List<CsvFile> buildCsvExport(CsvExportInput input) => [
  if (workoutsCsv(input) case final text?) CsvFile(workoutsFileName, text),
  if (bodyWeightCsv(input.weighIns, input.weightUnit) case final text?)
    CsvFile(bodyWeightFileName, text),
  if (measurementsCsv(input.measurements, input.weightUnit) case final text?)
    CsvFile(measurementsFileName, text),
  if (wellnessCsv(
        input.wellnessDays,
        input.wellnessStrain,
        checkIns: input.wellnessCheckIns,
        sleep: input.wellnessSleep,
        readiness: input.wellnessReadiness,
        choices: input.wellnessAnswers,
      )
      case final text?)
    CsvFile(wellnessFileName, text),
];

/// One row per logged set, oldest workout first; `null` when nothing was
/// logged. A workout or an exercise without a logged set has no row.
String? workoutsCsv(CsvExportInput input) {
  final out = StringBuffer(csvByteOrderMark);
  writeCsvRecord(out, WorkoutColumns.all);
  final notes = _NoteIndex(input.notes);
  var rows = 0;
  for (final workout in input.workouts) {
    final head = _workoutFields(workout, input);
    final readiness = workout.readiness?.level.name ?? '';
    for (final exercise in workout.exercises) {
      if (exercise.sets.isEmpty) continue;
      final name =
          input.exerciseNames[exercise.exerciseId] ?? exercise.exerciseId;
      final note = notes.during(workout, exercise.exerciseId);
      for (final set in exercise.sets) {
        writeCsvRecord(out, [
          ...head,
          name,
          ..._setFields(set, input),
          note,
          readiness,
        ]);
        rows++;
      }
    }
  }
  return rows == 0 ? null : out.toString();
}

/// The weigh-ins, oldest first, in the lifter's unit; `null` for none.
String? bodyWeightCsv(List<WeighIn> weighIns, WeightUnit unit) {
  if (weighIns.isEmpty) return null;
  final out = StringBuffer(csvByteOrderMark);
  writeCsvRecord(out, BodyWeightColumns.all);
  for (final weighIn in sortedByDay(weighIns)) {
    writeCsvRecord(out, [
      weighIn.day.toIso(),
      csvNumber(unit.fromKg(weighIn.kilograms)),
      unit.name,
    ]);
  }
  return out.toString();
}

/// The body measurements, oldest first, lengths in cm or inches as go
/// with [unit], body fat in percent; `null` for none.
String? measurementsCsv(List<Measurement> measurements, WeightUnit unit) {
  if (measurements.isEmpty) return null;
  final ordered = [...measurements]
    ..sort((a, b) {
      final byDay = a.day.compareTo(b.day);
      return byDay != 0 ? byDay : a.kind.index.compareTo(b.kind.index);
    });
  final out = StringBuffer(csvByteOrderMark);
  writeCsvRecord(out, MeasurementColumns.all);
  for (final measurement in ordered) {
    final kind = measurement.kind;
    writeCsvRecord(out, [
      measurement.day.toIso(),
      kind.wire,
      csvNumber(shownValue(kind, unit, measurement.value)),
      !kind.isLength
          ? '%'
          : LengthUnit.of(unit) == LengthUnit.cm
          ? 'cm'
          : 'in',
    ]);
  }
  return out.toString();
}

/// The columns from `workout_id` to `program_week`.
List<String> _workoutFields(Workout workout, CsvExportInput input) {
  final position = workout.position;
  final program = position == null ? null : input.programs[position.programId];
  final end = workout.completedAt;
  final duration = end == null ? null : activeTime(workout, end).inSeconds;
  return [
    workout.id,
    csvMoment(workout.startedAt),
    csvMoment(end),
    duration == null || duration < 0 ? '' : '$duration',
    _workoutName(workout, program) ?? '',
    program?.name ?? '',
    position == null || (program?.weeks.isEmpty ?? true)
        ? ''
        : '${position.weekNumber}',
  ];
}

String? _workoutName(Workout workout, Program? program) {
  final named = workout.name ?? workout.plan?.name;
  if (named != null && named.isNotEmpty) return named;
  final dayId = workout.position?.dayId;
  for (final day in program?.days ?? const <Routine>[]) {
    if (day.id == dayId) return day.name;
  }
  return null;
}

/// The columns from `set_type` to `effort`.
List<String> _setFields(LoggedSet set, CsvExportInput input) {
  final weight = set.weight;
  final meters = set.meters;
  final rir = set.rir;
  final cardio = set.cardio;
  return [
    setTypeLabel(set.type),
    '${set.index + 1}',
    weight == null ? '' : csvNumber(input.weightUnit.fromKg(weight)),
    weight == null ? '' : input.weightUnit.name,
    set.weightText ?? '',
    csvNumber(set.reps),
    csvNumber(rir),
    rir == null ? '' : csvNumber(10 - rir),
    csvNumber(set.seconds),
    meters == null
        ? ''
        : csvNumber(input.distanceUnit.fromMeters(meters), decimals: 6),
    meters == null ? '' : input.distanceUnit.name,
    csvNumber(set.restSecondsActual),
    csvNumber(cardio?.incline),
    csvNumber(cardio?.level),
    csvNumber(cardio?.cadence),
    csvNumber(cardio?.heartRate),
    csvNumber(cardio?.calories),
    csvNumber(cardio?.elevation),
    csvNumber(cardio?.poolLength),
    csvNumber(cardio?.laps),
    cardio?.stroke?.name ?? '',
    csvNumber(cardio?.effort),
  ];
}

/// The lifter's notes by exercise, to find the ones of a workout.
class _NoteIndex {
  _NoteIndex(List<ExerciseNote> notes) {
    for (final note in notes) {
      _byExercise.putIfAbsent(note.exerciseId, () => []).add(note);
    }
  }

  final _byExercise = <String, List<ExerciseNote>>{};

  /// The notes on [exerciseId] written for [workout], one per line: those
  /// written while it ran, and those of its program day.
  String during(Workout workout, String exerciseId) {
    final notes = _byExercise[exerciseId];
    if (notes == null) return '';
    final start = workout.startedAt;
    final end = workout.completedAt ?? start;
    return [
      for (final note in notes)
        if (!note.createdAt.isBefore(start) && !note.createdAt.isAfter(end) ||
            _samePosition(note.position, workout.position))
          note.text,
    ].join('\n');
  }
}

bool _samePosition(ProgramPosition? a, ProgramPosition? b) =>
    a != null &&
    b != null &&
    a.programId == b.programId &&
    a.cycle == b.cycle &&
    a.weekNumber == b.weekNumber &&
    a.dayId == b.dayId;
