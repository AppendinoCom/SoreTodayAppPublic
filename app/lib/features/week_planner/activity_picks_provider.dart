import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/cardio_providers.dart';
import '../../data/gym_providers.dart';
import '../../data/history_providers.dart';
import '../../data/planned_session_providers.dart';
import '../../data/providers.dart';
import '../../domain/cardio/cardio.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/week_planner/activity_picks.dart';
import '../../domain/week_planner/activity_plan.dart';

/// The activities the lifter planned themselves in the last 8 weeks and
/// the next 4, as plans.
final _ownPlansProvider = FutureProvider.autoDispose<List<ActivityPlan>>((
  ref,
) async {
  ref.watch(dataEpochProvider);
  final today = CalendarDay.of(ref.watch(clockProvider)());
  final rows = await ref
      .watch(plannedSessionRepositoryProvider)
      .between(today.addDays(-pickLookBack.inDays), today.addDays(28));
  return [for (final row in rows) ?row.activity];
});

/// What tells the activity sheet which activities the lifter does: the
/// log, their own plans, the cardio settings and the equipment of every
/// gym they have.
final pickSignalsProvider = Provider.autoDispose<PickSignals>((ref) {
  final now = ref.watch(clockProvider)();
  final log = ref.watch(trainingLogProvider).value ?? const [];
  final exercises = ref.watch(exerciseCatalogueProvider).value ?? const {};
  final distanceIds = distanceExerciseIds(exercises.values);
  final prefs = ref.watch(cardioPrefsProvider).value;
  final gyms = ref.watch(gymsProvider).value ?? const [];
  return PickSignals(
    now: now,
    loggedCardio: [
      for (final c in ref.watch(cardioActivitiesProvider)) (c.at, c.modality),
    ],
    liftedAt: [
      for (final w in log)
        if (w.exercises.any(
          (e) => e.sets.isNotEmpty && !isCardioExercise(e, distanceIds),
        ))
          w.startedAt,
    ],
    planned: ref.watch(_ownPlansProvider).value ?? const [],
    favourite: prefs?.standalone.activity,
    afterLifting: prefs != null && prefs.afterLifting.on
        ? prefs.afterLifting.activity
        : null,
    skipped: prefs?.skipped ?? const {},
    gymItems: gyms.isEmpty ? null : {for (final g in gyms) ...g.items},
  );
});
