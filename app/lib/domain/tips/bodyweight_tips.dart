import 'tip.dart';
import 'tip_context.dart';

/// The working tips of a bodyweight exercise (pull-ups, crunches, leg
/// raises) where the weighted rules have nothing to say because the set
/// was done with no added weight: [working] with each empty tip filled in
/// from the set's best earlier reps without weight.
///
/// More reps at no added weight is progress, so the tip names no weight
/// and aims for one rep more than that best ("11 reps · more than 10
/// reps"). After a break, and on a Readiness day (rule 4a), it asks for
/// the same reps again; a deload or an intro week asks for nothing more.
List<SetTip?> withBodyweightTips(TipContext context, List<SetTip?> working) {
  if (context.easyWeek != null) return working;
  return [
    for (final (index, tip) in working.indexed) tip ?? _repsTip(context, index),
  ];
}

SetTip? _repsTip(TipContext context, int index) {
  final best = context.history.bestUnloaded(context.working[index].type, index);
  final reps = best?.reps;
  if (reps == null || reps <= 0) return null;
  final again = context.breakDays != null || context.eased;
  final target = again ? reps : reps + 1;
  return context.tip(
    context.working[index],
    index,
    !again
        ? TipReason.aimHigher
        : context.breakDays != null
        ? TipReason.afterBreak
        : TipReason.readinessHold,
    repsMin: target,
    repsMax: target,
    baseReps: reps,
  );
}
