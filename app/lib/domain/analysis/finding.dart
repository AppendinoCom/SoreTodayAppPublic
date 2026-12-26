import 'analysis_status.dart';
import 'fix_hint.dart';
import 'movement_pattern.dart';

export 'analysis_status.dart';
export 'fix_hint.dart';
export 'movement_pattern.dart';

/// Which way a measured number misses its target.
enum Deviation {
  /// Within the target.
  none,

  /// Short of it.
  low,

  /// Past it.
  high,

  /// Not in the plan at all.
  missing,
}

/// One exercise of one day that feeds a number, and with how much.
class Cause {
  const Cause({
    required this.dayId,
    required this.slotId,
    required this.exerciseId,
    required this.sets,
  });

  final String dayId;
  final String slotId;
  final String exerciseId;

  /// What it gives the number: sets, fractional for helper muscles and
  /// set extensions; per week where the number is weekly.
  final double sets;
}

/// What a check found about one thing: a muscle, a pattern, a lift, a day
/// or the plan as a whole. It carries numbers and types only; a screen
/// words it.
class Finding {
  const Finding({
    required this.kind,
    required this.status,
    this.deviation = Deviation.none,
    this.muscle,
    this.pattern,
    this.lift,
    this.dayId,
    this.otherDayId,
    this.value = 0,
    this.secondValue,
    this.target,
    this.causes = const [],
    this.fix,
    this.weeks = const [],
    this.week,
  });

  final CheckKind kind;
  final CheckStatus status;
  final Deviation deviation;

  /// The muscle it is about, as the vocabulary names it.
  final String? muscle;
  final MovementPattern? pattern;
  final KeyLift? lift;

  /// The day it is about; for [CheckKind.backToBack] the first of two.
  final String? dayId;

  /// The second day of a back-to-back finding.
  final String? otherDayId;

  /// The measured number: weekly sets, days a week, minutes, a share or a
  /// ratio, by [kind].
  final double value;

  /// A second number where the check has one: the other side of a
  /// balance, the second day's sets, the days a key lift is trained.
  final double? secondValue;
  final Band? target;

  /// What feeds [value], most first.
  final List<Cause> causes;

  /// What would fix it; `null` when it is on target.
  final FixHint? fix;

  /// The program weeks (1-based) it was found in, for a program; empty for
  /// a single week.
  final List<int> weeks;

  /// The program week the numbers are from, for a program.
  final int? week;

  bool get isGuideline => kind.isGuideline;

  /// What tells two findings of one check apart.
  String get key => [
    kind.name,
    muscle ?? '',
    pattern?.name ?? '',
    lift?.name ?? '',
    dayId ?? '',
    otherDayId ?? '',
  ].join('|');

  /// The same finding for a program: off target in [weeks], its numbers
  /// from [week].
  Finding inWeeks(List<int> weeks, {int? week}) => Finding(
    kind: kind,
    status: status,
    deviation: deviation,
    muscle: muscle,
    pattern: pattern,
    lift: lift,
    dayId: dayId,
    otherDayId: otherDayId,
    value: value,
    secondValue: secondValue,
    target: target,
    causes: causes,
    fix: fix,
    weeks: weeks,
    week: week,
  );
}

/// [findings] worst first; within a status in check order, as found.
List<Finding> worstFirst(Iterable<Finding> findings) {
  final indexed = findings.toList().indexed.toList()
    ..sort((a, b) {
      final byStatus = b.$2.status.index.compareTo(a.$2.status.index);
      if (byStatus != 0) return byStatus;
      final byKind = a.$2.kind.index.compareTo(b.$2.kind.index);
      return byKind != 0 ? byKind : a.$1.compareTo(b.$1);
    });
  return [for (final (_, finding) in indexed) finding];
}

/// One finding of each check and subject, the worst: a cycle can hold the
/// same day twice, and what is said of it is said once.
List<Finding> onePerSubject(Iterable<Finding> findings) {
  final kept = <String, Finding>{};
  for (final finding in findings) {
    final other = kept[finding.key];
    if (other == null || finding.status.index > other.status.index) {
      kept[finding.key] = finding;
    }
  }
  return [...kept.values];
}

/// [value] as it is said beside [band]: whole or halves, but to a tenth
/// where that would put a number outside the band on its edge ("9.8 sets",
/// not "10 sets", below 10–20).
double besideBand(double value, Band? band) {
  final rounded = (value * 2).round() / 2;
  final min = band?.min, max = band?.max;
  if (min != null && value < min && rounded >= min) {
    return (value * 10).floor() / 10;
  }
  if (max != null && value > max && rounded <= max) {
    return (value * 10).ceil() / 10;
  }
  return rounded;
}
