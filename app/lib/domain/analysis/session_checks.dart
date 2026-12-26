import 'analysis_settings.dart';
import 'finding.dart';
import 'week_tally.dart';

/// Past the ceiling by this share, a session's sets or minutes hold the
/// plan back.
const _farPastSets = 1.35;
const _overTime = 1.1;
const _farOverTime = 1.4;

/// Work sets of each session against what a session holds well.
List<Finding> sessionWorkloadFindings(WeekTally tally, AnalysisSettings s) {
  final ceiling = s.standard.sessionWorkSets;
  final findings = <Finding>[];
  var most = 0.0;
  for (final day in tally.days) {
    final value = day.workSets;
    if (value > most) most = value;
    if (value <= ceiling) continue;
    findings.add(
      Finding(
        kind: CheckKind.sessionWorkload,
        status: value > ceiling * _farPastSets
            ? CheckStatus.holdingBack
            : CheckStatus.worthALook,
        deviation: Deviation.high,
        dayId: day.day.id,
        value: value,
        target: Band.atMost(ceiling),
        causes: _dayCauses(day),
        fix: TrimSets(day.day.id, wholeSets(value - ceiling)),
      ),
    );
  }
  return orOnTarget(
    CheckKind.sessionWorkload,
    findings,
    value: most,
    target: Band.atMost(ceiling),
  );
}

/// Estimated minutes of each session against the lifter's time; nothing
/// when the time is not known.
List<Finding> sessionTimeFindings(WeekTally tally, AnalysisSettings s) {
  final budget = s.sessionMinutes;
  if (budget == null) return const [];
  final findings = <Finding>[];
  var longest = 0;
  for (final day in tally.days) {
    final minutes = day.minutes;
    if (minutes > longest) longest = minutes;
    if (minutes <= budget * _overTime) continue;
    findings.add(
      Finding(
        kind: CheckKind.sessionTime,
        status: minutes > budget * _farOverTime
            ? CheckStatus.holdingBack
            : CheckStatus.worthALook,
        deviation: Deviation.high,
        dayId: day.day.id,
        value: minutes.toDouble(),
        target: Band.atMost(budget.toDouble()),
        causes: _dayCauses(day),
        fix: TrimMinutes(day.day.id, minutes - budget),
      ),
    );
  }
  return orOnTarget(
    CheckKind.sessionTime,
    findings,
    value: longest.toDouble(),
    target: Band.atMost(budget.toDouble()),
  );
}

List<Cause> _dayCauses(DayTally day) => [
  for (final slot in day.slots)
    if (slot.workSets > 0)
      Cause(
        dayId: day.day.id,
        slotId: slot.slotId,
        exerciseId: slot.exerciseId,
        sets: slot.workSets,
      ),
]..sort((a, b) => b.sets.compareTo(a.sets));
