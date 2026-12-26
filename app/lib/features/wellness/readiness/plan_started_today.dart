import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../domain/model/routine.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../domain/wellness/plan_as_applied.dart';
import '../../../domain/wellness/readiness_answer.dart';
import '../../../domain/wellness/readiness_apply.dart';
import '../../../domain/wellness/readiness_cardio_apply.dart';
import '../../../domain/wellness/readiness_offer.dart';
import '../../../domain/wellness/readiness_plan.dart';
import '../wellness_providers.dart';
import 'plan_today.dart';
import 'readiness_providers.dart';

/// The answer written when the day applies on its own as a workout
/// trained by [day] starts; `null` when the day asks.
ReadinessAnswer? answerOnItsOwn(
  Ref ref,
  WellnessPrefs prefs,
  CalendarDay today,
  Routine? day,
) {
  final history = ref.read(readinessHistoryProvider);
  final readiness = history.on(today);
  final yesterday = history.on(today.addDays(-1))?.band;
  final lifting = day != null && hasLift(day);
  final cardio = day != null && day.slots.any(isCardioSlot);
  final choice = choiceOnItsOwn(
    readiness: readiness,
    yesterday: yesterday,
    settings: ReadinessPlanSettings(
      adjusts: prefs.active && prefs.scores && prefs.readinessAdjusts,
      applyOnItsOwn: prefs.readinessApplies == ReadinessApplies.auto,
    ),
    lifting: lifting,
    cardio: cardio,
    switches: ref.read(readinessPlanSwitchesProvider),
  );
  if (choice == null || readiness == null) return null;
  final plan = readinessPlanOf(
    readiness: readiness,
    yesterday: yesterday,
    liftingPlanned: lifting,
    cardioPlanned: cardio,
    settings: const ReadinessPlanSettings(adjusts: true),
  );
  return ReadinessAnswer(
    level: plan.level,
    choice: choice,
    restFirst: plan.restFirst,
    cardioOnly: !lifting,
    band: readiness.band,
    score: readiness.score,
    confidence: plan.confidence,
    auto: true,
    at: ref.read(clockProvider)().toUtc(),
  );
}

/// A plan as the workout started from it today will have it: after *Go
/// lighter*, or on a day that applies on its own, with the sets taken out,
/// the rep in reserve and the eased cardio. The day is applied once, so a
/// second workout stays as planned, and an answer about the cardio alone
/// leaves a lifting plan as it is (as `lighterSessionApplierProvider`).
final planStartedTodayProvider = Provider<Routine Function(Routine)>((ref) {
  final prefs = ref.watch(prefsProvider).value?.wellness;
  if (prefs == null) return (plan) => plan;
  final today = ref.watch(wellnessTodayProvider);
  final given = prefs.planAnswers.on(today);
  final workoutIds = ref.watch(todayWorkoutIdsProvider).value ?? const {};
  if (given == null) ref.watch(readinessHistoryProvider);
  return (plan) {
    final answer = given ?? answerOnItsOwn(ref, prefs, today, plan);
    if (answer == null || answer.isUsedUp(workoutIds)) return plan;
    if (answer.cardioOnly && hasLift(plan)) return plan;
    return planAsApplied(
      plan,
      dayEaseOf(
        answer,
        adjusts: prefs.active && prefs.scores && prefs.readinessAdjusts,
      ),
      cardioOnly: answer.cardioOnly,
    );
  };
});
