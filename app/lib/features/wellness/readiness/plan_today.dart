import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../data/routine_providers.dart';
import '../../../domain/model/routine.dart';
import '../../../domain/today/today_outlook.dart';
import '../../../domain/week_planner/planned_session.dart';
import '../../../domain/wellness/plan_as_applied.dart';
import '../../../domain/wellness/readiness_advice.dart';
import '../../../domain/wellness/readiness_answer.dart';
import '../../../domain/wellness/strain.dart';
import '../../../domain/wellness/workout_readiness.dart';
import '../../../domain/wellness/readiness_cardio_apply.dart' show isCardioSlot;
import '../../generate/smart_entry.dart' show smartPlanTodayProvider;
import '../../program/program.dart';
// The outlook is Today's; it does not import this feature.
import '../../today/today_outlook_provider.dart';
import '../wellness_providers.dart';

/// What is still planned today, as Readiness and the Strain target read
/// it (docs/WELLNESS.md §3.4, §4.2).
class PlanToday {
  const PlanToday({
    this.liftingName,
    this.liftingPlan,
    this.programDay,
    this.liftingItem,
    this.cardio,
    this.load = 0,
    this.expectedStrain,
  });

  static const none = PlanToday();

  /// The first lifting session still planned today and its plan, when
  /// known (a program day or a routine).
  final String? liftingName;
  final Routine? liftingPlan;

  /// The program day it is, when it is one.
  final ({int week, String dayId})? programDay;

  /// The item of the weekly plan the lifting is, when it is one.
  final PlannedSession? liftingItem;

  /// The first cardio session still planned today, named as Today names
  /// it (`upcomingName`); `null` without one.
  final Upcoming? cardio;

  /// Load points of what is still planned (§4.1, counted from the plan
  /// as the day's answer applies it, READINESS_PLAN.md §11.5).
  final double load;

  /// The day's Strain if the plan is done: what is done plus [load], on
  /// the day's scale; `null` with nothing left planned.
  final double? expectedStrain;

  bool get lifting => liftingName != null;

  bool get hasCardio => cardio != null;

  /// The item of the weekly plan the day's offer is about; `null` for a
  /// program day or a routine of the week, which move with their day.
  PlannedSession? get item => lifting ? liftingItem : cardio?.planned;
}

/// Today's plan still to do, with its expected Strain.
final planTodayProvider = Provider<PlanToday>((ref) {
  final outlook = ref.watch(todayOutlookProvider);
  if (outlook == null || outlook.remaining.isEmpty) return PlanToday.none;
  final run = ref.watch(runStateProvider).value;
  final routines = ref.watch(routinesProvider).value ?? const [];
  final exercises = ref.watch(exerciseCatalogueProvider).value ?? const {};
  final applied = _appliedAnswer(ref);
  final cardioLoad = _cardioLoad(applied.ease);
  String? name;
  Routine? plan;
  ({int week, String dayId})? programDay;
  PlannedSession? item;
  Upcoming? cardio;
  var load = 0.0;
  for (final u in outlook.remaining) {
    if (u.kind == PlannedKind.cardio) {
      cardio ??= u;
      load += cardioLoad(u);
      continue;
    }
    if (u.kind != PlannedKind.strength) continue;
    // A day the Smart workout makes counts as it is generated, with what
    // the day's answer did to it already (READINESS_PLAN.md §11.6).
    if (u.planned?.strength?.source == StrengthSource.smart) {
      final smart = ref.watch(smartPlanTodayProvider);
      if (smart != null) {
        load += plannedLoadOf(smart, exercises);
        // Its cardio block is the planned one, counted with it.
        if (!smart.slots.any(isCardioSlot)) {
          load += _blockLoad(u, applied.ease);
        }
        if (name == null) {
          name = u.title ?? '';
          item = u.planned;
        }
        continue;
      }
    }
    final day = _programDayOf(u);
    Routine? routine;
    if (day != null && run != null && !run.run.isPaused) {
      final known = run.run.program.days.any((d) => d.id == day.dayId);
      if (known && day.week <= run.run.weekCount) {
        routine = run.progress.plan(day.week, day.dayId);
      }
    } else {
      final id = u.routineId ?? u.planned?.strength?.routineId;
      routine = routines.where((r) => r.routine.id == id).firstOrNull?.routine;
    }
    if (routine != null) {
      load += plannedLoadOf(
        planAsApplied(routine, applied.ease, cardioOnly: applied.cardioOnly),
        {...exercises, ...?run?.exercises},
      );
    }
    load += _blockLoad(u, applied.ease);
    if (name == null) {
      name = routine?.name ?? u.title ?? '';
      plan = routine;
      item = u.planned;
      programDay = routine == null ? null : day;
    }
  }
  final today = ref.watch(wellnessTodayProvider);
  final strain = dayStrainOf(ref.watch(dayLoadsProvider), today);
  return PlanToday(
    liftingName: name,
    liftingPlan: plan,
    programDay: programDay,
    liftingItem: item,
    cardio: cardio,
    load: load,
    expectedStrain: load <= 0
        ? null
        : strainOf(strain.load.total + load, strain.scale),
  );
});

