import '../cardio/cardio_load.dart';
import '../cardio/cardio_log.dart';
import '../cardio/cardio_modality.dart';
import '../generator/workout_focus.dart';
import '../library/muscles.dart';
import '../model/exercise.dart';
import '../model/workout.dart';
import '../recovery/recovery.dart';
import '../week_plan/calendar_day.dart';
import 'planned_session.dart';
import 'strength_load.dart';

/// The hour of a coming day the forecast is for: the morning, before
/// that day's own training.
const forecastHour = 7;

/// The hour a planned item counts as done when it says no time: midday.
const plannedHour = 12;

/// Hard sets a planned lifting session puts on each muscle of a big
/// region it trains: a typical session of a program or a routine. Read
/// coarsely; the forecast shows bands, never a percentage.
const _regionSets = <MuscleRegion, Map<String, double>>{
  MuscleRegion.legs: {
    Muscle.quads: 6,
    Muscle.glutes: 5,
    Muscle.hamstrings: 4,
    Muscle.adductors: 2,
    Muscle.lowerBack: 2,
  },
  MuscleRegion.chest: {
    Muscle.chest: 6,
    Muscle.frontDelts: 2,
    Muscle.triceps: 2,
  },
  MuscleRegion.back: {
    Muscle.lats: 5,
    Muscle.midBack: 5,
    Muscle.rearDelts: 2,
    Muscle.biceps: 2,
  },
  MuscleRegion.shoulders: {Muscle.sideDelts: 4, Muscle.frontDelts: 2},
  MuscleRegion.arms: {Muscle.biceps: 3, Muscle.triceps: 3},
  MuscleRegion.core: {Muscle.abs: 3},
};

/// A lifting session that is not heavy on the legs still works them a
/// little when it trains them at all.
const _lightLegsShare = 0.5;

/// An intro or deload week does about this share of the usual sets.
const _easyWeekShare = 0.6;

/// The load of [plan] when it is done: cardio and the lifter's own
/// activities by the shared cardio load (`cardioLoadOf`, the same as a
/// logged session), lifting by the regions it trains. A rest day, a
/// skipped item and an item whose load is unknown put on nothing.
Map<String, double> plannedMuscles(PlannedSession plan) {
  if (plan.isRest || plan.isSkipped) return const {};
  if (plan.kind == PlannedKind.strength) return _liftingMuscles(plan);
  final load = plannedCardioLoad(plan);
  return load?.muscles ?? const {};
}

/// The cardio load of [plan] (an activity of the lifter's or a cardio
/// session of the planner); `null` for lifting, rest and a hard day of
/// anything without a modality.
CardioLoad? plannedCardioLoad(PlannedSession plan) {
  final activity = plan.activity;
  final modality = activity?.cardioModality ?? plan.cardio?.modality;
  if (modality == null) {
    if (activity?.type != ActivityType.hardDay) return null;
    return cardioLoadOf(
      CardioDose.planned(
        modality: CardioModality.other,
        intensity: CardioIntensity.ofZone(activity!.effort.zone),
        minutes: plan.minutes ?? 120,
      ),
    );
  }
  final intensity = activity != null
      ? CardioIntensity.ofZone(activity.effort.zone)
      : plan.cardio?.zone != null
      ? CardioIntensity.ofZone(plan.cardio!.zone!)
      : CardioIntensity.ofType(plan.cardio!.type);
  return cardioLoadOf(
    CardioDose.planned(
      modality: modality,
      intensity: intensity,
      minutes: plan.minutes,
      km: activity?.distanceKm,
    ),
  );
}

/// The regions a planned lifting session trains: its focus; the lifter's
/// own strength session, or one without a focus, the whole body.
StrengthLoad plannedLiftingLoad(PlannedSession plan) {
  final strength = plan.strength;
  final focus = strength?.focus;
  final load = focus == null
      ? loadOfFocus(WorkoutFocus.fullBody)
      : loadOfFocus(focus);
  return StrengthLoad(
    load.regions,
    legHeavy: strength?.legHeavy ?? load.legHeavy,
  );
}

Map<String, double> _liftingMuscles(PlannedSession plan) {
  final load = plannedLiftingLoad(plan);
  final easy = plan.strength?.easyWeek != null ? _easyWeekShare : 1.0;
  final out = <String, double>{};
  for (final region in load.regions) {
    final sets = _regionSets[region];
    if (sets == null) continue;
    final share = region == MuscleRegion.legs && !load.legHeavy
        ? _lightLegsShare
        : 1.0;
    for (final MapEntry(key: muscle, value: n) in sets.entries) {
      out[muscle] = (out[muscle] ?? 0) + n * share * easy;
    }
  }
  return out;
}

/// Whether what was really done on [plan]'s day replaces its estimate:
/// a cardio session of the same sport logged or imported that day, or a
/// workout started from it.
bool replacedByActual(
  PlannedSession plan,
  Iterable<CardioActivity> cardio,
  Set<String> workoutIds,
) {
  if (plan.workoutId case final id? when workoutIds.contains(id)) return true;
  final type = plan.activity?.type;
  if (type == null) return false;
  return cardio.any(
    (c) =>
        CalendarDay.of(c.at) == plan.day &&
        activityTypeOfModality(c.modality) == type,
  );
}

