import '../cardio/cardio.dart';
import '../cardio/cardio_modality.dart';
import '../model/workout.dart';
import '../stats/records.dart';
import '../stats/training_sets.dart';
import '../week_plan/calendar_day.dart';

/// One session finished on a day, in the numbers that say most about it:
/// lifting by its sets and volume, cardio by its distance, both by how
/// long they took and the records they set.
class SessionSummary {
  const SessionSummary({
    required this.workoutId,
    required this.title,
    required this.isCardio,
    required this.startedAt,
    this.duration,
    this.sets = 0,
    this.volumeKg = 0,
    this.meters = 0,
    this.records = const {},
    this.modality,
    this.importedFrom,
  });

  final String workoutId;

  /// Its name: the program day, the routine or what it was named.
  final String title;

  /// Done as cardio alone: no lifting in it.
  final bool isCardio;
  final DateTime startedAt;
  final Duration? duration;

  /// Work sets; warm-ups are not counted.
  final int sets;
  final double volumeKg;

  /// The distance of its exercises done as cardio.
  final num meters;

  /// The records it set, by exercise.
  final Map<String, Set<RecordKind>> records;

  /// What its cardio was done on, where it is cardio.
  final CardioModality? modality;

  /// The health store another app recorded it in; `null` for this app's.
  final String? importedFrom;

  int get recordCount => records.values.fold(0, (n, kinds) => n + kinds.length);
}

/// A day's finished sessions, first to last, and what they come to.
class DaySummary {
  const DaySummary(this.sessions);

  static const empty = DaySummary([]);

  final List<SessionSummary> sessions;

  bool get isEmpty => sessions.isEmpty;

  /// How long the sessions took together.
  Duration get duration => sessions.fold(
    Duration.zero,
    (sum, s) => sum + (s.duration ?? Duration.zero),
  );

  int get sets => sessions.fold(0, (n, s) => n + s.sets);
  double get volumeKg => sessions.fold(0, (n, s) => n + s.volumeKg);
  num get meters => sessions.fold<num>(0, (n, s) => n + s.meters);
  int get recordCount => sessions.fold(0, (n, s) => n + s.recordCount);

  /// The exercises that set a record, each once, in the order trained.
  List<String> get recordExerciseIds => [
    ...{for (final s in sessions) ...s.records.keys},
  ];

  /// Whether any session was lifting.
  bool get hasLifting => sessions.any((s) => !s.isCardio);
}

/// What was finished on [day]: every workout of [log] started that day
/// and completed, lifting and cardio alike, imported ones too, with the
/// records each set ([records], from `recordsByWorkout` over the whole
/// log so a record counts against everything before it). [titleOf] names
/// a workout; [modalities] says what each cardio workout was done on.
/// A workout still open is not in it.
DaySummary daySummary({
  required Iterable<Workout> log,
  required CalendarDay day,
  required String Function(Workout workout) titleOf,
  Set<String> distanceIds = const {},
  Map<String, Map<String, Set<RecordKind>>> records = const {},
  Map<String, CardioModality> modalities = const {},
}) {
  final done = [
    for (final w in log)
      if (w.completedAt != null && CalendarDay.of(w.startedAt) == day) w,
  ]..sort((a, b) => a.startedAt.compareTo(b.startedAt));
  return DaySummary([
    for (final w in done)
      _summaryOf(
        w,
        title: titleOf(w),
        distanceIds: distanceIds,
        records: records[w.id] ?? const {},
        modality: modalities[w.id],
      ),
  ]);
}

SessionSummary _summaryOf(
  Workout workout, {
  required String title,
  required Set<String> distanceIds,
  required Map<String, Set<RecordKind>> records,
  CardioModality? modality,
}) {
  final withSets = workout.exercises.where((e) => e.sets.isNotEmpty);
  final isCardio =
      withSets.isNotEmpty &&
      withSets.every((e) => isCardioExercise(e, distanceIds));
  final lifting = [
    for (final e in withSets)
      if (!isCardioExercise(e, distanceIds)) ...e.sets,
  ];
  return SessionSummary(
    workoutId: workout.id,
    title: title,
    isCardio: isCardio,
    startedAt: workout.startedAt,
    duration: workoutDuration(workout),
    sets: workSetCount(lifting),
    volumeKg: volumeOf(lifting),
    meters: CardioTotals.ofWorkout(workout, distanceIds: distanceIds).meters,
    records: records,
    modality: isCardio ? modality : null,
    importedFrom: workout.importedFrom,
  );
}
