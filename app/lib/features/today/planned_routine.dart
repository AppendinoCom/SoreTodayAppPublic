import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/routine_providers.dart';
import '../../domain/model/routine.dart';
import '../../domain/today/today_outlook.dart';
import '../program/program.dart';
import 'today_actions.dart';

/// The sets planned for [session], before today's answer eases them: the
/// program's day or a routine; `null` for a session with none, such as a
/// planned ride, and while they load.
Routine? plannedRoutineOf(WidgetRef ref, Upcoming session) {
  if (plannedRunDayOf(ref, session) case (
    :final run,
    :final week,
    :final dayId,
  )) {
    return run.progress.plan(week, dayId);
  }
  return weekRoutineOf(ref, session);
}

/// The day of the followed program [session] stands for; `null` when it is
/// not one, the program is paused, or the outlook still names a day of the
/// program just replaced.
({RunState run, int week, String dayId})? plannedRunDayOf(
  WidgetRef ref,
  Upcoming session,
) {
  final day = programDayOf(session);
  if (day == null) return null;
  final (:week, :dayId) = day;
  final run = ref.watch(runStateProvider).value;
  if (run == null || run.run.isPaused) return null;
  final isKnown =
      week <= run.run.weekCount &&
      run.run.program.days.any((d) => d.id == dayId);
  return isKnown ? (run: run, week: week, dayId: dayId) : null;
}

/// The routine [session] stands for: today's of the routine week, or the
/// one a lifting item of the week plan names.
Routine? weekRoutineOf(WidgetRef ref, Upcoming session) {
  final id = session.routineId ?? session.planned?.strength?.routineId;
  if (id == null) return null;
  final routines = ref.watch(routinesProvider).value ?? const [];
  return routines.where((r) => r.routine.id == id).firstOrNull?.routine;
}
