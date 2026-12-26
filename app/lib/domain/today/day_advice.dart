import '../week_planner/planned_session.dart';
import '../wellness/workout_readiness.dart';
import 'proposal_day.dart';
import 'today_training.dart';

/// Why a suggestion is for the day it is for. The same reason reads the
/// same on every screen that shows the suggestion.
enum AdviceWhy {
  /// A workout is open: go back to it.
  inProgress,

  /// Nothing of this kind was trained today: today.
  nothingYet,

  /// Today's plan still has one of this kind: today.
  plannedToday,

  /// The week's cardio does not fit into the days left without today.
  weekNeedsToday,

  /// After lifting today: the block after lifting the lifter set is
  /// still to do.
  afterLifting,

  /// This kind is done today: the next day it is planned or needed.
  doneToday,

  /// Other training covered today and the plan asks for no more: the
  /// next day.
  trainedToday,
}

/// Whether lifting or cardio is still needed today, and if not, the day
/// it is for next; one result for every screen that suggests it.
class DayAdvice {
  const DayAdvice({
    required this.kind,
    required this.day,
    required this.why,
    this.planned,
    this.easyOnly = false,
    this.forReadiness = false,
    this.continueId,
  });

  /// [PlannedKind.strength] or [PlannedKind.cardio].
  final PlannedKind kind;

  /// The day the suggestion is for.
  final ProposalDay day;
  final AdviceWhy why;

  /// The plan's item on a later [day]; `null` without a plan.
  final PlannedSession? planned;

  /// Cardio today after a hard or long session, or on a day answered
  /// *Go lighter* for Readiness: easy options only.
  final bool easyOnly;

  /// [easyOnly] because of the day's Readiness answer alone
  /// (READINESS_PLAN.md §11.5), not after a session today.
  final bool forReadiness;

  /// The workout in progress, for [AdviceWhy.inProgress].
  final String? continueId;

  bool get inProgress => continueId != null;

  /// A suggestion for today is shown; otherwise today is covered and
  /// only what comes next is said.
  bool get forToday => !inProgress && day.isToday;
}

/// Lifting today: Continue while a workout is open; today while the plan
/// still has lifting today ([plannedToday], items not yet matched by a
/// workout) or nothing covered today; after lifting, or after a cardio
/// session that covers the day, the next lifting day of [upcoming] (the
/// plan's items after today) or tomorrow.
DayAdvice strengthAdvice(
  TodayTraining training, {
  int plannedToday = 0,
  List<PlannedSession> upcoming = const [],
}) {
  const kind = PlannedKind.strength;
  final today = ProposalDay.today(training.day);
  if (training.openWorkoutId case final id?) {
    return DayAdvice(
      kind: kind,
      day: today,
      why: AdviceWhy.inProgress,
      continueId: id,
    );
  }
  if (plannedToday > 0) {
    return DayAdvice(kind: kind, day: today, why: AdviceWhy.plannedToday);
  }
  final covered = training.cardioSessions.any(
    (c) => !c.withLifting && c.coversCardio,
  );
  if (!training.lifted && !covered) {
    return DayAdvice(kind: kind, day: today, why: AdviceWhy.nothingYet);
  }
  return _later(
    training,
    kind,
    upcoming,
    training.lifted ? AdviceWhy.doneToday : AdviceWhy.trainedToday,
  );
}

