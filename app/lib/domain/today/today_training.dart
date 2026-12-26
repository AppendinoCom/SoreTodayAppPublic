import '../cardio/after_lifting.dart';
import '../cardio/cardio_load.dart';
import '../cardio/cardio_log.dart';
import '../cardio/cardio_modality.dart';
import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/workout.dart';
import '../week_plan/calendar_day.dart';
import '../week_planner/activity_demand.dart';
import '../week_planner/week_actuals.dart';

/// A workout left open this long ago or longer is not "in progress" any
/// more: it was forgotten.
const openWorkoutHours = 12;

/// A cardio session done today, from any source: the phone, the watch, a
/// session logged after the fact or a workout another app recorded in
/// Apple Health / Health Connect.
class DoneCardio {
  const DoneCardio({
    required this.workoutId,
    required this.modality,
    required this.at,
    required this.seconds,
    this.meters = 0,
    this.isHard = false,
    this.imported = false,
    this.importedFrom,
    this.withLifting = false,
    this.loggedLoad,
  });

  final String workoutId;
  final CardioModality modality;
  final DateTime at;
  final int seconds;
  final num meters;

  /// Planned or felt hard, or mostly in the top heart-rate zones.
  final bool isHard;

  /// It came in from a health store.
  final bool imported;

  /// The store it came in from (`Workout.importedFrom`), when known; an
  /// import of this device from before the mark synced has none.
  final String? importedFrom;

  /// A block of a lifting workout (a finisher, a warm-up).
  final bool withLifting;

  int get minutes => (seconds / 60).round();

  double? get km => meters > 0 ? meters / 1000 : null;

  /// What the log says it took out of the body (`CardioActivity.load`).
  final CardioLoad? loggedLoad;

  /// What it took out of the body (`cardioLoadOf`): [loggedLoad], else
  /// from its time and distance, hard or easy.
  CardioLoad get load =>
      loggedLoad ??
      cardioLoadOf(
        CardioDose(
          modality: modality,
          seconds: seconds,
          km: km,
          intensity: CardioIntensity.ofZone(isHard ? hardZone : 2),
        ),
      );

  /// Long by the shared load: an hour easy or more ([longCardioSets]).
  bool get isLong => load.isLong;

  /// What it asked of the body, on the planners' scale: the shared load
  /// of its legs, its back and shoulders, and the whole of it.
  ActivityDemand get demand => ActivityDemand(
    legs: load.legs,
    upper: load.upper,
    systemic: load.systemic,
  );

  /// Hard or long: after it, more today means easy only.
  bool get isTiring => isHard || isLong;

  /// Enough that a cardio block on top of a Smart workout is not needed:
  /// 20 minutes or more of more than a stroll.
  bool get coversCardio =>
      minutes >= 20 && demand.systemic * 0.5 + demand.legs * 0.5 >= 0.25;

  /// A session of its own, not a short block of a lifting workout.
  bool get isSession => !withLifting || minutes >= 20;

  /// It is today's cardio: a finished cardio workout of its own, however
  /// short or easy (the lifter chose to do it), a block of lifting big
  /// enough to cover the day ([coversCardio]), or a block after lifting
  /// of [minAfterLiftingMinutes] or more (shorter is a warm-up). What
  /// Today, Workouts and the Cardio screen all count as cardio done
  /// today.
  bool get countsAsCardio =>
      !withLifting || coversCardio || minutes >= minAfterLiftingMinutes;
}

/// What the lifter has trained today so far: the one source of truth for
/// every proposal that must not pretend today is untouched.
class TodayTraining {
  const TodayTraining({
    required this.day,
    this.strengthWorkoutIds = const [],
    this.cardio = const [],
    this.trainedMuscles = const {},
    this.openWorkoutId,
    this.openIsCardio = false,
  });

  final CalendarDay day;

  /// Finished workouts of today with lifting in them.
  final List<String> strengthWorkoutIds;

  /// Cardio of today's finished workouts, in the order it was done.
  final List<DoneCardio> cardio;