/// How today's answer eases the plan before its workout starts
/// (READINESS_PLAN.md §11.5): the expected Strain counts the plan as
/// applied. Read from the stored answer, not from the Readiness view,
/// which itself reads this plan.
({ReadinessEase ease, bool cardioOnly}) _appliedAnswer(Ref ref) {
  final prefs = ref.watch(prefsProvider).value?.wellness;
  final answer = prefs?.planAnswers.on(ref.watch(wellnessTodayProvider));
  return (
    ease: dayEaseOf(
      answer,
      adjusts:
          prefs != null &&
          prefs.active &&
          prefs.scores &&
          prefs.readinessAdjusts,
    ),
    cardioOnly: answer?.cardioOnly ?? false,
  );
}

/// The load points of a cardio item still planned, eased on a `lighter`
/// day ([easedCardioLoad]), never above what the plan counts.
double Function(Upcoming) _cardioLoad(ReadinessEase ease) => (u) {
  final minutes = u.minutes ?? u.planned?.minutes ?? 0;
  final planned = plannedCardioLoad(minutes);
  if (ease != ReadinessEase.lighter) return planned;
  final eased = easedCardioLoad(u.planned?.cardio, minutes);
  return eased == null ? planned : math.min(eased, planned);
};

/// The load points of the block after lifting [u] plans, eased on a
/// `lighter` day; 0 without one.
double _blockLoad(Upcoming u, ReadinessEase ease) {
  final minutes = u.cardioAfter;
  if (minutes == null) return 0;
  return ease == ReadinessEase.lighter
      ? math.min(easedBlockLoad(minutes), plannedCardioLoad(minutes))
      : plannedCardioLoad(minutes);
}

({int week, String dayId})? _programDayOf(Upcoming u) {
  if (u.position case final p?) return (week: p.weekNumber, dayId: p.dayId);
  final strength = u.planned?.strength;
  final week = strength?.weekNumber, day = strength?.dayId;
  if (strength?.source != StrengthSource.program) return null;
  if (week == null || day == null) return null;
  return (week: week, dayId: day);
}

/// The workouts of today, open or done, imported ones left out: with one
/// the day's answer is locked (READINESS_PLAN.md §11.3). Read from the
/// workouts themselves: one just started has nothing logged yet, so the
/// training log does not list it.
final todayWorkoutIdsProvider = StreamProvider<Set<String>>((ref) async* {
  final workouts = ref.watch(workoutRepositoryProvider);
  final since = ref.watch(wellnessTodayProvider).at(0, 0);
  yield await workouts.ownWorkoutIdsSince(since);
  await for (final _ in workouts.changes()) {
    yield await workouts.ownWorkoutIdsSince(since);
  }
});
