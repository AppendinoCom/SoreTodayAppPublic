import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/recovery/recovery.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_plan/week_plan.dart';
import 'package:soretoday/domain/week_planner/load_forecast.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';

import '../today/today_builders.dart' as b;

/// Monday 7 December 2026, 9:00.
final now = DateTime(2026, 12, 7, 9);
final today = CalendarDay.of(now);

const Map<String, Exercise> exercises = b.exercises;

PlannedSession run(CalendarDay day, {double km = 15, String id = 'run'}) =>
    PlannedSession.ofActivity(
      id: id,
      day: day,
      activity: ActivityPlan(type: ActivityType.run, distanceKm: km),
    );

void main() {
  final log = [b.lifting('w1', now.subtract(const Duration(hours: 20)))];

  test('the forecast for now is the state of the log, plans or not', () {
    final plain = recoveryOf(log, exercises: exercises, now: now);
    final withPlans = forecastAt(
      now,
      workouts: log,
      exercises: exercises,
      plans: [
        run(today),
        run(today.addDays(1), id: 'r2'),
      ],
      now: now,
    );
    final future = recoveryOf(
      log,
      exercises: exercises,
      now: now,
      planned: [
        TimedLoad(
          at: now.add(const Duration(hours: 3)),
          muscles: const {Muscle.quads: 6},
        ),
      ],
    );
    for (final m in plain.muscles) {
      expect(withPlans.of(m.muscle)!.freshness, m.freshness, reason: m.muscle);
      expect(future.of(m.muscle)!.freshness, m.freshness, reason: m.muscle);
    }
  });

  test('a 15 km run tomorrow leaves the legs tired the morning after', () {
    final dayAfter = today.addDays(2);
    final without = forecastOn(
      dayAfter,
      workouts: const [],
      exercises: exercises,
      plans: const [],
      now: now,
    );
    final withRun = forecastOn(
      dayAfter,
      workouts: const [],
      exercises: exercises,
      plans: [run(today.addDays(1))],
      now: now,
    );
    expect(PartsForecast.of(without).legs, FreshnessBand.fresh);
    expect(withRun.of(Muscle.quads)!.freshness, lessThan(0.85));
    expect(PartsForecast.of(withRun).legs, isNot(FreshnessBand.fresh));
    expect(PartsForecast.of(withRun).upper, FreshnessBand.fresh);
  });

  test('a run on the day itself counts only from the day after', () {
    final tomorrow = today.addDays(1);
    final on = forecastOn(
      tomorrow,
      workouts: const [],
      exercises: exercises,
      plans: [run(tomorrow)],
      now: now,
    );
    expect(on.of(Muscle.quads)!.freshness, 1);
  });

  test('an imported run replaces the estimate of the planned one', () {
    final planned = run(today, km: 21);
    final imported = b.run('import-1', now.subtract(const Duration(hours: 1)));
    expect(replacedByActual(planned, [imported], const {}), isTrue);
    final loads = plannedLoadsBefore(
      [planned],
      now: now,
      until: today.addDays(1).at(forecastHour, 0),
      cardio: [imported],
    );
    expect(loads, isEmpty);
    final notYet = plannedLoadsBefore(
      [planned],
      now: now,
      until: today.addDays(1).at(forecastHour, 0),
    );
    expect(notYet, hasLength(1));
  });

  test('bands are coarse: fresh, recovering, tired', () {
    expect(FreshnessBand.of(1), FreshnessBand.fresh);
    expect(FreshnessBand.of(0.85), FreshnessBand.fresh);
    expect(FreshnessBand.of(0.7), FreshnessBand.recovering);
    expect(FreshnessBand.of(0.59), FreshnessBand.tired);
  });

  test('a swapped program day moves for this week only', () {
    final plan = WeekPlan(const {2: 'lower', 4: 'upper'});
    final move = DayMove(
      from: today.addDays(1),
      to: today.addDays(3),
      movedAt: now,
    );
    final thisWeek = weekSchedule(plan, [move], today);
    expect(thisWeek[1].routineId, 'upper');
    expect(thisWeek[3].routineId, 'lower');
    final nextWeek = weekSchedule(plan, [move], today.addDays(7));
    expect(nextWeek[1].routineId, 'lower');
  });
}