/// The activity type a logged modality counts as, to match a planned
/// activity: any run is a run, any ride a ride.
ActivityType? activityTypeOfModality(CardioModality modality) =>
    switch (modality) {
      CardioModality.outdoorRun || CardioModality.treadmill => ActivityType.run,
      CardioModality.outdoorCycle ||
      CardioModality.bike ||
      CardioModality.airBike => ActivityType.ride,
      CardioModality.swim => ActivityType.swim,
      CardioModality.hike || CardioModality.walk => ActivityType.hike,
      _ => ActivityType.sport,
    };

/// The planned load still to come before [until]: the items after [now]
/// (today's ones not yet replaced by what was done), each at midday of
/// its day or now, whichever is later. Items of days gone are in the log
/// or were not done; an activity the lifter marked done without a log
/// keeps its estimate.
List<TimedLoad> plannedLoadsBefore(
  Iterable<PlannedSession> plans, {
  required DateTime now,
  required DateTime until,
  Iterable<CardioActivity> cardio = const [],
  Set<String> workoutIds = const {},
}) {
  final today = CalendarDay.of(now);
  final out = <TimedLoad>[];
  for (final plan in plans) {
    if (replacedByActual(plan, cardio, workoutIds)) continue;
    final markedDone = plan.activity?.done ?? false;
    if (plan.day.isBefore(today) && !markedDone) continue;
    final midday = plan.day.at(plannedHour, 0);
    final at = midday.isBefore(now) && !plan.day.isBefore(today) ? now : midday;
    if (!at.isBefore(until)) continue;
    final muscles = plannedMuscles(plan);
    if (muscles.isNotEmpty) out.add(TimedLoad(at: at, muscles: muscles));
  }
  return out;
}

/// How fresh every muscle will be on the morning of [day]
/// ([forecastAt] its [forecastHour]).
RecoveryState forecastOn(
  CalendarDay day, {
  required Iterable<Workout> workouts,
  required Map<String, Exercise> exercises,
  required Iterable<PlannedSession> plans,
  required DateTime now,
  Iterable<CardioActivity> cardio = const [],
  Set<String> workoutIds = const {},
}) => forecastAt(
  day.at(forecastHour, 0),
  workouts: workouts,
  exercises: exercises,
  plans: plans,
  now: now,
  cardio: cardio,
  workoutIds: workoutIds,
);

/// How fresh every muscle will be at [at]: the log, and the [plans]
/// before then counted as done (`plannedLoadsBefore`), each by the same
/// load as when it is logged. At [now] or before it is the present state:
/// the log alone, exactly `recoveryOf`.
RecoveryState forecastAt(
  DateTime at, {
  required Iterable<Workout> workouts,
  required Map<String, Exercise> exercises,
  required Iterable<PlannedSession> plans,
  required DateTime now,
  Iterable<CardioActivity> cardio = const [],
  Set<String> workoutIds = const {},
}) {
  if (!at.isAfter(now)) {
    return recoveryOf(workouts, exercises: exercises, now: now);
  }
  return recoveryOf(
    workouts,
    exercises: exercises,
    now: at,
    planned: plannedLoadsBefore(
      plans,
      now: now,
      until: at,
      cardio: cardio,
      workoutIds: workoutIds,
    ),
  );
}

/// How fresh a part of the body is, coarsely: what the planner shows
/// instead of a percentage it cannot know that exactly.
enum FreshnessBand {
  fresh,
  recovering,
  tired;

  /// Fresh from 85 %, recovering from 60 % (where lifting the part hard
  /// is fine again), tired below.
  static FreshnessBand of(double freshness) => freshness >= 0.85
      ? fresh
      : freshness >= 0.6
      ? recovering
      : tired;
}

/// The legs and the upper body of a forecast.
class PartsForecast {
  const PartsForecast({required this.legs, required this.upper});

  /// The least fresh of the big leg muscles and of the chest, back and
  /// shoulders: the muscle a heavy session would feel most.
  factory PartsForecast.of(RecoveryState state) => PartsForecast(
    legs: FreshnessBand.of(_least(state, _legMuscles)),
    upper: FreshnessBand.of(_least(state, _upperMuscles)),
  );

  final FreshnessBand legs;
  final FreshnessBand upper;
}

const _legMuscles = [
  Muscle.quads,
  Muscle.hamstrings,
  Muscle.glutes,
  Muscle.calves,
];

const _upperMuscles = [
  Muscle.chest,
  Muscle.lats,
  Muscle.midBack,
  Muscle.frontDelts,
  Muscle.sideDelts,
];

double _least(RecoveryState state, List<String> muscles) {
  var least = 1.0;
  for (final muscle in muscles) {
    final fresh = state.of(muscle)?.freshness ?? 1;
    if (fresh < least) least = fresh;
  }
  return least;
}
