import 'analysis_settings.dart';
import 'finding.dart';
import 'plan_standards.dart';
import 'week_tally.dart';

/// Past this many times the band's top, a muscle's weekly sets hold the
/// plan back.
const _farAboveShare = 1.5;

/// Weekly work sets of every graded muscle against its band. In an intro,
/// a deload or a test week less is the point, so only too much is graded.
List<Finding> muscleVolumeFindings(WeekTally tally, AnalysisSettings s) {
  final findings = <Finding>[];
  for (final muscle in gradedMuscles) {
    final value = tally.weeklySets(muscle);
    final band = s.standard.weeklyBandOf(muscle);
    final finding = _volumeFinding(muscle, value, band, tally, s);
    if (finding != null) findings.add(finding);
  }
  return orOnTarget(CheckKind.muscleVolume, findings);
}

Finding? _volumeFinding(
  String muscle,
  double value,
  Band band,
  WeekTally tally,
  AnalysisSettings s,
) {
  final isMajor = majorMuscles.contains(muscle);
  if (band.isBelow(value) && !tally.week.isLighter) {
    final far = isMajor && value < s.standard.holdsBackBelow;
    return Finding(
      kind: CheckKind.muscleVolume,
      status: s.capForGoal(
        far ? CheckStatus.holdingBack : CheckStatus.worthALook,
      ),
      deviation: value == 0 ? Deviation.missing : Deviation.low,
      muscle: muscle,
      value: value,
      target: band,
      causes: tally.causesOf(muscle),
      fix: AddMuscleSets(muscle, wholeSets(band.min! - value)),
    );
  }
  if (band.isAbove(value)) {
    final far = value > band.max! * _farAboveShare;
    return Finding(
      kind: CheckKind.muscleVolume,
      status: s.capForGoal(
        far ? CheckStatus.holdingBack : CheckStatus.worthALook,
      ),
      deviation: Deviation.high,
      muscle: muscle,
      value: value,
      target: band,
      causes: tally.causesOf(muscle),
      fix: RemoveMuscleSets(muscle, wholeSets(value - band.max!)),
    );
  }
  return null;
}

/// Sets of a muscle that make a day count as training it.
const trainingDaySets = 1.0;

/// On how many days a week each big muscle is trained. A muscle with no
/// sets is the volume check's; this one looks at how the sets spread.
List<Finding> muscleFrequencyFindings(WeekTally tally, AnalysisSettings s) {
  final wanted = s.standard.minDaysPerMuscle.toDouble();
  final findings = <Finding>[];
  for (final muscle in majorMuscles) {
    if (tally.weeklySets(muscle) <= 0) continue;
    final days = tally.daysTraining(muscle, atLeast: trainingDaySets);
    final perWeek = days.length * tally.week.perWeek;
    if (perWeek + 0.05 >= wanted) continue;
    findings.add(
      Finding(
        kind: CheckKind.muscleFrequency,
        status: CheckStatus.worthALook,
        deviation: Deviation.low,
        muscle: muscle,
        value: perWeek,
        target: Band.atLeast(wanted),
        causes: tally.causesOf(muscle),
        fix: SpreadMuscle(muscle, s.standard.minDaysPerMuscle),
      ),
    );
  }
  return orOnTarget(
    CheckKind.muscleFrequency,
    findings,
    target: Band.atLeast(wanted),
  );
}

/// Sets past the session cap by this much hold a plan back.
const _farPastCap = 5.0;

/// Sets of each graded muscle in each session against the point past
/// which more sets in one session add little.
List<Finding> sessionMuscleFindings(WeekTally tally, AnalysisSettings s) {
  final cap = s.standard.sessionMuscleCap;
  final findings = <Finding>[];
  var most = 0.0;
  for (final day in tally.days) {
    for (final muscle in gradedMuscles) {
      final value = day.muscleSets[muscle] ?? 0;
      if (value > most) most = value;
      if (value <= cap) continue;
      findings.add(
        Finding(
          kind: CheckKind.sessionMuscleSets,
          status: value > cap + _farPastCap
              ? CheckStatus.holdingBack
              : CheckStatus.worthALook,
          deviation: Deviation.high,
          muscle: muscle,
          dayId: day.day.id,
          value: value,
          target: Band.atMost(cap),
          causes: _causesOnDays(tally, muscle, {day.day.id}),
          fix: MoveSetsToAnotherDay(muscle, day.day.id, wholeSets(value - cap)),
        ),
      );
    }
  }
  return orOnTarget(
    CheckKind.sessionMuscleSets,
    findings,
    value: most,
    target: Band.atMost(cap),
  );
}

/// What feeds [muscle] on some of the days, each with its sets in the
/// session: once, however often the cycle holds the day.
List<Cause> _causesOnDays(WeekTally tally, String muscle, Set<String> dayIds) {
  final seen = <(String, String)>{};
  return [
    for (final cause in tally.causesOf(muscle))
      if (dayIds.contains(cause.dayId) && seen.add((cause.dayId, cause.slotId)))
        Cause(
          dayId: cause.dayId,
          slotId: cause.slotId,
          exerciseId: cause.exerciseId,
          sets: cause.sets / tally.week.perWeek,
        ),
  ];
}

/// Sets of a slow muscle on each of two days in a row that make the pair
/// worth a look, and that make it hold the plan back.
const hardDaySets = 4.0;
const _veryHardDaySets = 8.0;

/// A slow muscle trained hard on two days in a row, at most one finding
/// per pair of days: the muscle hit hardest on both.
List<Finding> backToBackFindings(WeekTally tally) {
  final findings = <Finding>[];
  for (final (first, next) in _consecutive(tally)) {
    String? worst;
    var worstLow = 0.0;
    for (final muscle in slowMuscles) {
      final a = first.muscleSets[muscle] ?? 0;
      final b = next.muscleSets[muscle] ?? 0;
      final low = a < b ? a : b;
      if (low >= hardDaySets && low > worstLow) {
        (worst, worstLow) = (muscle, low);
      }
    }
    if (worst == null) continue;
    findings.add(_backToBack(tally, first, next, worst, worstLow));
  }
  return orOnTarget(CheckKind.backToBack, findings);
}

Finding _backToBack(
  WeekTally tally,
  DayTally first,
  DayTally next,
  String muscle,
  double low,
) => Finding(
  kind: CheckKind.backToBack,
  status: low >= _veryHardDaySets
      ? CheckStatus.holdingBack
      : CheckStatus.worthALook,
  deviation: Deviation.high,
  muscle: muscle,
  dayId: first.day.id,
  otherDayId: next.day.id,
  value: first.muscleSets[muscle] ?? 0,
  secondValue: next.muscleSets[muscle] ?? 0,
  target: const Band.atMost(hardDaySets),
  causes: _causesOnDays(tally, muscle, {first.day.id, next.day.id}),
  fix: SpaceDaysApart(muscle, first.day.id, next.day.id),
);

/// Pairs of training days on consecutive calendar days, the last day of
/// the week followed by the first of the next.
List<(DayTally, DayTally)> _consecutive(WeekTally tally) {
  final days = tally.days;
  if (days.length < 2) return const [];
  final span = tally.week.spanDays;
  return [
    for (var i = 0; i < days.length; i++)
      if (days[(i + 1) % days.length] case final next
          when (next.day.position - days[i].day.position) % span == 1)
        (days[i], next),
  ];
}
