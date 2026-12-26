import '../cardio/cardio.dart';
import '../model/workout.dart';
import '../settings/distance_unit.dart';
import 'exercise_sessions.dart';
import 'one_rep_max.dart';
import 'training_sets.dart';

/// The kinds of personal record an exercise keeps.
enum RecordKind {
  weight,
  oneRepMax,
  reps,
  volume,

  /// The longest distance in one set.
  distance,

  /// The longest time in one set of an exercise done as cardio.
  duration,

  /// The fastest pace of a set with a time and a distance; lower is better.
  pace,
}

/// A best value and the workout it comes from.
class RecordEntry {
  const RecordEntry({
    required this.kind,
    required this.value,
    required this.at,
    required this.workoutId,
    this.weight,
    this.reps,
    this.seconds,
    this.meters,
  });

  final RecordKind kind;

  /// Kilograms for [RecordKind.weight], [RecordKind.oneRepMax] and
  /// [RecordKind.volume]; repetitions for [RecordKind.reps]; metres for
  /// [RecordKind.distance]; seconds for [RecordKind.duration]; seconds per
  /// kilometre for [RecordKind.pace].
  final double value;
  final DateTime at;
  final String workoutId;

  /// The set behind the record, where there is one.
  final num? weight;
  final int? reps;

  /// The time and distance of the set behind a cardio record.
  final int? seconds;
  final num? meters;
}

/// The bests of one exercise over all its sessions.
class ExerciseRecords {
  const ExerciseRecords(this._entries);

  final Map<RecordKind, RecordEntry> _entries;

  static const none = ExerciseRecords({});

  /// The heaviest weight lifted.
  RecordEntry? get weight => _entries[RecordKind.weight];

  /// The best estimated one-rep max.
  RecordEntry? get oneRepMax => _entries[RecordKind.oneRepMax];

  /// Most reps in one set, with the weight they were done at.
  RecordEntry? get reps => _entries[RecordKind.reps];

  /// The most volume in one session.
  RecordEntry? get volume => _entries[RecordKind.volume];

  /// The longest distance in one set.
  RecordEntry? get distance => _entries[RecordKind.distance];

  /// The longest time in one set of an exercise done as cardio.
  RecordEntry? get duration => _entries[RecordKind.duration];

  /// The fastest pace, in seconds per kilometre.
  RecordEntry? get pace => _entries[RecordKind.pace];

  bool get isEmpty => _entries.isEmpty;

  RecordEntry? operator [](RecordKind kind) => _entries[kind];
}

/// Bests over [sessions]. The earliest session that reached a value holds
/// the record. [byDistance] says the exercise is logged by distance, so a
/// time without a distance is a cardio record too; a set with a distance
/// always is one.
ExerciseRecords recordsOf(
  Iterable<ExerciseSession> sessions, {
  bool byDistance = false,
}) {
  final best = <RecordKind, RecordEntry>{};
  for (final session in sessions) {
    for (final entry in _candidates(session, byDistance: byDistance)) {
      final known = best[entry.kind];
      if (known == null || _beats(entry, known)) best[entry.kind] = entry;
    }
  }
  return ExerciseRecords(best);
}

/// The records [session] set against everything in [earlier]. The very
/// first session of an exercise sets none: there was nothing to beat.
Set<RecordKind> recordsBrokenBy(
  ExerciseSession session,
  ExerciseRecords earlier, {
  bool byDistance = false,
}) {
  if (earlier.isEmpty) return const {};
  return {
    for (final entry in _candidates(session, byDistance: byDistance))
      if (earlier[entry.kind] case final known? when _beats(entry, known))
        entry.kind,
  };
}

/// For every workout that set a record, the kinds it set per exercise.
/// Workouts are judged in the order they were trained. [distanceIds] are
/// the exercises logged by distance (see [recordsOf]).
Map<String, Map<String, Set<RecordKind>>> recordsByWorkout(
  Iterable<Workout> workouts, {
  Set<String> distanceIds = const {},
}) {
  final ordered = workouts.toList()
    ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
  final history = <String, List<ExerciseSession>>{};
  final found = <String, Map<String, Set<RecordKind>>>{};
  for (final workout in ordered) {
    final ids = {for (final e in workout.exercises) e.exerciseId};
    for (final id in ids) {
      final session = sessionsOf(id, [workout]).firstOrNull;
      if (session == null) continue;
      final earlier = history.putIfAbsent(id, () => []);
      final byDistance = distanceIds.contains(id);
      final broken = recordsBrokenBy(
        session,
        recordsOf(earlier, byDistance: byDistance),
        byDistance: byDistance,
      );
      if (broken.isNotEmpty) {
        found.putIfAbsent(workout.id, () => {})[id] = broken;
      }
      earlier.add(session);
    }
  }
  return found;
}

bool _beats(RecordEntry entry, RecordEntry known) {
  if (entry.kind == RecordKind.pace) return entry.value < known.value;
  if (entry.value != known.value) return entry.value > known.value;
  // Most reps: the same count at a heavier weight is the better set.
  return entry.kind == RecordKind.reps &&
      (entry.weight ?? 0) > (known.weight ?? 0);
}

Iterable<RecordEntry> _candidates(
  ExerciseSession session, {
  required bool byDistance,
}) sync* {
  RecordEntry entry(RecordKind kind, double value, [LoggedSet? set]) =>
      RecordEntry(
        kind: kind,
        value: value,
        at: session.at,
        workoutId: session.workoutId,
        weight: set?.weight,
        reps: set?.reps,
        seconds: set?.seconds,
        meters: set?.meters,
      );
  for (final set in session.workSets) {
    final weight = set.weight, reps = set.reps;
    if (weight != null && weight > 0 && (reps == null || reps > 0)) {
      yield entry(RecordKind.weight, weight.toDouble(), set);
    }
    final max = estimateOneRepMax(weight, reps);
    if (max != null) yield entry(RecordKind.oneRepMax, max, set);
    if (reps != null && reps > 0) {
      yield entry(RecordKind.reps, reps.toDouble(), set);
    }
  }
  if (session.volume > 0) yield entry(RecordKind.volume, session.volume);
  for (final set in session.workSets) {
    final seconds = set.seconds, meters = set.meters;
    if (meters == null && !byDistance) continue;
    if (meters != null && meters > 0) {
      yield entry(RecordKind.distance, meters.toDouble(), set);
    }
    if (seconds != null && seconds > 0) {
      yield entry(RecordKind.duration, seconds.toDouble(), set);
    }
    if (paceOf(seconds, meters, DistanceUnit.km) case final pace?) {
      yield entry(RecordKind.pace, pace, set);
    }
  }
}

/// Whether [set] is the one that holds [record].
bool isRecordSet(LoggedSet set, RecordEntry? record) =>
    record != null &&
    isWorkSet(set) &&
    set.weight == record.weight &&
    set.reps == record.reps &&
    set.seconds == record.seconds &&
    set.meters == record.meters;
