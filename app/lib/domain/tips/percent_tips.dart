import '../model/planned_set.dart';
import 'readiness_tips.dart';
import 'tip.dart';
import 'tip_context.dart';

/// Rule 12 of the tips: a set the plan gives as a percentage of a one-rep
/// max (`PlannedSet.percent`).
///
/// The percentage is the plan's own progression, so such a set goes at
/// what it comes to ([TipReason.percent]), whatever its history, a
/// progression rule, a deload or today's sets would say. A range starts at
/// its lower end. Without a known maximum there is no tip: the row still
/// says the percentage. On a lighter Readiness day a working set without a
/// target RIR is eased as any other (rule 4a).
SetTip? percentTip(TipContext context, PlannedSet set, int index) {
  final weight = context.percentWeight(set);
  if (weight == null) return null;
  final tip = context.tip(
    set,
    index,
    TipReason.percent,
    weight: weight,
    percent: set.percent,
    oneRepMax: context.max,
  );
  return set.type == SetType.working
      ? easedPercentTip(context, index, tip)
      : tip;
}

/// [tips] of [sets], with those of the sets planned as a percentage by it.
List<SetTip?> withPercentTips(
  TipContext context,
  List<PlannedSet> sets,
  List<SetTip?> tips,
) => [
  for (final (index, set) in sets.indexed)
    set.percent == null ? tips[index] : percentTip(context, set, index),
];
