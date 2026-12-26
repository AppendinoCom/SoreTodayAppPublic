import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/cardio_providers.dart';
import '../../data/recovery_providers.dart';
import '../../data/week_plan_providers.dart';
import '../../domain/run/run_calendar.dart';
import '../../domain/today/today_outlook.dart';
import '../../domain/today/week_strip.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/week_planner/planned_session.dart';
import '../program/program.dart';
import '../week_planner/week_planner.dart';
import 'today_outlook_provider.dart';
import 'week_glance_logic.dart';

export '../../domain/today/week_strip.dart';
export 'week_glance_logic.dart' show WeekGlance;

/// This week on Today: the seven days, the week's totals and how the
/// body recovers; whether any plan stands behind the week.
class WeekStripView {
  const WeekStripView({
    required this.days,
    required this.glance,
    required this.hasPlan,
    this.recovery,
    this.routineWeek,
  });

  final List<StripDay> days;
  final WeekGlance glance;

  /// A week plan, a program or a routine week says what the week holds;
  /// without one, the strip invites to plan it.
  final bool hasPlan;
  final ({bool legsFresh, bool upperFresh})? recovery;

  /// The routine week of a lifter who follows no program and has no week
  /// plan: its days open their sheet (move, put back, train) and "See your
  /// week" opens it.
  final WeekState? routineWeek;
}

/// The week strip under Today's card; `null` while it loads.
final weekStripProvider = Provider<WeekStripView?>((ref) {
  final week = ref.watch(plannedWeekProvider);
  if (week == null) return null;
  final today = week.today;
  final run = ref.watch(runStateProvider).value;
  final follows = run != null && !run.run.isPaused;
  final routines = ref.watch(weekStateProvider).value;
  final routineWeek =
      routines != null && (!routines.plan.isEmpty || routines.hasMoves);
  final outlook = ref.watch(todayOutlookProvider);
  final planned = <CalendarDay, Set<PlannedKind>>{};
  void add(CalendarDay day, PlannedKind kind) =>
      (planned[day] ??= {}).add(kind);
  if (week.isAccepted) {
    // A block after lifting is part of its lifting day.
    for (final s in week.stored) {
      if (!s.isAfterLifting) add(s.day, s.kind);
    }
  } else if (follows) {
    final calendar = RunCalendar(
      run.progress,
      today,
      trainedToday:
          outlook != null &&
          (outlook.done.isNotEmpty || outlook.inProgress.isNotEmpty),
    );
    for (final (day, _) in calendar.after(days: 6)) {
      if (day.isSameWeek(today)) add(day, PlannedKind.strength);
    }
  } else if (routineWeek) {
    for (final (index, day) in today.week.indexed) {
      if (routines.schedule[index].routineId != null) {
        add(day, PlannedKind.strength);
      }
    }
  }
  for (final u in outlook?.remaining ?? const <Upcoming>[]) {
    add(today, u.kind);
  }
  final recovery = ref.watch(recoveryProvider);
  return WeekStripView(
    days: weekStrip(
      today: today,
      trained: {
        for (final a in week.actuals.values)
          if (a.lifted || a.didCardio) a.day,
      },
      planned: planned,
    ),
    glance: weekGlanceOf(
      run: follows ? run.progress : null,
      schedule: routines?.schedule,
      trainedDays: routines?.trained.length ?? 0,
      cardio: ref.watch(cardioSuggestionProvider)?.progress,
      recovery: recovery,
      hasHistory: true,
    ),
    hasPlan:
        week.isAccepted || week.setup.hasSettings || follows || routineWeek,
    recovery: recoveryLine(recovery),
    routineWeek: routineWeek && !follows && !week.isAccepted ? routines : null,
  );
});
