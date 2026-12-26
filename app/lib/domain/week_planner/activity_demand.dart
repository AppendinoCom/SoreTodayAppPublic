import '../cardio/cardio_load.dart';
import '../cardio/cardio_muscles.dart';
import 'planned_session.dart';

/// What a planned session asks of the body, each part from 0 (nothing) to
/// 1 (all it has): the legs, the upper body (back and shoulders) and the
/// whole system (heart, lungs, energy).
class ActivityDemand {
  const ActivityDemand({this.legs = 0, this.upper = 0, this.systemic = 0});

  static const none = ActivityDemand();

  /// The planners' view of a cardio [load]: its legs, its back and
  /// shoulders and the whole of it.
  factory ActivityDemand.ofLoad(CardioLoad load) => ActivityDemand(
    legs: load.legs,
    upper: load.upper,
    systemic: load.systemic,
  );

  final double legs;
  final double upper;
  final double systemic;

  /// Hard or long on the legs: the planner keeps heavy legs away from it.
  bool get isHardOnLegs => legs >= hardOnLegs;
}

/// From this much leg demand on an activity counts as hard on the legs:
/// cardio that leaves a leg muscle half spent (4 of the 8 hard sets that
/// use it up: two days for the quads), on the scale of [maxCardioSets].
const hardOnLegs = 4 / maxCardioSets;

/// The base of a strength session or a hard day of the lifter's by how
/// hard they expect it.
double effortBase(Effort effort) => switch (effort) {
  Effort.easy => 0.3,
  Effort.moderate => 0.6,
  Effort.hard => 0.9,
};

/// How much a long strength session or hard day adds: from 10 km or an
/// hour +0.2, from 15 km or 90 minutes +0.3.
double sizeBonus(double? km, int? minutes) {
  final long = (km ?? 0) >= 15 || (minutes ?? 0) >= 90;
  final medium = (km ?? 0) >= 10 || (minutes ?? 0) >= 60;
  return long
      ? 0.3
      : medium
      ? 0.2
      : 0;
}

/// The shared cardio load (`cardioLoadOf`) of a planned [activity] that
/// is cardio (a run, a ride, a swim, a hike, a sport): its time or
/// distance (the usual length without either) at the zone of its effort.
/// `null` for lifting, a hard day of anything and a rest day. The same
/// formula as a logged session, so a plan and its log read alike.
CardioLoad? plannedActivityLoad(ActivityPlan activity, int? minutes) {
  final modality = activity.cardioModality;
  if (modality == null) return null;
  return cardioLoadOf(
    CardioDose.planned(
      modality: modality,
      intensity: CardioIntensity.ofZone(activity.effort.zone),
      minutes: minutes,
      km: activity.distanceKm,
    ),
  );
}

/// The shared cardio load of the planner's own cardio [item] of
/// [minutes]: at its zone, else at what its kind of session asks
/// (`CardioIntensity.ofType`).
CardioLoad cardioItemLoad(CardioItem item, int? minutes) => cardioLoadOf(
  CardioDose.planned(
    modality: item.modality,
    intensity: item.zone == null
        ? CardioIntensity.ofType(item.type)
        : CardioIntensity.ofZone(item.zone!),
    minutes: minutes,
  ),
);

/// What a planned session asks of the body.
///
/// Cardio, the lifter's activity or the planner's own, by the shared load
/// ([plannedActivityLoad], [cardioItemLoad]): a run all on the legs, a
/// swim on the back and shoulders, as the muscles of each modality
/// share it (`cardioMuscleProfile`).
///
/// The rest by fixed rules. The lifter's own strength session: its
/// effort's base ([effortBase]) plus its size ([sizeBonus]), 60 % on the
/// legs and on the upper body; a hard day of anything else half the
/// legs, a third of the upper body and most of the system. The planner's
/// lifting: heavy legs 0.8 on the legs, other lifting 0.6 on the upper
/// body. A rest day asks nothing.
ActivityDemand demandOf(PlannedSession session) {
  final activity = session.activity;
  if (activity != null) return _activityDemand(activity, session.minutes);
  return switch (session.kind) {
    PlannedKind.rest => ActivityDemand.none,
    PlannedKind.strength =>
      session.isLegHeavy
          ? const ActivityDemand(legs: 0.8, systemic: 0.5)
          : const ActivityDemand(legs: 0.2, upper: 0.6, systemic: 0.4),
    PlannedKind.cardio => switch (session.cardio) {
      final item? => ActivityDemand.ofLoad(
        cardioItemLoad(item, session.minutes),
      ),
      null => const ActivityDemand(legs: 0.2, systemic: 0.2),
    },
  };
}

ActivityDemand _activityDemand(ActivityPlan activity, int? minutes) {
  if (activity.skipped) return ActivityDemand.none;
  final cardio = plannedActivityLoad(activity, minutes);
  if (cardio != null) return ActivityDemand.ofLoad(cardio);
  final load = _cap(
    effortBase(activity.effort) + sizeBonus(activity.distanceKm, minutes),
  );
  return switch (activity.type) {
    ActivityType.strength => ActivityDemand(
      legs: load * 0.6,
      upper: load * 0.6,
      systemic: load / 2,
    ),
    ActivityType.hardDay => ActivityDemand(
      legs: load * 0.5,
      upper: load / 3,
      systemic: _cap(load + 0.1),
    ),
    _ => ActivityDemand.none,
  };
}

double _cap(double value) => value > 1 ? 1 : value;
