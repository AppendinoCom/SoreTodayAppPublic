import '../recovery/recovery.dart';
import '../today/today_training.dart';
import 'ahead_plan.dart';
import 'conditioning.dart';

/// What the cardio done earlier today changes about a Smart workout of
/// today, on top of what the plans ahead ask ([ahead]).
///
/// The session that asked most of the body counts in full, as a plan of
/// tomorrow would: a hard or long run spares the legs ([lighterFrom] and
/// up) and leaves out the cardio block; a swim spares the upper body. Any
/// session that covers the day's cardio ([DoneCardio.coversCardio], an
/// easy 30-minute run) leaves out the cardio block too. A stroll changes
/// nothing. When today weighs more than the plans ahead, the reason names
/// today's session.
AheadAdjustment withToday(AheadAdjustment ahead, TodayTraining training) {
  final done = training.hardestCardio;
  if (done == null) return ahead;
  final demand = done.demand;
  final spares = demand.legs >= lighterFrom || demand.upper >= lighterFrom;
  final covers = training.cardio.any((c) => c.coversCardio);
  if (!spares && !covers) return ahead;
  final aheadTop = ahead.legs > ahead.upper ? ahead.legs : ahead.upper;
  final todayTop = demand.legs > demand.upper ? demand.legs : demand.upper;
  final todayLeads = todayTop >= aheadTop || !ahead.changesAnything;
  return AheadAdjustment(
    legs: demand.legs > ahead.legs ? demand.legs : ahead.legs,
    upper: demand.upper > ahead.upper ? demand.upper : ahead.upper,
    cardio: CardioBlockChoice.none,
    because: todayLeads ? null : ahead.because,
    spared: todayLeads
        ? (spares
              ? (demand.legs >= demand.upper
                    ? SparedPart.legs
                    : SparedPart.upper)
              : null)
        : ahead.spared,
    today: todayLeads ? done : null,
  );
}

/// [recovery] with the muscles lifted today counted as spent, so that a
/// second session today trains others unless the lifter picks them.
RecoveryState sparedToday(RecoveryState recovery, Set<String> trained) =>
    RecoveryState(recovery.at, {
      for (final m in recovery.muscles)
        m.muscle: trained.contains(m.muscle)
            ? MuscleRecovery(
                muscle: m.muscle,
                freshness: m.freshness * 0.1,
                lastTrainedAt: m.lastTrainedAt,
                readyAt: m.readyAt,
              )
            : m,
    });