/// Cardio today: Continue while a cardio workout is open; today while the
/// plan still has cardio today ([plannedToday]), while no cardio was done
/// today ([DoneCardio.countsAsCardio]), after lifting while the block
/// after lifting is due ([afterLiftingDue]), or, after lifting only, when the [cardioLeft] sessions of the
/// week no longer fit into the days after today; otherwise the next cardio day of
/// [upcoming] or tomorrow. Today after a hard or long session is easy
/// only, and so is a day whose Readiness answer was applied as `lighter`
/// ([readiness], passed in by the providers that read the answer).
DayAdvice cardioAdvice(
  TodayTraining training, {
  int plannedToday = 0,
  List<PlannedSession> upcoming = const [],
  int cardioLeft = 0,
  bool afterLiftingDue = false,
  ReadinessEase readiness = ReadinessEase.none,
}) {
  const kind = PlannedKind.cardio;
  final today = ProposalDay.today(training.day);
  final (:easyOnly, :forReadiness) = easyOnlyOf(training, readiness);
  // Nothing tiring done yet: only Readiness can make the day easy.
  final lighter = readiness == ReadinessEase.lighter;
  if (training.openWorkoutId case final id? when training.openIsCardio) {
    return DayAdvice(
      kind: kind,
      day: today,
      why: AdviceWhy.inProgress,
      continueId: id,
    );
  }
  if (plannedToday > 0) {
    return DayAdvice(
      kind: kind,
      day: today,
      why: AdviceWhy.plannedToday,
      easyOnly: easyOnly,
      forReadiness: forReadiness,
    );
  }
  final covered = training.cardio.any((c) => c.countsAsCardio);
  if (!covered && !training.lifted) {
    return DayAdvice(
      kind: kind,
      day: today,
      why: AdviceWhy.nothingYet,
      easyOnly: lighter,
      forReadiness: lighter,
    );
  }
  if (!covered && afterLiftingDue) {
    return DayAdvice(
      kind: kind,
      day: today,
      why: AdviceWhy.afterLifting,
      easyOnly: lighter,
      forReadiness: lighter,
    );
  }
  // After lifting only: the week's cardio may need today. Never a second
  // cardio session for it: that one waits for the plan.
  final daysAfter = DateTime.daysPerWeek - training.day.weekday;
  if (!covered && cardioLeft > daysAfter) {
    return DayAdvice(
      kind: kind,
      day: today,
      why: AdviceWhy.weekNeedsToday,
      easyOnly: easyOnly,
      forReadiness: forReadiness,
    );
  }
  return _later(
    training,
    kind,
    upcoming,
    covered ? AdviceWhy.doneToday : AdviceWhy.trainedToday,
  );
}

/// Whether more cardio today is easy only: after a hard or long session
/// today, or on a day applied as `lighter` for Readiness; [forReadiness]
/// when Readiness alone is the reason.
({bool easyOnly, bool forReadiness}) easyOnlyOf(
  TodayTraining training,
  ReadinessEase readiness,
) {
  final tiring = training.cardioSessions.any((c) => c.isTiring);
  final lighter = readiness == ReadinessEase.lighter;
  return (easyOnly: tiring || lighter, forReadiness: lighter && !tiring);
}

/// The next day of [kind] in [upcoming] after today, else tomorrow.
DayAdvice _later(
  TodayTraining training,
  PlannedKind kind,
  List<PlannedSession> upcoming,
  AdviceWhy why,
) {
  final today = training.day;
  final next = [
    for (final s in upcoming)
      if (s.kind == kind &&
          !s.isSkipped &&
          s.workoutId == null &&
          s.day.isAfter(today))
        s,
  ]..sort((a, b) => a.day.compareTo(b.day));
  final planned = next.firstOrNull;
  return DayAdvice(
    kind: kind,
    day: planned == null
        ? ProposalDay.tomorrow(today)
        : ProposalDay(today: today, day: planned.day),
    why: why,
    planned: planned,
  );
}

/// What a [DayAdvice] was decided from, said under it in plain words.
class AdviceBasis {
  const AdviceBasis({
    this.trainedToday = false,
    this.fromHealth = false,
    this.healthOrigin,
    this.weekPlan = false,
    this.cardioGoal = false,
  });

  /// Something was trained today.
  final bool trainedToday;

  /// Some of it came from the health store (Apple Health, Health Connect).
  final bool fromHealth;

  /// The store it came from (`Workout.importedFrom`), when known.
  final String? healthOrigin;

  /// The lifter's planned week counted.
  final bool weekPlan;

  /// The weekly cardio goal counted.
  final bool cardioGoal;
}
