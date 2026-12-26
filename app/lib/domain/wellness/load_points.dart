import '../cardio/cardio_catalogue.dart';
import '../cardio/cardio_intensity.dart';
import '../cardio/cardio_log.dart';
import '../model/exercise.dart';
import '../model/workout.dart';
import '../recovery/recovery.dart' show easySetRir;
import '../stats/training_sets.dart';
import '../week_plan/calendar_day.dart';
import 'load_rules.dart';

/// The cardio of one exercise in load points (docs/WELLNESS.md §4.1).
class CardioPoints {
  const CardioPoints({
    required this.exerciseId,
    required this.minutes,
    required this.points,
    this.zoneMinutes,
    this.weight,
  });

  final String exerciseId;

  /// The minutes it counts for.
  final double minutes;

  /// Minutes in each heart-rate zone (1 to 5) when a watch said; the
  /// points are then `Σ minutes × zoneWeights`.
  final List<double>? zoneMinutes;

  /// Without zones: the weight of one minute (`CardioIntensity.weight`).
  final double? weight;

  final double points;
}

/// One workout in load points: its lifting and its cardio.
class SessionLoad {
  const SessionLoad({
    required this.workout,
    required this.hardSets,
    required this.easySets,
    required this.cardio,
  });

  final Workout workout;

  /// Working sets of lifting, done; easy ones apart.
  final int hardSets;
  final int easySets;
  final List<CardioPoints> cardio;

  double get lifting => hardSets * hardSetPoints + easySets * easySetPoints;
  double get cardioPoints => cardio.fold(0, (sum, c) => sum + c.points);
  double get total => lifting + cardioPoints;
}

/// The load points of a day, lifting and cardio kept apart.
class DayLoad {
  const DayLoad({this.lifting = 0, this.cardio = 0});

  static const none = DayLoad();

  final double lifting;
  final double cardio;

  double get total => lifting + cardio;

  /// A training day: any load at all.
  bool get isTraining => total > 0;

  DayLoad operator +(DayLoad other) =>
      DayLoad(lifting: lifting + other.lifting, cardio: cardio + other.cardio);
}

/// [workout] in load points (§4.1): each working set of lifting
/// [hardSetPoints], an easy one ([easySetRir] or more in reserve)
/// [easySetPoints], warm-ups nothing; each cardio exercise its minutes in
/// each zone times `zoneWeights`, else its minutes times its intensity.
/// Workouts imported from the health store count like any other. An
/// exercise [exercises] does not know counts for nothing, as in the
/// recovery model.
SessionLoad sessionLoadOf(Workout workout, Map<String, Exercise> exercises) {
  var hard = 0, easy = 0;
  final cardio = <CardioPoints>[];
  for (final done in workout.exercises) {
    final exercise = exercises[done.exerciseId];
    if (exercise == null) continue;
    final modality = modalityOfExercise(exercise);
    final dose = modality == null
        ? null
        : loggedCardioDose(workout, done, modality);
    if (dose != null) {
      cardio.add(_cardioPoints(done, dose.minutes, dose.intensity.weight));
      continue;
    }
    for (final set in done.sets.where(isWorkSet)) {
      final rir = set.rir;
      if (rir != null && rir >= easySetRir) {
        easy++;
      } else {
        hard++;
      }
    }
  }
  return SessionLoad(
    workout: workout,
    hardSets: hard,
    easySets: easy,
    cardio: cardio,
  );
}

CardioPoints _cardioPoints(WorkoutExercise done, double minutes, double w) {
  final zones = _zoneMinutes(done.sets);
  if (zones != null) {
    var points = 0.0;
    for (var zone = 0; zone < zones.length; zone++) {
      points += zones[zone] * zoneWeights[zone];
    }
    return CardioPoints(
      exerciseId: done.exerciseId,
      minutes: zones.fold(0, (sum, m) => sum + m),
      zoneMinutes: zones,
      points: points,
    );
  }
  return CardioPoints(
    exerciseId: done.exerciseId,
    minutes: minutes,
    weight: w,
    points: minutes * w,
  );
}

/// Minutes in each zone over the sets; `null` without any zone time.
List<double>? _zoneMinutes(List<LoggedSet> sets) {
  final seconds = List.filled(zoneWeights.length, 0);
  var any = false;
  for (final set in sets) {
    final zones = set.cardio?.zoneSeconds;
    if (zones == null) continue;
    for (var i = 0; i < seconds.length && i < zones.length; i++) {
      seconds[i] += zones[i];
      if (zones[i] > 0) any = true;
    }
  }
  return any ? [for (final s in seconds) s / 60] : null;
}

/// The load of every day with a workout, by the day it started on.
Map<CalendarDay, DayLoad> dayLoadsOf(
  Iterable<Workout> workouts,
  Map<String, Exercise> exercises,
) {
  final days = <CalendarDay, DayLoad>{};
  for (final workout in workouts) {
    final session = sessionLoadOf(workout, exercises);
    final day = CalendarDay.of(workout.startedAt);
    days[day] =
        (days[day] ?? DayLoad.none) +
        DayLoad(lifting: session.lifting, cardio: session.cardioPoints);
  }
  return days;
}
