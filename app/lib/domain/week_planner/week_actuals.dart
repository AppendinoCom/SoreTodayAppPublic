import '../cardio/after_lifting.dart';
import '../cardio/cardio_modality.dart';
import '../cardio/cardio.dart';
import '../cardio/cardio_log.dart';
import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/routine.dart';
import '../model/slot.dart';
import '../model/workout.dart';
import '../week_plan/calendar_day.dart';
import 'planner_input.dart';
import 'strength_load.dart';

/// What was done on one day: the lifting and the cardio.
class DayActual {
  const DayActual({
    required this.day,
    this.strengthWorkoutIds = const {},
    this.cardioWorkoutIds = const {},
    this.workSets = 0,
    this.strength,
    this.cardioSessions = 0,
    this.cardioMinutes = 0,
    this.afterLiftingMinutes = 0,
    this.hardCardio = false,
    this.zoneSeconds,
    this.cardioModalities = const {},
  });

  final CalendarDay day;

  /// Workouts with lifting in them / with cardio in them.
  final Set<String> strengthWorkoutIds;
  final Set<String> cardioWorkoutIds;

  /// Working sets of lifting logged.
  final int workSets;

  /// What the lifting trained; `null` without lifting.
  final StrengthLoad? strength;

  /// Cardio sessions of their own: not a short block of a lifting
  /// workout (a warm-up, a block after lifting), unless it lasted
  /// [blockSessionMinutes] or more.
  final int cardioSessions;

  /// Every minute of cardio of the day, blocks of lifting included: all
  /// of it counts towards the week's target.
  final int cardioMinutes;

  /// Minutes of cardio done inside lifting workouts.
  final int afterLiftingMinutes;
  final bool hardCardio;

  /// Seconds in heart-rate zones 1–5, where a watch recorded them.
  final List<int>? zoneSeconds;

  /// What the cardio was done on: running, cycling, swimming…
  final Set<CardioModality> cardioModalities;

  bool get lifted => strength != null;

  bool get didCardio => cardioSessions > 0;

  /// The block after lifting of the day was done: enough cardio inside a
  /// lifting workout to be more than a warm-up.
  bool get didAfterLifting => afterLiftingMinutes >= minAfterLiftingMinutes;

  Set<String> get workoutIds => {...strengthWorkoutIds, ...cardioWorkoutIds};

  DoneDay get asDone => DoneDay(
    day: day,
    strength: strength,
    cardioCount: cardioSessions,
    hardCardio: hardCardio,
  );
}

/// A block of a lifting workout this long or longer counts as a cardio
/// session of its own too.
const blockSessionMinutes = 20;

/// What [workouts] and [cardio] did on each day of the week of [anyDay].
/// A workout counts for the day it was started on.
Map<CalendarDay, DayActual> weekActuals({
  required CalendarDay anyDay,
  required Iterable<Workout> workouts,
  required Map<String, Exercise> exercises,
  required Iterable<CardioActivity> cardio,
}) {
  final distanceIds = distanceExerciseIds(exercises.values);
  final result = <CalendarDay, DayActual>{};
  for (final day in anyDay.week) {
    final lifted = workouts.where(
      (w) => CalendarDay.of(w.startedAt) == day && _lifted(w, distanceIds),
    );
    final done = cardio.where((a) => CalendarDay.of(a.at) == day).toList();
    final liftedIds = {for (final w in lifted) w.id};
    final blocks = done.where((a) => liftedIds.contains(a.workoutId));
    final sessions = done.where(
      (a) =>
          !liftedIds.contains(a.workoutId) ||
          a.seconds >= blockSessionMinutes * 60,
    );
    final sets = [
      for (final workout in lifted)
        for (final exercise in workout.exercises)
          if (!isCardioExercise(exercise, distanceIds))
            for (final set in exercise.sets)
              if (set.type != SetType.warmup) (exercise.exerciseId, set),
    ];
    result[day] = DayActual(
      day: day,
      strengthWorkoutIds: {for (final w in lifted) w.id},
      cardioWorkoutIds: {for (final a in done) a.workoutId},
      workSets: sets.length,
      strength: sets.isEmpty ? null : _loadOf(sets, exercises),
      cardioSessions: sessions.length,
      cardioMinutes: (done.fold(0, (s, a) => s + a.seconds) / 60).round(),
      afterLiftingMinutes: (blocks.fold(0, (s, a) => s + a.seconds) / 60)
          .round(),
      hardCardio: done.any((a) => a.isHard),
      zoneSeconds: _zones(done),
      cardioModalities: {for (final a in done) a.modality},
    );
  }
  return result;
}

bool _lifted(Workout workout, Set<String> distanceIds) => workout.exercises.any(
  (e) => !isCardioExercise(e, distanceIds) && e.sets.isNotEmpty,
);

/// The load of the logged sets, read as a routine of one set each.
StrengthLoad _loadOf(
  List<(String, LoggedSet)> sets,
  Map<String, Exercise> exercises,
) => loadOfRoutine(
  Routine(
    id: '',
    name: '',
    slots: [
      for (final (index, (exerciseId, _)) in sets.indexed)
        Slot(id: '$index', exerciseId: exerciseId, sets: const [PlannedSet()]),
    ],
  ),
  exercises,
);

List<int>? _zones(List<CardioActivity> done) {
  final recorded = done.map((a) => a.zoneSeconds).nonNulls.toList();
  if (recorded.isEmpty) return null;
  return [
    for (var zone = 0; zone < 5; zone++)
      recorded.fold(0, (s, z) => s + (zone < z.length ? z[zone] : 0)),
  ];
}
