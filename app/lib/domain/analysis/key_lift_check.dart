import 'analysis_settings.dart';
import 'finding.dart';
import 'week_tally.dart';

/// How a strength plan trains one main lift: its main exercise, the
/// exercise of the lift's family with the most sets.
class KeyLiftTally {
  const KeyLiftTally({
    required this.lift,
    this.exerciseId,
    this.weeklySets = 0,
    this.daysPerWeek = 0,
    this.causes = const [],
  });

  final KeyLift lift;

  /// `null` when the plan has no exercise of the lift's family.
  final String? exerciseId;

  /// Direct work sets of that exercise a week.
  final double weeklySets;

  /// Days a week it is trained on.
  final double daysPerWeek;
  final List<Cause> causes;
}

/// The main exercise of [lift] in the week.
KeyLiftTally keyLiftTallyOf(WeekTally tally, KeyLift lift) {
  final byExercise = <String, List<SlotTally>>{};
  for (final slot in tally.slots) {
    if (slot.family != lift.family || slot.workSets <= 0) continue;
    (byExercise[slot.exerciseId] ??= []).add(slot);
  }
  if (byExercise.isEmpty) return KeyLiftTally(lift: lift);
  double setsOf(List<SlotTally> slots) =>
      slots.fold(0.0, (sum, slot) => sum + slot.workSets) * tally.week.perWeek;
  final main = byExercise.entries.reduce(
    (a, b) => setsOf(b.value) > setsOf(a.value) ? b : a,
  );
  final days = {for (final slot in main.value) slot.dayId};
  return KeyLiftTally(
    lift: lift,
    exerciseId: main.key,
    weeklySets: setsOf(main.value),
    daysPerWeek: days.length * tally.week.perWeek,
    causes: [
      for (final slot in main.value)
        Cause(
          dayId: slot.dayId,
          slotId: slot.slotId,
          exerciseId: slot.exerciseId,
          sets: slot.workSets * tally.week.perWeek,
        ),
    ],
  );
}

/// Each main lift's direct sets and days against what strength needs;
/// only for a goal that grades its main lifts.
List<Finding> keyLiftFindings(WeekTally tally, AnalysisSettings s) {
  final standard = s.standard;
  if (!standard.gradesKeyLifts) return const [];
  final findings = <Finding>[];
  for (final lift in KeyLift.values) {
    final finding = _keyLiftFinding(keyLiftTallyOf(tally, lift), s);
    if (finding != null) findings.add(finding);
  }
  return orOnTarget(
    CheckKind.keyLift,
    findings,
    target: Band.atLeast(standard.keyLiftSets),
  );
}

Finding? _keyLiftFinding(KeyLiftTally lift, AnalysisSettings s) {
  final standard = s.standard;
  final target = Band.atLeast(standard.keyLiftSets);
  final exerciseId = lift.exerciseId;
  if (exerciseId == null) {
    return Finding(
      kind: CheckKind.keyLift,
      status: CheckStatus.holdingBack,
      deviation: Deviation.missing,
      lift: lift.lift,
      target: target,
      fix: AddKeyLift(lift.lift),
    );
  }
  final fewSets = lift.weeklySets + 0.05 < standard.keyLiftSets;
  final fewDays = lift.daysPerWeek + 0.05 < standard.keyLiftDays;
  if (!fewSets && !fewDays) return null;
  return Finding(
    kind: CheckKind.keyLift,
    status: lift.weeklySets < standard.keyLiftSets / 2
        ? CheckStatus.holdingBack
        : CheckStatus.worthALook,
    deviation: Deviation.low,
    lift: lift.lift,
    value: lift.weeklySets,
    secondValue: lift.daysPerWeek,
    target: target,
    causes: lift.causes,
    fix: fewSets
        ? AddKeyLiftSets(lift.lift, exerciseId, standard.keyLiftSets.ceil())
        : AddKeyLiftDays(lift.lift, exerciseId, standard.keyLiftDays),
  );
}
