import '../../domain/plan/day_range.dart';
import '../../l10n/generated/app_localizations.dart';
import 'plan_text.dart';
import 'run_state.dart';

/// Where the run of [state] stands, for the pills of its program: the
/// second time through it is `Cycle 2`. A program on a cycle of its own
/// says which one it is in, `Cycle 3 of 10`, and names the run beside it
/// from the second on: `Run 2`.
List<String> runTexts(AppLocalizations l10n, RunState state) {
  final run = state.run;
  final unit = planUnitOf(run.program);
  if (cycleDaysOf(run.program) == null) {
    return [l10n.cycleLabel(unit, run.cycle)];
  }
  return [
    if (state.progress.isCycleDone)
      l10n.wkCycleDone(unit)
    else
      l10n.wkWeekOf(unit, state.progress.currentWeek, run.weekCount),
    if (run.cycle > 1) l10n.cycleLabel(unit, run.cycle),
  ];
}
