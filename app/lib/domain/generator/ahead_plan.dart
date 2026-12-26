import '../library/muscles.dart';
import '../recovery/recovery.dart';
import '../week_plan/calendar_day.dart';
import '../week_planner/activity_demand.dart';
import '../today/today_training.dart';
import '../week_planner/planned_session.dart';
import '../week_planner/program_proposals.dart';
import 'conditioning.dart';

/// How far ahead a Smart workout looks at the plan.
const aheadDays = 3;

/// How much a plan counts by how far off it is: tomorrow fully, the day
/// after half, the third day a quarter.
double aheadWeight(int daysAway) => switch (daysAway) {
  1 => 1.0,
  2 => 0.5,
  3 => 0.25,
  _ => 0.0,
};

/// From this much protection a part is "lighter" today.
const lighterFrom = 0.5;

/// From this much the lifts of the part keep only two working sets.
const muchLighterFrom = 0.8;

/// Which part of the body today's workout spares, and why.
enum SparedPart { legs, upper }

/// What the plans of the next days change about today's Smart workout.
class AheadAdjustment {
  const AheadAdjustment({
    this.legs = 0,
    this.upper = 0,
    this.cardio,
    this.harder = false,
    this.because,
    this.spared,
    this.today,
    this.taper = 1,
    this.race,
  });

  static const none = AheadAdjustment();

  /// How much to spare the legs and the upper body, 0 to 1.
  final double legs;
  final double upper;

  /// The cardio block today gets instead of the usual one; `null` keeps
  /// the usual.
  final CardioBlockChoice? cardio;

  /// Rest tomorrow and nothing to spare: a little more today.
  final bool harder;

  /// The plan that weighs most, said in the reason.
  final PlannedSession? because;
  final SparedPart? spared;

  /// The cardio done earlier today that weighs most, said in the reason
  /// instead of [because] (`withToday`).
  final DoneCardio? today;

  /// The share of its sets each lift keeps before a race ([taperShare]);
  /// 1 keeps them all.
  final double taper;

  /// The race the sets are cut for.
  final PlannedSession? race;

  bool get changesAnything =>
      legs >= lighterFrom ||
      upper >= lighterFrom ||
      cardio != null ||
      harder ||
      taper < 1;

  /// This adjustment, before a race [race] [taper] cuts the sets.
  AheadAdjustment tapered(PlannedSession? race, double taper) =>
      AheadAdjustment(
        legs: legs,
        upper: upper,
        cardio: cardio,
        harder: harder && taper >= 1,
        because: because,
        spared: spared,
        today: today,
        taper: taper,
        race: race,
      );

  /// How much to spare [muscle].
  double protectionOf(String muscle) => switch (muscleRegionOf(muscle)) {
    MuscleRegion.legs => legs,
    MuscleRegion.back || MuscleRegion.shoulders => upper,
    _ => 0,
  };

  /// [recovery] with the spared muscles counted less fresh, so that a
  /// Smart workout picks other muscles first: up to 80 % less.
  RecoveryState applyTo(RecoveryState recovery) => RecoveryState(recovery.at, {
    for (final m in recovery.muscles)
      m.muscle: MuscleRecovery(
        muscle: m.muscle,
        freshness: m.freshness * (1 - 0.8 * protectionOf(m.muscle)),
        lastTrainedAt: m.lastTrainedAt,
        readyAt: m.readyAt,
      ),
  });

  /// Working sets for a lift of [muscle] that would get [sets]: one fewer
  /// when spared ([lighterFrom]), two at most when spared much
  /// ([muchLighterFrom]); never under two. One more for the first lifts
  /// when the day may be [harder].
  /// Before a race each lift then keeps its share of them ([taper]), one
  /// at least; weights and reps stay as they are.
  int setsFor(String muscle, int sets, {required bool leading, int max = 6}) {
    final p = protectionOf(muscle);
    final spared = p >= muchLighterFrom
        ? (sets < 2 ? sets : 2)
        : p >= lighterFrom
        ? (sets > 2 ? sets - 1 : sets)
        : harder && leading && sets < max
        ? sets + 1
        : sets;
    if (taper >= 1) return spared;
    final cut = (spared * taper).round();
    return cut < 1 ? 1 : cut;
  }
}

/// The race the lifting of [today] tapers for and the share of the sets
/// it keeps ([taperShare]): the nearest race of [plans] within
/// [taperDays] after [today]. `null` without one.
({PlannedSession race, double share})? taperFor(
  List<PlannedSession> plans,
  CalendarDay today,
) {
  ({PlannedSession race, double share})? best;
  for (final plan in plans) {
    if (plan.importance != ActivityImportance.race || plan.isSkipped) continue;
    final share = taperShare(today.daysUntil(plan.day));
    if (share >= 1) continue;
    if (best == null || plan.day.isBefore(best.race.day)) {
      best = (race: plan, share: share);
    }
  }
  return best;
}

/// What the plans after [today] (within [aheadDays]) ask of today.
///
/// Each plan's demand ([demandOf]) counts by how near it is
/// ([aheadWeight]); a key activity or a race (`ActivityImportance`)
/// within its protected 48 hours spares its part much
/// ([muchLighterFrom]) however light it is. Then:
/// * legs or upper body spared by the most any plan asks of them;
/// * legs spared [lighterFrom] or more by cardio, a sport or a hard day:
///   no cardio block today (it would tire the same legs); by lifting
///   (a heavy leg day ahead): the cardio block stays easy, zone 2;
/// * a rest day tomorrow and nothing to spare: a little more volume.
AheadAdjustment aheadOf(List<PlannedSession> plans, CalendarDay today) {
  var legs = 0.0, upper = 0.0, weight = 0.0;
  PlannedSession? because;
  SparedPart? spared;
  var legsFromLifting = false;
  var restTomorrow = false;
  for (final plan in plans) {
    if (plan.isSkipped) continue;
    final w = aheadWeight(today.daysUntil(plan.day));
    if (w == 0) continue;
    if (plan.isRest && today.daysUntil(plan.day) == 1) restTomorrow = true;
    final demand = demandOf(plan);
    var l = demand.legs * w, u = demand.upper * w;
    if (plan.importance.protects && isProtecting(plan, today)) {
      switch (partOf(plan)) {
        case ProtectedPart.legs when l < muchLighterFrom:
          l = muchLighterFrom;
        case ProtectedPart.upper when u < muchLighterFrom:
          u = muchLighterFrom;
        default:
      }
    }
    if (l > legs) {
      legs = l;
      legsFromLifting = plan.kind == PlannedKind.strength;
    }
    if (u > upper) upper = u;
    final top = l > u ? l : u;
    if (top > weight) {
      weight = top;
      because = plan;
      spared = l >= u ? SparedPart.legs : SparedPart.upper;
    }
  }
  final spare = legs >= lighterFrom || upper >= lighterFrom;
  final harder = restTomorrow && legs < 0.3 && upper < 0.3;
  return AheadAdjustment(
    legs: legs,
    upper: upper,
    cardio: legs < lighterFrom
        ? null
        : legsFromLifting
        ? CardioBlockChoice.zone2
        : CardioBlockChoice.none,
    harder: harder,
    because: spare
        ? because
        : harder
        ? plans.firstWhere((p) => p.isRest && today.daysUntil(p.day) == 1)
        : null,
    spared: spare ? spared : null,
  );
}
