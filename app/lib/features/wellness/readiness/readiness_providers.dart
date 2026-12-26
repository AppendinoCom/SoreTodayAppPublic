import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/prefs_provider.dart';
import '../../../domain/generator/smart_readiness.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../domain/wellness/check_in_prompt.dart';
import '../../../domain/wellness/readiness.dart';
import '../../../domain/wellness/readiness_advice.dart';
import '../../../domain/wellness/readiness_answer.dart';
import '../../../domain/wellness/readiness_day.dart';
import '../../../domain/wellness/readiness_offer.dart';
import '../../../domain/wellness/readiness_plan.dart';
import '../../../domain/wellness/readiness_rules.dart';
import '../../../domain/wellness/sleep_day.dart';
import '../../../domain/wellness/training_load.dart';
import '../../../domain/wellness/workout_readiness.dart';
import '../check_in/check_in_providers.dart';
import '../sleep/sleep_providers.dart';
import '../wellness_providers.dart';
import 'plan_today.dart';

/// Readiness of every day, each against its own baselines.
final readinessHistoryProvider = Provider<ReadinessHistory>(
  (ref) => ReadinessHistory(
    sleep: ref.watch(sleepInputsProvider),
    loads: ref.watch(dayLoadsProvider),
  ),
);

/// Readiness of the morning of a day; `null` without one.
final readinessOfProvider = Provider.family<Readiness?, CalendarDay>(
  (ref, day) => ref.watch(readinessHistoryProvider).on(day),
);

/// The offers still switched off (READINESS_PLAN.md §11.13); tests
/// override it to reach them before their slice turns them on.
final readinessPlanSwitchesProvider = Provider<ReadinessPlanSwitches>(
  (ref) => ReadinessPlanSwitches.shipped,
);

/// How today is eased by its answer (READINESS_PLAN.md §11.5): what
/// easy-only cardio, the guided picker and the plan's expected Strain
/// read. As planned without an answer or with *Readiness adjusts your
/// training* off.
final todayReadinessEaseProvider = Provider<ReadinessEase>((ref) {
  final prefs = ref.watch(prefsProvider).value?.wellness;
  if (prefs == null) return ReadinessEase.none;
  return dayEaseOf(
    prefs.planAnswers.on(ref.watch(wellnessTodayProvider)),
    adjusts: prefs.active && prefs.scores && prefs.readinessAdjusts,
  );
});

/// What today's answer asks of a Smart workout (READINESS_PLAN.md
/// §11.6), with the morning's band and score for its line. Nothing
/// without an answer, with *Readiness adjusts your training* off, for an
/// answer about the cardio alone (*Make it easier* leaves a lifting
/// workout as it is, as the applier does) and once the day was put on an
/// earlier workout (a day is applied once).
final smartReadinessProvider = Provider<ReadinessAdjustment>((ref) {
  final prefs = ref.watch(prefsProvider).value?.wellness;
  if (prefs == null) return ReadinessAdjustment.none;
  final answer = prefs.planAnswers.on(ref.watch(wellnessTodayProvider));
  if (answer == null || answer.cardioOnly) return ReadinessAdjustment.none;
  final workoutIds = ref.watch(todayWorkoutIdsProvider).value;
  if (workoutIds == null ? answer.applied : answer.isUsedUp(workoutIds)) {
    return ReadinessAdjustment.none;
  }
  final level = dayEaseOf(
    answer,
    adjusts: prefs.active && prefs.scores && prefs.readinessAdjusts,
  );
  if (level == ReadinessEase.none) return ReadinessAdjustment.none;
  return ReadinessAdjustment(
    level: level,
    band: answer.band,
    score: answer.score,
  );
});

/// Today's Readiness view as the Smart workout screen asks it (§11.3,
/// §11.6): the lifter is about to lift, so the offer is the lifting one
/// even on a day with nothing planned. One answer for the day, wherever it
/// is given.
final smartReadinessViewProvider = Provider<ReadinessView>((ref) {
  final today = ref.watch(wellnessTodayProvider);
  final view = ref.watch(readinessViewProvider(today));
  if (view.plan.lifting) return view;
  final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
  final plan = view.plan;
  final history = ref.watch(readinessHistoryProvider);
  return withTodaysOffer(
    ReadinessView(
      day: view.day,
      isToday: true,
      readiness: view.readiness,
      sleep: view.sleep,
      load: view.load,
      line: view.line,
      answer: prefs.wellness.planAnswers.on(today),
      plan: PlanToday(
        // Lifting about to start; the offer names it the Smart workout.
        liftingName: '',
        cardio: plan.cardio,
        load: plan.load,
        expectedStrain: plan.expectedStrain,
      ),
    ),
    yesterday: history.on(today.addDays(-1))?.band,
    prefs: prefs.wellness,
    started: view.started,
    switches: ref.watch(readinessPlanSwitchesProvider),
  );
});

/// A day's Readiness with what is said about it.
class ReadinessView {
  const ReadinessView({
    required this.day,
    required this.isToday,
    required this.sleep,
    required this.load,
    this.readiness,
    this.line,
    this.readinessPlan = ReadinessPlan.none,
    this.offer,
    this.answer,
    this.canChange = false,
    this.started = false,
    this.plan = PlanToday.none,
  });

  final CalendarDay day;
  final bool isToday;
  final Readiness? readiness;
  final SleepDay sleep;
  final TrainingLoad load;

  /// The line of advice (§3.4, §11.2); `null` without a Readiness.
  final ReadinessLine? line;

  /// Today's level and whether it asks (§11.3); [ReadinessPlan.none] on
  /// another day.
  final ReadinessPlan readinessPlan;

  /// The day's offer (§11.3); `null` when nothing is asked.
  final ReadinessOffer? offer;

