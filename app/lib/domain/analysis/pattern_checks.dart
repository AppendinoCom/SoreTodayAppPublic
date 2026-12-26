import '../library/movement.dart';
import 'analysis_settings.dart';
import 'finding.dart';
import 'week_tally.dart';

/// Weekly sets of each movement pattern; patterns not in the plan are 0.
/// Exercises that are not classified are left out.
Map<MovementPattern, double> patternSets(WeekTally tally) {
  final sets = {for (final pattern in MovementPattern.values) pattern: 0.0};
  for (final slot in tally.slots) {
    final pattern = slot.family == null ? null : patternOf(slot.family!);
    if (pattern == null || !slot.isMuscleWork) continue;
    sets[pattern] = sets[pattern]! + slot.workSets * tally.week.perWeek;
  }
  return sets;
}

/// Missing this many patterns or more holds a plan back.
const _manyMissing = 3;

/// Every basic pattern in the week at least once.
List<Finding> patternFindings(WeekTally tally) {
  final sets = patternSets(tally);
  final missing = [
    for (final MapEntry(key: pattern, value: value) in sets.entries)
      if (value <= 0) pattern,
  ];
  final status = missing.length >= _manyMissing
      ? CheckStatus.holdingBack
      : CheckStatus.worthALook;
  return orOnTarget(CheckKind.movementPatterns, [
    for (final pattern in missing)
      Finding(
        kind: CheckKind.movementPatterns,
        status: status,
        deviation: Deviation.missing,
        pattern: pattern,
        fix: AddPattern(pattern),
      ),
  ], value: (MovementPattern.values.length - missing.length).toDouble());
}

/// The guideline ranges of the two balances: pulling sets per pushing
/// set, hip-dominant sets per knee-dominant set. No research standard
/// exists for either; these are common coaching ranges.
const pushPullGuideline = Band(0.8, 1.5);
const quadHingeGuideline = Band(0.6, 1.5);

/// Weekly sets on each side of a balance; exercises that are not
/// classified are left out.
(double, double) balanceSets(
  WeekTally tally,
  BalanceSide? Function(MovementFamily family) sideOf,
  BalanceSide first,
) {
  var a = 0.0, b = 0.0;
  for (final slot in tally.slots) {
    final side = slot.family == null ? null : sideOf(slot.family!);
    if (side == null || !slot.isMuscleWork) continue;
    final sets = slot.workSets * tally.week.perWeek;
    if (side == first) {
      a += sets;
    } else {
      b += sets;
    }
  }
  return (a, b);
}

/// Pulling against pushing sets, as a guideline.
List<Finding> pushPullFindings(WeekTally tally) => _balance(
  tally,
  CheckKind.pushPullBalance,
  balanceSets(tally, pushPullSideOf, BalanceSide.push),
  pushPullGuideline,
  BalanceSide.push,
  BalanceSide.pull,
  pushPullSideOf,
);

/// Hip-dominant against knee-dominant leg sets, as a guideline.
List<Finding> quadHingeFindings(WeekTally tally) => _balance(
  tally,
  CheckKind.quadHingeBalance,
  balanceSets(tally, quadHingeSideOf, BalanceSide.quad),
  quadHingeGuideline,
  BalanceSide.quad,
  BalanceSide.hinge,
  quadHingeSideOf,
);

List<Finding> _balance(
  WeekTally tally,
  CheckKind kind,
  (double, double) sets,
  Band guideline,
  BalanceSide first,
  BalanceSide second,
  BalanceSide? Function(MovementFamily family) sideOf,
) {
  final (a, b) = sets;
  Finding of(Deviation deviation, FixHint? fix, CheckStatus status) => Finding(
    kind: kind,
    status: status,
    deviation: deviation,
    value: a,
    secondValue: b,
    target: guideline,
    causes: _sideCauses(tally, sideOf),
    fix: fix,
  );
  if (a + b <= 0) return [of(Deviation.none, null, CheckStatus.onTarget)];
  if (b < a * guideline.min!) {
    final add = wholeSets(a * guideline.min! - b);
    return [
      of(Deviation.low, AddBalanceSets(second, add), CheckStatus.worthALook),
    ];
  }
  if (b > a * guideline.max!) {
    final add = wholeSets(b / guideline.max! - a);
    return [
      of(Deviation.high, AddBalanceSets(first, add), CheckStatus.worthALook),
    ];
  }
  return [of(Deviation.none, null, CheckStatus.onTarget)];
}

List<Cause> _sideCauses(
  WeekTally tally,
  BalanceSide? Function(MovementFamily family) sideOf,
) => [
  for (final slot in tally.slots)
    if (slot.family != null &&
        sideOf(slot.family!) != null &&
        slot.workSets > 0)
      Cause(
        dayId: slot.dayId,
        slotId: slot.slotId,
        exerciseId: slot.exerciseId,
        sets: slot.workSets * tally.week.perWeek,
      ),
]..sort((x, y) => y.sets.compareTo(x.sets));

/// How the working sets of a week spread over heavy, moderate and light.
class RepMix {
  const RepMix({this.heavy = 0, this.moderate = 0, this.light = 0});

  final int heavy;
  final int moderate;
  final int light;

  int get total => heavy + moderate + light;

  double shareOf(RepBand band) => total == 0
      ? 0
      : switch (band) {
              RepBand.heavy => heavy,
              RepBand.moderate => moderate,
              RepBand.light => light,
            } /
            total;
}

/// The mix of [slots]' working sets with a rep count.
RepMix repMixOf(Iterable<SlotTally> slots) {
  var heavy = 0, moderate = 0, light = 0;
  for (final band in slots.expand((slot) => slot.repBands)) {
    switch (band) {
      case RepBand.heavy:
        heavy++;
      case RepBand.moderate:
        moderate++;
      case RepBand.light:
        light++;
    }
  }
  return RepMix(heavy: heavy, moderate: moderate, light: light);
}

/// The rep mix against the goal: not mostly very heavy for muscle and
/// fitness; some heavy work on the big lifts for strength.
List<Finding> repMixFindings(WeekTally tally, AnalysisSettings s) {
  final all = repMixOf(tally.slots);
  final ceiling = s.standard.maxHeavyShare;
  if (ceiling != null && all.shareOf(RepBand.heavy) > ceiling) {
    return [
      Finding(
        kind: CheckKind.repRangeMix,
        status: CheckStatus.worthALook,
        deviation: Deviation.high,
        value: all.shareOf(RepBand.heavy),
        target: Band.atMost(ceiling),
        fix: const AddRepBand(RepBand.moderate),
      ),
    ];
  }
  final floor = s.standard.minHeavyShare;
  final compound = repMixOf(
    tally.slots.where((slot) => slot.family?.isCompound ?? false),
  );
  if (floor != null && compound.total > 0) {
    final share = compound.shareOf(RepBand.heavy);
    if (share < floor) {
      return [
        Finding(
          kind: CheckKind.repRangeMix,
          status: share == 0 ? CheckStatus.holdingBack : CheckStatus.worthALook,
          deviation: share == 0 ? Deviation.missing : Deviation.low,
          value: share,
          target: Band.atLeast(floor),
          fix: const AddRepBand(RepBand.heavy),
        ),
      ];
    }
  }
  return [
    allOnTarget(CheckKind.repRangeMix, value: all.shareOf(RepBand.heavy)),
  ];
}
