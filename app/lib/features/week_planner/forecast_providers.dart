import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/cardio_providers.dart';
import '../../data/history_providers.dart';
import '../../data/providers.dart';
import '../../domain/cardio/cardio_log.dart';
import '../../domain/model/exercise.dart';
import '../../domain/model/workout.dart';
import '../../domain/recovery/recovery.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/week_planner/load_forecast.dart';
import '../../domain/week_planner/planned_session.dart';
import 'planner_providers.dart';

/// How fresh each muscle will be on the mornings of the days after
/// [today] up to Sunday, with [plans] counted as done (`forecastOn`).
Map<CalendarDay, RecoveryState> weekForecast({
  required CalendarDay today,
  required DateTime now,
  required List<Workout> log,
  required Map<String, Exercise> exercises,
  required List<PlannedSession> plans,
  required List<CardioActivity> cardio,
}) {
  final ids = {for (final w in log) w.id};
  return {
    for (final day in today.week)
      if (day.isAfter(today))
        day: forecastOn(
          day,
          workouts: log,
          exercises: exercises,
          plans: plans,
          now: now,
          cardio: cardio,
          workoutIds: ids,
        ),
  };
}

/// The week planner's forecast to show: the legs and the upper body of
/// each day after today, in bands, with what the week shows (the
/// accepted plan, else the proposal) counted as done.
final shownForecastProvider = Provider<Map<CalendarDay, PartsForecast>>((ref) {
  final week = ref.watch(plannedWeekProvider);
  final log = ref.watch(trainingLogProvider).value;
  final exercises = ref.watch(exerciseCatalogueProvider).value;
  if (week == null || log == null || exercises == null) return const {};
  final states = weekForecast(
    today: week.today,
    now: ref.watch(clockProvider)(),
    log: log,
    exercises: exercises,
    plans: week.shown,
    cardio: ref.watch(cardioActivitiesProvider),
  );
  return {
    for (final MapEntry(:key, :value) in states.entries)
      key: PartsForecast.of(value),
  };
});
