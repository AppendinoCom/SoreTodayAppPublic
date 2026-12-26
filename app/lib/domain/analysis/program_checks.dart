import '../model/planned_set.dart';
import '../model/program.dart';
import '../progression/progression_rule.dart';
import 'finding.dart';
import 'week_tally.dart';

/// Total work sets of one program week, per seven days: the week strip.
class WeekVolume {
  const WeekVolume({
    required this.weekNumber,
    required this.kind,
    required this.sets,
    this.isTest = false,
    this.averageRir,
  });

  final int weekNumber;
  final WeekKind kind;

  /// Whether it is there to test the maxima.
  final bool isTest;
  final double sets;

  /// The mean target RIR of its working sets that have one; `null` when
  /// none has.
  final double? averageRir;
}

/// The volume of [tally]'s week.
WeekVolume weekVolumeOf(WeekTally tally) {
  var rirSum = 0.0, rirCount = 0;
  for (final slot in tally.slots) {
    if (!slot.isMuscleWork) continue;
    for (final set in slot.slot.sets) {
      if (set.type != SetType.working || set.rir == null) continue;
      rirSum += set.rir!;
      rirCount++;
    }
  }
  return WeekVolume(
    weekNumber: tally.week.weekNumber ?? 1,
    kind: tally.week.kind,
    isTest: tally.week.isTest,
    sets:
        tally.days.fold(0.0, (sum, day) => sum + day.workSets) *
        tally.week.perWeek,
    averageRir: rirCount == 0 ? null : rirSum / rirCount,
  );
}

/// Whether the plan asks for more over time: weeks that change it, or a
/// progression rule on a day or an exercise.
List<Finding> progressionFindings(Program program) {
  final changes =
      program.weeks.any((w) => w.patches.isNotEmpty || w.order.isNotEmpty) ||
      program.days.any((d) => d.slots.any((s) => s.onlyWeeks != null));
  bool ruled(ProgressionRule? rule) =>
      rule != null && rule != ProgressionRule.none;
  final hasRule = program.days.any(
    (day) =>
        ruled(day.progression) || day.slots.any((s) => ruled(s.progression)),
  );
  if (changes || hasRule) {
    return [
      Finding(
        kind: CheckKind.progression,
        status: CheckStatus.onTarget,
        value: program.weeks.length.toDouble(),
      ),
    ];
  }
  return [
    Finding(
      kind: CheckKind.progression,
      status: CheckStatus.worthALook,
      deviation: Deviation.missing,
      value: program.weeks.length.toDouble(),
      fix: const AddProgression(),
    ),
  ];
}

/// A program this many weeks long or longer should have a lighter week.
const deloadDueWeeks = 6;

/// How often a lighter week is suggested.
const deloadEveryWeeks = 5;

/// A deload week whose sets are at most this share of a normal week's is
/// lighter by volume.
const _lighterShare = 0.9;

/// Lighter weeks in a long program, and whether they are lighter: fewer
/// sets, or an easier effort target, than the normal weeks.
List<Finding> deloadFindings(List<WeekVolume> weeks) {
  final normal = [
    for (final w in weeks)
      if (!w.kind.isEasy && !w.isTest) w,
  ];
  final deloads = [
    for (final w in weeks)
      if (w.kind == WeekKind.deload) w,
  ];
  if (deloads.isEmpty) {
    if (weeks.length < deloadDueWeeks) {
      return [Finding(kind: CheckKind.deload, status: CheckStatus.onTarget)];
    }
    return [
      Finding(
        kind: CheckKind.deload,
        status: CheckStatus.worthALook,
        deviation: Deviation.missing,
        value: weeks.length.toDouble(),
        fix: const AddDeloadWeek(deloadEveryWeeks),
      ),
    ];
  }
  if (normal.isEmpty) {
    return [Finding(kind: CheckKind.deload, status: CheckStatus.onTarget)];
  }
  final normalSets = normal.fold(0.0, (sum, w) => sum + w.sets) / normal.length;
  final normalRir = _mean([for (final w in normal) ?w.averageRir]);
  final findings = <Finding>[];
  for (final deload in deloads) {
    final share = normalSets == 0 ? 0.0 : deload.sets / normalSets;
    final easier =
        deload.averageRir != null &&
        normalRir != null &&
        deload.averageRir! > normalRir + 0.25;
    if (share <= _lighterShare || easier) continue;
    findings.add(
      Finding(
        kind: CheckKind.deload,
        status: CheckStatus.worthALook,
        deviation: Deviation.high,
        value: share,
        weeks: [deload.weekNumber],
        fix: LightenDeload(deload.weekNumber),
      ),
    );
  }
  return findings.isEmpty
      ? [Finding(kind: CheckKind.deload, status: CheckStatus.onTarget)]
      : findings;
}

double? _mean(List<double> values) => values.isEmpty
    ? null
    : values.fold(0.0, (sum, v) => sum + v) / values.length;

/// Whether a program of several weeks sets an effort target anywhere. A
/// set without one is never a finding; a periodised program with none at
/// all is worth a look, as its weeks cannot say how hard to go.
List<Finding> effortTargetFindings(Program program, List<WeekTally> weeks) {
  final hasRir = weeks.any(
    (week) => week.slots.any(
      (slot) => slot.slot.sets.any(
        (set) => set.type != SetType.warmup && set.rir != null,
      ),
    ),
  );
  if (hasRir || program.weeks.length < 2) {
    return [
      Finding(
        kind: CheckKind.effortTargets,
        status: CheckStatus.onTarget,
        value: hasRir ? 1 : 0,
      ),
    ];
  }
  return [
    const Finding(
      kind: CheckKind.effortTargets,
      status: CheckStatus.worthALook,
      deviation: Deviation.missing,
      fix: SetEffortTargets(),
    ),
  ];
}
