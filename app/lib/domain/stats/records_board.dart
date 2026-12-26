import 'package:collection/collection.dart';

import '../cardio/cardio.dart';
import '../cardio/cardio_catalogue.dart';
import '../cardio/cardio_log.dart';
import '../cardio/cardio_modality.dart';
import '../model/exercise.dart';
import '../model/workout.dart';
import 'exercise_sessions.dart';
import 'records.dart';

/// The best lifts of one exercise: heaviest weight, best estimated
/// one-rep max and most reps in a set (at the heaviest weight for that
/// count), each with the workout and day it was set.
class LiftBests {
  const LiftBests({
    required this.exerciseId,
    required this.name,
    this.weight,
    this.oneRepMax,
    this.reps,
  });

  final String exerciseId;
  final String name;
  final RecordEntry? weight;
  final RecordEntry? oneRepMax;
  final RecordEntry? reps;

  /// The day of its newest record.
  DateTime get latest =>
      [weight, oneRepMax, reps].nonNulls.map((e) => e.at).max;
}

/// One cardio best: the session (or, for pace, the stretch of at least
/// 400 m) that set it.
class CardioBest {
  const CardioBest({
    required this.seconds,
    required this.meters,
    required this.at,
    required this.workoutId,
    required this.exerciseId,
  });

  final int seconds;
  final num meters;
  final DateTime at;
  final String workoutId;
  final String exerciseId;

  /// Seconds per kilometre; `null` without a distance.
  double? get pace => paceOf(seconds, meters, .km);
}

/// The bests of one cardio activity: longest, farthest and fastest pace.
class CardioBests {
  const CardioBests({
    required this.modality,
    required this.exerciseId,
    this.longest,
    this.farthest,
    this.fastest,
  });

  final CardioModality modality;

  /// The exercise it was last done as: where its history lives.
  final String exerciseId;
  final CardioBest? longest;
  final CardioBest? farthest;
  final CardioBest? fastest;

  /// The day of its newest best.
  DateTime get latest =>
      [longest, farthest, fastest].nonNulls.map((e) => e.at).max;
}

/// Every best of the log: lifts by exercise and cardio by activity, each
/// newest record first.
class RecordsBoard {
  const RecordsBoard({this.lifts = const [], this.cardio = const []});

  final List<LiftBests> lifts;
  final List<CardioBests> cardio;

  bool get isEmpty => lifts.isEmpty && cardio.isEmpty;
}

/// The bests of [workouts], from the same record rules as the exercise
/// history ([recordsOf]) and the cardio log ([cardioActivities]).
/// Exercises done as cardio (logged by distance, see [distanceIds], or
/// known activities) count only for cardio.
RecordsBoard recordsBoard({
  required List<Workout> workouts,
  required Map<String, Exercise> exercises,
}) {
  final distanceIds = distanceExerciseIds(exercises.values);
  final ids = {
    for (final w in workouts)
      for (final e in w.exercises)
        if (!isCardioExercise(e, distanceIds)) e.exerciseId,
  };
  final lifts = <LiftBests>[];
  for (final id in ids) {
    final exercise = exercises[id];
    if (exercise == null || modalityOfExercise(exercise) != null) continue;
    final records = recordsOf(sessionsOf(id, workouts));
    if (records.weight == null &&
        records.oneRepMax == null &&
        records.reps == null) {
      continue;
    }
    lifts.add(
      LiftBests(
        exerciseId: id,
        name: exercise.name,
        weight: records.weight,
        oneRepMax: records.oneRepMax,
        reps: records.reps,
      ),
    );
  }
  return RecordsBoard(
    lifts: _newestFirst(lifts, (l) => l.latest, (l) => l.name),
    cardio: _newestFirst(
      _cardioBests(cardioActivities(workouts, exercises)),
      (c) => c.latest,
      (c) => c.modality.name,
    ),
  );
}

List<T> _newestFirst<T>(
  List<T> items,
  DateTime Function(T) latest,
  String Function(T) name,
) => items.sorted((a, b) {
  final byDate = latest(b).compareTo(latest(a));
  return byDate != 0 ? byDate : name(a).compareTo(name(b));
});

List<CardioBests> _cardioBests(List<CardioActivity> activities) {
  final byModality = activities.groupListsBy((a) => a.modality);
  return [
    for (final MapEntry(key: modality, value: done) in byModality.entries)
      ?_bestsOf(modality, done),
  ];
}

/// [done] is oldest first: the first to reach a value keeps the record.
CardioBests? _bestsOf(CardioModality modality, List<CardioActivity> done) {
  CardioBest? longest, farthest, fastest;
  for (final a in done) {
    CardioBest best(int seconds, num meters) => CardioBest(
      seconds: seconds,
      meters: meters,
      at: a.at,
      workoutId: a.workoutId,
      exerciseId: a.exerciseId,
    );
    if (a.seconds > 0 && a.seconds > (longest?.seconds ?? 0)) {
      longest = best(a.seconds, a.meters);
    }
    if (a.meters > 0 && a.meters > (farthest?.meters ?? 0)) {
      farthest = best(a.seconds, a.meters);
    }
    for (final effort in a.efforts) {
      final candidate = best(effort.seconds, effort.meters);
      final pace = candidate.pace;
      if (pace != null && pace < (fastest?.pace ?? double.infinity)) {
        fastest = candidate;
      }
    }
  }
  if (longest == null && farthest == null && fastest == null) return null;
  return CardioBests(
    modality: modality,
    exerciseId: done.last.exerciseId,
    longest: longest,
    farthest: farthest,
    fastest: fastest,
  );
}

/// Whether [name] holds every word of [query], in any case; an empty
/// query matches everything.
bool matchesRecordQuery(String name, String query) {
  final words = query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty);
  final lower = name.toLowerCase();
  return words.every(lower.contains);
}
