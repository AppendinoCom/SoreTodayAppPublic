import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/today/today_training.dart';
import '../domain/week_plan/calendar_day.dart';
import 'cardio_providers.dart';
import 'health/health_providers.dart';
import 'history_providers.dart';
import 'providers.dart';

/// What the lifter trained today so far, from the log (the phone, the
/// watch, sessions logged after the fact and workouts imported from the
/// health store); nothing while the log loads.
final todayTrainingProvider = Provider<TodayTraining>((ref) {
  final now = ref.watch(clockProvider)();
  final log = ref.watch(trainingLogProvider).value;
  final exercises = ref.watch(exerciseCatalogueProvider).value;
  if (log == null || exercises == null) {
    return TodayTraining(day: CalendarDay.of(now));
  }
  return todayTraining(
    now: now,
    workouts: log,
    exercises: exercises,
    cardio: ref.watch(cardioActivitiesProvider),
    imported: ref.watch(importedWorkoutIdsProvider).value ?? const {},
  );
});