  /// The lifter's answer for the day, while it stands: a stronger level
  /// since asks again and hides it.
  final ReadinessAnswer? answer;

  /// *Change* beside the answered line: the offer would come back, and no
  /// workout of today has started.
  final bool canChange;

  /// A workout of today has started: the day's answer is locked.
  final bool started;

  /// What is still planned today (today only).
  final PlanToday plan;

  /// What the lifter picked today.
  ReadinessChoice? get chose => answer?.choice;

  /// The Strain to aim for; `null` without a Readiness.
  StrainTarget? get target {
    final readiness = this.readiness;
    return readiness == null ? null : strainTargetOf(readiness.band);
  }
}

/// The Readiness view of a day: the score, the line, the offer.
final readinessViewProvider = Provider.family<ReadinessView, CalendarDay>((
  ref,
  day,
) {
  final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
  final history = ref.watch(readinessHistoryProvider);
  final isToday = day == ref.watch(wellnessTodayProvider);
  final readiness = history.on(day);
  final sleep = ref.watch(sleepDayProvider(day));
  final load = trainingLoadOf(
    ref.watch(dayLoadsProvider),
    day,
    logStart: ref.watch(logStartProvider),
  );
  final plan = isToday ? ref.watch(planTodayProvider) : PlanToday.none;
  final hard =
      plan.lifting &&
      (plan.expectedStrain ?? double.infinity) > ReadinessRules.lowTarget.high;
  final view = ReadinessView(
    day: day,
    isToday: isToday,
    readiness: readiness,
    sleep: sleep,
    load: load,
    plan: plan,
    answer: prefs.wellness.planAnswers.on(day),
    line: readiness == null
        ? null
        : readinessLineOf(
            readiness: readiness,
            hardSessionPlanned: hard,
            liftingPlanned: plan.lifting,
            cardioPlanned: plan.hasCardio,
            holdZone: inHoldZone(readiness),
            load: load.status,
            sleepDebt: sleep.bank.debt,
            before: history.bandsBefore(day, 2),
          ),
  );
  if (!isToday) return view;
  return withTodaysOffer(
    view,
    yesterday: history.on(day.addDays(-1))?.band,
    prefs: prefs.wellness,
    started: ref.watch(todayWorkoutIdsProvider).value?.isNotEmpty ?? false,
    switches: ref.watch(readinessPlanSwitchesProvider),
  );
});

/// [view] of today with its level, its offer and the answer that stands
/// (§11.3): answered, the offer is gone unless the level got stronger; a
/// started workout locks the day.
ReadinessView withTodaysOffer(
  ReadinessView view, {
  required ReadinessBand? yesterday,
  required WellnessPrefs prefs,
  required bool started,
  required ReadinessPlanSwitches switches,
}) {
  final today = todaysOffer(
    readiness: view.readiness,
    yesterday: yesterday,
    liftingPlanned: view.plan.lifting,
    cardioPlanned: view.plan.hasCardio,
    settings: ReadinessPlanSettings(
      // Never without Readiness shown (`wellnessScores`).
      adjusts: prefs.active && prefs.scores && prefs.readinessAdjusts,
      applyOnItsOwn: prefs.readinessApplies == ReadinessApplies.auto,
    ),
    started: started,
    answer: view.answer,
    switches: switches,
  );
  return ReadinessView(
    day: view.day,
    isToday: true,
    readiness: view.readiness,
    sleep: view.sleep,
    load: view.load,
    line: view.line,
    plan: view.plan,
    readinessPlan: today.plan,
    offer: today.offer,
    answer: today.stands ? view.answer : null,
    canChange: today.canChange,
    started: started,
  );
}

/// The Readiness card on Today (§3.3): with Wellness, its scores and
/// *Readiness on Today* on, and a Readiness or a Sleep score for today.
/// `null` hides it; the check-in card of 6.2 then stands alone.
class TodayReadiness {
  const TodayReadiness({required this.view, required this.asksCheckIn});

  final ReadinessView view;

  /// Today's check-in is on and unanswered: the card carries *Check in*.
  final bool asksCheckIn;
}

final todayReadinessProvider = Provider<TodayReadiness?>((ref) {
  final prefs = ref.watch(prefsProvider).value?.wellness;
  if (prefs == null ||
      !prefs.active ||
      !prefs.scores ||
      !prefs.readinessOnToday) {
    return null;
  }
  final view = ref.watch(
    readinessViewProvider(ref.watch(wellnessTodayProvider)),
  );
  if (view.readiness == null && view.sleep.score == null) return null;
  return TodayReadiness(
    view: view,
    asksCheckIn: ref.watch(todayCheckInCardProvider) == CheckInCard.ask,
  );
});

/// The scores of the [ReadinessRules.historyDays] days that end on a day,
/// oldest first.
final readinessScoresProvider = Provider.family<List<int?>, CalendarDay>(
  (ref, day) => ref
      .watch(readinessHistoryProvider)
      .scoresUpTo(day, ReadinessRules.historyDays),
);

/// Pushing or Overreaching while Readiness stayed low (§4.3): the load line
/// adds "…and you are not recovering well". Off with the scores hidden.
final notRecoveringProvider = Provider.family<bool, CalendarDay>((ref, day) {
  final prefs = ref.watch(prefsProvider).value?.wellness;
  if (prefs == null || !prefs.active || !prefs.scores) return false;
  final load = trainingLoadOf(
    ref.watch(dayLoadsProvider),
    day,
    logStart: ref.watch(logStartProvider),
  );
  return notRecoveringWell(
    load.status,
    ref
        .watch(readinessHistoryProvider)
        .scoresUpTo(day, ReadinessRules.recoveringDays),
  );
});
