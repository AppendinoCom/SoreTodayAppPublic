import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/run/run_calendar.dart';
import '../domain/run/run_progress.dart';
import '../domain/settings/app_focus.dart';
import '../domain/week_plan/calendar_day.dart';
import '../domain/week_plan/week_plan.dart';
import '../domain/week_plan/workout_reminder.dart';
import 'prefs_provider.dart';
import 'providers.dart';
import 'routine_providers.dart';
import 'week_plan_providers.dart';

/// When the workout reminder should go off in the days ahead, soonest
/// first; `null` while the lifter has it off or the app is in Wellness
/// focus ([workoutRemindersScheduled]). A followed program plans by its
/// weekly schedule, otherwise the lifter's week plan does.
final reminderTimesProvider = StreamProvider<List<DateTime>?>((ref) async* {
  final setting = ref.watch(
    prefsProvider.select(
      (prefs) => prefs.whenData(
        (prefs) => (
          workoutRemindersScheduled(
            focus: prefs.focus,
            reminderOn: prefs.workoutReminder,
          ),
          prefs.reminderMinutes,
        ),
      ),
    ),
  );
  final (isOn, minutes) = setting.value ?? (false, defaultReminderMinutes);
  if (!isOn) {
    yield null;
    return;
  }
  final db = ref.watch(databaseProvider);
  final programs = ref.watch(programRepositoryProvider);
  final weeks = ref.watch(weekPlanRepositoryProvider);
  final routines = ref.watch(routineRepositoryProvider);
  final workouts = ref.watch(workoutRepositoryProvider);
  final clock = ref.watch(clockProvider);
  Future<List<DateTime>> load() async {
    final now = clock();
    final today = CalendarDay.of(now);
    final run = await programs.activeRun();
    final startedToday = (await weeks.trainedDays(today, today)).isNotEmpty;
    final IsPlanned isPlanned;
    if (run != null && !run.isPaused) {
      final log = await workouts.ofRun(run.program.id, run.cycle);
      isPlanned = RunCalendar(
        RunProgress(run, log),
        today,
        trainedToday: startedToday,
      ).plannedDays().contains;
    } else {
      final ids = {for (final entry in await routines.all()) entry.routine.id};
      isPlanned = weekPlanPlan(
        (await weeks.plan()).onlyRoutines(ids),
        currentMoves(await weeks.moves(), today),
      );
    }
    return reminderTimes(
      now: now,
      isPlanned: isPlanned,
      startedToday: startedToday,
      minutesOfDay: minutes,
    );
  }

  yield await load();
  final updates = db.tableUpdates(
    TableUpdateQuery.onAllTables([
      db.programs,
      db.programRuns,
      db.weekPlanDays,
      db.dayMoves,
      db.routines,
      db.workouts,
    ]),
  );
  await for (final _ in updates) {
    yield await load();
  }
});