  /// The primary muscles today's lifting worked.
  final Set<String> trainedMuscles;

  /// A workout in progress, `null` without one.
  final String? openWorkoutId;

  /// The workout in progress is cardio only.
  final bool openIsCardio;

  bool get lifted => strengthWorkoutIds.isNotEmpty;

  bool get inProgress => openWorkoutId != null;

  /// Cardio sessions of their own, without short blocks of lifting.
  List<DoneCardio> get cardioSessions => [
    for (final c in cardio)
      if (c.isSession) c,
  ];

  bool get didCardio => cardioSessions.isNotEmpty;

  /// The session that asked most of the legs, then the longest.
  DoneCardio? get hardestCardio {
    DoneCardio? best;
    for (final c in cardio) {
      if (best == null ||
          c.demand.legs > best.demand.legs ||
          (c.demand.legs == best.demand.legs && c.seconds > best.seconds)) {
        best = c;
      }
    }
    return best;
  }
}

/// Today's training from the log: [workouts] and their [cardio]
/// (`cardioActivities`), [imported] the ids of workouts this device
/// brought in from the health store before `Workout.importedFrom` marked
/// them. A workout counts for the day it was started on, in the
/// device's time zone; one still open counts as in progress when it was
/// started less than [openWorkoutHours] ago, whichever day that was.
TodayTraining todayTraining({
  required DateTime now,
  required Iterable<Workout> workouts,
  required Map<String, Exercise> exercises,
  required Iterable<CardioActivity> cardio,
  Set<String> imported = const {},
}) {
  final today = CalendarDay.of(now);
  final finished = [
    for (final w in workouts)
      if (w.completedAt != null && CalendarDay.of(w.startedAt) == today) w,
  ];
  final actual = weekActuals(
    anyDay: today,
    workouts: finished,
    exercises: exercises,
    cardio: const [],
  )[today]!;
  final lifting = actual.strengthWorkoutIds;
  final finishedById = {for (final w in finished) w.id: w};
  final open = _open(workouts, now);
  final openCardioIds = {for (final c in cardio) c.workoutId};
  return TodayTraining(
    day: today,
    strengthWorkoutIds: [
      for (final w in finished)
        if (lifting.contains(w.id)) w.id,
    ],
    cardio: [
      for (final c in cardio)
        if (finishedById[c.workoutId] case final workout?)
          DoneCardio(
            workoutId: c.workoutId,
            modality: c.modality,
            at: c.at,
            seconds: c.seconds,
            meters: c.meters,
            isHard: c.load.isHard || c.isHard,
            imported: workout.isImported || imported.contains(c.workoutId),
            importedFrom: workout.importedFrom,
            withLifting: lifting.contains(c.workoutId),
            loggedLoad: c.load,
          ),
    ],
    trainedMuscles: _muscles(finished, lifting, exercises),
    openWorkoutId: open?.id,
    openIsCardio:
        open != null &&
        openCardioIds.contains(open.id) &&
        !_lifts(open, exercises),
  );
}

Workout? _open(Iterable<Workout> workouts, DateTime now) {
  Workout? latest;
  for (final w in workouts) {
    if (w.completedAt != null) continue;
    if (now.difference(w.startedAt).inHours >= openWorkoutHours) continue;
    if (latest == null || w.startedAt.isAfter(latest.startedAt)) latest = w;
  }
  return latest;
}

bool _lifts(Workout workout, Map<String, Exercise> exercises) => weekActuals(
  anyDay: CalendarDay.of(workout.startedAt),
  workouts: [workout],
  exercises: exercises,
  cardio: const [],
)[CalendarDay.of(workout.startedAt)]!.lifted;

Set<String> _muscles(
  List<Workout> finished,
  Set<String> lifting,
  Map<String, Exercise> exercises,
) => {
  for (final w in finished)
    if (lifting.contains(w.id))
      for (final done in w.exercises)
        if (done.sets.any((s) => s.type != SetType.warmup))
          ...?exercises[done.exerciseId]?.primaryMuscles,
};
