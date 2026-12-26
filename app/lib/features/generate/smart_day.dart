import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/cardio_providers.dart';
import '../../data/history_providers.dart';
import '../../data/planned_session_providers.dart';
import '../../data/providers.dart';
import '../../data/recovery_providers.dart';
import '../../data/today_training_providers.dart';
import '../../domain/generator/ahead_plan.dart';
import '../../domain/generator/today_fatigue.dart';
import '../../domain/generator/workout_focus.dart';
import '../../domain/recovery/recovery.dart';
import '../../domain/today/proposal_day.dart';
import '../../domain/today/today_training.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/week_planner/load_forecast.dart';
import '../../domain/week_planner/planned_session.dart';
import '../today/day_advice_providers.dart';

/// The day a Smart workout is made for and what it is made from: the
/// moment, recovery then, the plans of the days after it and what was
/// done today.
class SmartDay {
  const SmartDay({
    required this.entry,
    required this.day,
    required this.training,
    required this.now,
    required this.recovery,
    required this.plans,
    required this.ahead,
    required this.againToday,
    this.focus,
  });

  final SmartEntry entry;
  final ProposalDay day;
  final TodayTraining training;

  /// The moment the workout is made for: now, or the morning of [day].
  final DateTime now;
  final RecoveryState recovery;

  /// The lifter's plans within [aheadDays] after [day].
  final List<PlannedSession> plans;
  final AheadAdjustment ahead;

  /// A second session today, which the lifter chose after lifting.
  final bool againToday;

  /// The split the plan's lifting item on [day] asks for, as the choice
  /// when the lifter made none.
  final WorkoutFocus? focus;
}

/// The [SmartDay] of now: after lifting today the next lifting day,
/// unless the lifter asked to train [againToday]; the plans ahead count
/// unless they asked to [planAsUsual]; cardio done today counts for a
/// workout of today, and so do the muscles lifted today for a second
/// session.
SmartDay smartDayOf(
  Ref ref, {
  required bool againToday,
  required bool planAsUsual,
}) {
  final clock = ref.watch(clockProvider)();
  final training = ref.watch(todayTrainingProvider);
  final upcoming =
      ref.watch(upcomingPlansProvider).value ?? const <PlannedSession>[];
  final entry = ref.watch(smartEntryProvider);
  final later = entry is SmartForLater && !againToday ? entry : null;
  final day = later?.day ?? ProposalDay.today(training.day);
  final now = day.momentFor(clock);
  final plans = [
    for (final plan in upcoming)
      if (day.day.daysUntil(plan.day) case final d
          when d >= 1 && d <= aheadDays)
        plan,
  ];
  var ahead = planAsUsual ? AheadAdjustment.none : aheadOf(plans, day.day);
  if (day.isToday && !planAsUsual) ahead = withToday(ahead, training);
  if (!planAsUsual) {
    if (taperFor(upcoming, day.day) case final taper?) {
      ahead = ahead.tapered(taper.race, taper.share);
    }
  }
  var recovery = day.isToday
      ? ref.watch(recoveryProvider)
      : _recoveryAt(ref, now, clock, upcoming);
  final again = againToday && entry is SmartForLater;
  if (again && training.lifted) {
    recovery = sparedToday(recovery, training.trainedMuscles);
  }
  final focus = later?.planned?.strength?.focus;
  return SmartDay(
    entry: entry,
    day: day,
    training: training,
    now: now,
    recovery: recovery,
    plans: plans,
    ahead: ahead,
    againToday: again,
    focus: focus == WorkoutFocus.auto ? null : focus,
  );
}

/// The forecast for a later day: the log and the plans before [at]
/// (today's still to do, and the days after), each counted as done.
RecoveryState _recoveryAt(
  Ref ref,
  DateTime at,
  DateTime now,
  List<PlannedSession> upcoming,
) {
  final log = ref.watch(trainingLogProvider).value;
  final exercises = ref.watch(exerciseCatalogueProvider).value;
  if (log == null || exercises == null) return RecoveryState.fresh(at);
  final today = CalendarDay.of(now);
  final todays = [
    for (final s
        in ref.watch(storedWeekProvider).value ?? const <PlannedSession>[])
      if (s.day == today) s,
  ];
  return forecastAt(
    at,
    workouts: log,
    exercises: exercises,
    plans: [...todays, ...upcoming],
    now: now,
    cardio: ref.watch(cardioActivitiesProvider),
    workoutIds: {for (final w in log) w.id},
  );
}
