import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/body_providers.dart';
import '../../data/body_weight_providers.dart';
import '../../data/history_providers.dart';
import '../../data/onboarding_providers.dart';
import '../../data/providers.dart';
import '../../domain/health/health_body.dart';
import '../../domain/body_weight/weight_rate.dart';
import '../../domain/onboarding/onboarding_profile.dart';
import '../../domain/run/week_kinds.dart';
import '../../domain/stats/muscle_progress.dart';
import '../../domain/stats/progress_summary.dart';
import '../../domain/stats/strength_trend.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../history/history_model.dart';

/// The goal the lifter picked, or `null` while they have not: the
/// training profile's goal, the setting the Smart workout and the first
/// start read too.
final progressGoalProvider = Provider<TrainingGoal?>(
  (ref) => ref.watch(onboardingProfileProvider).value?.goal,
);

/// Saves [goal] as the lifter's goal.
Future<void> setProgressGoal(WidgetRef ref, TrainingGoal goal) => ref
    .read(onboardingProfileProvider.notifier)
    .setAll({OnboardingProfile.keyGoal: goal.name});

/// How far back the Strength page reads: the recent half and the
/// earlier half it is compared with are each this long.
enum ProgressRange {
  fourWeeks(4),
  threeMonths(13),
  oneYear(52);

  const ProgressRange(this.halfWeeks);

  final int halfWeeks;
}

/// The range the Strength page shows; four weeks until the lifter picks
/// another.
final progressRangeProvider =
    NotifierProvider<ProgressRangeSetting, ProgressRange>(
      ProgressRangeSetting.new,
    );

class ProgressRangeSetting extends Notifier<ProgressRange> {
  @override
  ProgressRange build() => ProgressRange.fourWeeks;

  void set(ProgressRange range) => state = range;
}

/// The weeks progress is read over, up to now, in the picked range.
final progressWindowProvider = Provider<ProgressWindow>(
  (ref) => ProgressWindow(
    now: ref.watch(clockProvider)(),
    halfWeeks: ref.watch(progressRangeProvider).halfWeeks,
  ),
);

/// The last four weeks against the four before, whatever range the
/// Strength page shows: the overview always reads these.
final summaryWindowProvider = Provider<ProgressWindow>(
  (ref) => ProgressWindow(now: ref.watch(clockProvider)()),
);

final _weekKindsProvider = Provider<WeekKinds>((ref) {
  final programs = ref.watch(programsProvider).value ?? const {};
  return WeekKinds.of(programs.values);
});

List<MuscleProgress>? _musclesOver(Ref ref, ProgressWindow window) {
  final log = ref.watch(trainingLogProvider).value;
  final exercises = ref.watch(exerciseCatalogueProvider).value;
  if (log == null || exercises == null) return null;
  return muscleProgressOf(
    log,
    exercises,
    window,
    weekKinds: ref.watch(_weekKindsProvider),
  );
}

List<ExerciseTrend>? _liftsOver(Ref ref, ProgressWindow window) {
  final log = ref.watch(trainingLogProvider).value;
  if (log == null) return null;
  final sets = WindowSets.of(
    log,
    window,
    weekKinds: ref.watch(_weekKindsProvider),
  );
  return keyLifts([
    for (final id in sets.exerciseIds) ?exerciseTrendOf(id, sets),
  ]);
}

/// Every trained muscle's progress in the picked range, worst news first;
/// `null` while the log or the exercises load.
final muscleProgressProvider = Provider<List<MuscleProgress>?>(
  (ref) => _musclesOver(ref, ref.watch(progressWindowProvider)),
);

/// The lifts the lifter does most, with their trend in the picked range;
/// `null` while loading.
final keyLiftsProvider = Provider<List<ExerciseTrend>?>(
  (ref) => _liftsOver(ref, ref.watch(progressWindowProvider)),
);

/// The muscles' progress of the last four weeks, for the overview.
final summaryMusclesProvider = Provider<List<MuscleProgress>?>(
  (ref) => _musclesOver(ref, ref.watch(summaryWindowProvider)),
);

/// The key lifts of the last four weeks, for the overview.
final summaryLiftsProvider = Provider<List<ExerciseTrend>?>(
  (ref) => _liftsOver(ref, ref.watch(summaryWindowProvider)),
);

/// The body weight's rate of the last four weeks; `null` without enough
/// weigh-ins.
final weightRateProvider = Provider<WeightRate?>((ref) {
  final weighIns = ref.watch(weighInsProvider).value;
  if (weighIns == null) return null;
  return weightRateOf(
    weighIns,
    today: CalendarDay.of(ref.watch(clockProvider)()),
  );
});

/// The lifter's body fat day by day, oldest first: their own measurements
/// and the health store's on other days; empty without any.
final bodyFatProvider = Provider<List<BodyValue>>(
  (ref) => mergedBodyFat(
    ref.watch(measurementsProvider).value ?? const [],
    ref.watch(healthBodySamplesProvider).value ?? const [],
  ),
);

/// Lean body mass from the health store, oldest first; empty without any.
final leanMassProvider = Provider<List<BodyValue>>(
  (ref) =>
      leanMassByDay(ref.watch(healthBodySamplesProvider).value ?? const []),
);

/// Fat mass on days with both a weight and a body fat, oldest first.
final fatMassProvider = Provider<List<BodyValue>>(
  (ref) => fatMassByDay(
    ref.watch(weighInsProvider).value ?? const [],
    ref.watch(bodyFatProvider),
  ),
);

/// The overview's answer for the lifter's goal; `null` while the log
/// loads.
final progressSummaryProvider = Provider<ProgressSummary?>((ref) {
  final entries = ref.watch(historyEntriesProvider).value;
  if (entries == null) return null;
  return progressSummary(
    goal: ref.watch(progressGoalProvider),
    workouts: [for (final e in entries) e.workout],
    now: ref.watch(clockProvider)(),
    muscles: ref.watch(summaryMusclesProvider) ?? const [],
    lifts: ref.watch(summaryLiftsProvider) ?? const [],
    weightRate: ref.watch(weightRateProvider),
    recordWorkoutIds: {
      for (final e in entries)
        if (e.recordCount > 0) e.workout.id: e.recordCount,
    },
  );
});
