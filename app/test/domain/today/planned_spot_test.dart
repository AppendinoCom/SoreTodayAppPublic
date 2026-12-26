import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/run/program_run.dart';
import 'package:soretoday/domain/run/run_progress.dart';
import 'package:soretoday/domain/today/upcoming_sources.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';

final _progress = RunProgress(
  ProgramRun(
    program: const Program(
      id: 'min-max',
      name: 'Min-Max',
      days: [Routine(id: 'd1', name: 'Full Body')],
      weeks: [ProgramWeek(), ProgramWeek()],
    ),
    cycle: 1,
  ),
  const [],
);

PlannedSession _planned(String programId) => PlannedSession(
  id: 's',
  day: CalendarDay(2026, 12, 21),
  kind: PlannedKind.strength,
  strength: StrengthPlan(
    source: StrengthSource.program,
    programId: programId,
    weekNumber: 2,
    dayId: 'd1',
  ),
);

void main() {
  test('a planned day of the run is that day of the run', () {
    final spot = plannedSpotOf(_planned('min-max'), _progress)!;
    expect((spot.week, spot.dayName), (2, 'Full Body'));
  });

  test('a day planned for another program is no day of the run', () {
    // A week planned while another program ran keeps its days.
    expect(plannedSpotOf(_planned('essentials'), _progress), isNull);
  });
}
