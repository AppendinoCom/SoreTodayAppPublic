import '../week_planner/planned_session.dart';
import '../wellness/workout_readiness.dart';
import 'day_advice.dart';
import 'proposal_day.dart';
import 'today_training.dart';

export 'day_advice.dart';

/// What the Cardio screen opens with, by [advice]: whether cardio is
/// still needed today.
sealed class CardioTodayEntry {
  const CardioTodayEntry(this.advice);

  final DayAdvice advice;

  ProposalDay get day => advice.day;
}

/// A cardio workout is in progress: go back to it.
class CardioContinue extends CardioTodayEntry {
  const CardioContinue(this.workoutId, super.advice);

  final String workoutId;
}

/// Cardio is still needed today: today's suggestion, easy only after a
/// hard or long session ([DayAdvice.easyOnly]).
class CardioForToday extends CardioTodayEntry {
  const CardioForToday(super.advice);
}

/// Today is covered: what was done, and the next cardio day ([day], the
/// plan's [planned] item or tomorrow). More today stays a quiet choice,
/// easy only after a hard or long session ([easyOnly]).
class CardioForLater extends CardioTodayEntry {
  const CardioForLater(
    super.advice, {
    required this.easyOnly,
    this.forReadiness = false,
  });

  final bool easyOnly;

  /// [easyOnly] because of the day's Readiness answer alone.
  final bool forReadiness;

  /// The plan's cardio item on [day]; `null` without a plan.
  PlannedSession? get planned => advice.planned;
}

/// What the Cardio screen opens with; see [cardioAdvice].
CardioTodayEntry cardioTodayEntry(
  TodayTraining training, {
  int plannedToday = 0,
  List<PlannedSession> upcoming = const [],
  int cardioLeft = 0,
  bool afterLiftingDue = false,
  ReadinessEase readiness = ReadinessEase.none,
}) {
  final advice = cardioAdvice(
    training,
    plannedToday: plannedToday,
    upcoming: upcoming,
    cardioLeft: cardioLeft,
    afterLiftingDue: afterLiftingDue,
    readiness: readiness,
  );
  if (advice.continueId case final id?) return CardioContinue(id, advice);
  if (advice.forToday) return CardioForToday(advice);
  final easy = easyOnlyOf(training, readiness);
  return CardioForLater(
    advice,
    easyOnly: easy.easyOnly,
    forReadiness: easy.forReadiness,
  );
}
