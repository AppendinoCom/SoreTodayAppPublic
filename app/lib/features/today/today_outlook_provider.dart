import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/history_providers.dart';
import '../../data/providers.dart';
import '../../data/week_plan_providers.dart';
import '../../domain/model/workout.dart';
import '../../domain/run/run_progress.dart';
import '../../domain/today/today_outlook.dart';
import '../../domain/today/upcoming_sources.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/week_planner/planned_session.dart';
import '../program/program.dart';
import '../week_planner/week_planner.dart';
import '../../domain/model/workout_time.dart';

/// Today's status and what comes next, from the planned week where the
/// lifter accepted one, else the followed program, else the routine week.
final todayOutlookProvider = Provider<TodayOutlook?>((ref) {
  final log = ref.watch(trainingLogProvider).value;
  final week = ref.watch(plannedWeekProvider);
  final runState = ref.watch(runStateProvider);
  final routines = ref.watch(weekStateProvider).value;
  if (log == null || week == null || runState.isLoading) return null;
  final today = CalendarDay.of(ref.watch(clockProvider)());
  final run = runState.value;
  final progress = run == null || run.run.isPaused ? null : run.progress;
  final ofToday = [
    for (final w in log)
      if (CalendarDay.of(w.startedAt) == today) w,
  ];
  final yesterday = today.addDays(-1);
  final trainedYesterday = log.any(
    (w) => CalendarDay.of(w.startedAt) == yesterday,
  );
  final cardioIds = week.actuals[today]?.cardioWorkoutIds ?? const {};
  final strengthIds = week.actuals[today]?.strengthWorkoutIds ?? const {};
  final sessions = [
    for (final w in ofToday)
      TodaySession(
        workoutId: w.id,
        title: _titleOf(w, run?.progress),
        importedFrom: w.importedFrom,
        kind: cardioIds.contains(w.id) && !strengthIds.contains(w.id)
            ? PlannedKind.cardio
            : PlannedKind.strength,
        minutes: switch (w.completedAt) {
          final end? => activeTime(w, end).inMinutes,
          null => null,
        },
        inProgress: w.completedAt == null,
      ),
  ];
  final fallback = progress != null
      ? programView(
          progress,
          today,
          trainedToday: ofToday.isNotEmpty,
          trainedYesterday: trainedYesterday,
          moves: routines?.moves ?? const [],
        )
      : routines != null && !routines.plan.isEmpty
      ? routineWeekView(
          today: today,
          thisWeek: [for (final d in routines.schedule) d.routineId],
          standing: {
            for (var weekday = 1; weekday <= 7; weekday++)
              weekday: ?routines.plan.routineOn(weekday),
          },
          names: {for (final r in routines.routines.values) r.id: r.name},
          trainedYesterday: trainedYesterday,
        )
      : const PlanView();
  // Without an accepted plan the stored week is the lifter's own
  // activities alone: they still say what today holds.
  final stored = plannedWeekView(
    week.stored,
    today,
    isMissed: (s) => week.status(s) == PlannedStatus.missed,
    spotOf: (s) => plannedSpotOf(s, progress),
  );
  final view = week.isAccepted
      ? _withFallback(stored, fallback)
      : withOwnItems(fallback, stored);
  return todayOutlook(
    today: today,
    sessions: sessions,
    plannedToday: view.today,
    upcoming: view.upcoming,
    missedYesterday: view.missedYesterday,
  );
});

/// The planned week ends on Sunday; after its last session the program or
/// routine week says what comes.
PlanView _withFallback(PlanView planned, PlanView fallback) {
  if (planned.upcoming.any((u) => !u.isRest)) return planned;
  final sunday = planned.today.firstOrNull?.day?.weekStart.addDays(6);
  return PlanView(
    today: planned.today,
    missedYesterday: planned.missedYesterday,
    upcoming: [
      ...planned.upcoming,
      for (final u in fallback.upcoming)
        if (u.day == null || sunday == null || u.day!.isAfter(sunday)) u,
    ],
  );
}

String _titleOf(Workout w, RunProgress? progress) {
  final position = w.position;
  if (w.name case final name? when name.isNotEmpty) return name;
  if (position != null && progress != null) {
    if (position.programId == progress.run.program.id) {
      return progress.plan(position.weekNumber, position.dayId).name;
    }
  }
  return w.plan?.name ?? '';
}
