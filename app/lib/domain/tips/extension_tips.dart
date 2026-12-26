import '../model/planned_set.dart';
import 'percent_tips.dart';
import 'tip.dart';
import 'tip_context.dart';

/// What a drop set without a `weightChange` drops by, as the old app did:
/// a quarter of the working weight for each drop.
const defaultDrop = 0.25;

final _percent = RegExp(r'^([+-]?\d+(?:[.,]\d+)?)\s*%$');
final _absolute = RegExp(r'^([+-]\d+(?:[.,]\d+)?)\s*(kg|lbs?)?$');

/// Applies a planned `weightChange` to [weight] (kilograms): a share such
/// as `-25%`, or an amount such as `-5`, `-5kg` or `-10lb`. An amount
/// without a unit is kilograms. `null` when the text is neither.
double? applyWeightChange(String weightChange, double weight) {
  final text = weightChange.trim().toLowerCase();
  final percent = _percent.firstMatch(text);
  if (percent != null) return weight * (1 + _number(percent.group(1)!) / 100);
  final absolute = _absolute.firstMatch(text);
  if (absolute == null) return null;
  final amount = _number(absolute.group(1)!);
  final isPounds = absolute.group(2)?.startsWith('lb') ?? false;
  return weight + (isPounds ? amount / 2.20462 : amount);
}

double _number(String text) => double.parse(text.replaceAll(',', '.'));

/// The tips of the set extensions (drop sets, partials, holds, myo-reps):
/// each takes the weight of the set before it, changed by its
/// [PlannedSet.weightChange].
///
/// The chain starts at the last working set: the weight logged for it
/// today, or, until it is logged, the weight suggested for it. An extension
/// already logged today passes on the weight really used, and one planned
/// as a percentage of the maximum goes by that. A set extension
/// goes to failure (RIR 0) unless the plan says otherwise. The old app
/// ignored `weightChange` and always dropped to 75 % and 50 %.
List<SetTip?> extensionTips(TipContext context, List<SetTip?> workingTips) {
  final lastWorking = context.working.length - 1;
  var weight = lastWorking < 0
      ? null
      : context.done(SetType.working, lastWorking)?.weight?.toDouble() ??
            workingTips[lastWorking]?.weight;
  final working = weight;
  final counts = <SetType, int>{};
  final tips = <SetTip?>[];
  for (final set in context.plan) {
    if (set.type == SetType.warmup || set.type == SetType.working) continue;
    final index = counts.update(set.type, (n) => n + 1, ifAbsent: () => 0);
    if (set.percent != null) {
      final tip = percentTip(context, set, index);
      tips.add(tip);
      weight =
          context.done(set.type, index)?.weight?.toDouble() ??
          tip?.weight ??
          weight;
      continue;
    }
    if (weight == null || working == null) {
      tips.add(null);
      continue;
    }
    final changed = _changed(set, weight, working);
    final suggested = context.grid.nearest(changed);
    tips.add(
      context.tip(
        set,
        index,
        TipReason.derived,
        weight: suggested,
        rir: set.rir ?? 0,
        baseWeight: working,
        factor: changed / working,
      ),
    );
    weight = context.done(set.type, index)?.weight?.toDouble() ?? suggested;
  }
  return tips;
}

double _changed(PlannedSet set, double previous, double working) {
  final change = set.weightChange;
  final changed = change == null ? null : applyWeightChange(change, previous);
  if (changed != null) return changed;
  return set.type == SetType.drop ? previous - working * defaultDrop : previous;
}
