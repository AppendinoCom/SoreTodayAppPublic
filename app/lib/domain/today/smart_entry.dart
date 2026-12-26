import '../week_planner/planned_session.dart';
import 'day_advice.dart';
import 'proposal_day.dart';
import 'today_training.dart';

export 'day_advice.dart';

/// What the Smart workout opens with, by [advice]: whether lifting is
/// still needed today.
sealed class SmartEntry {
  const SmartEntry(this.advice);

  final DayAdvice advice;

  ProposalDay get day => advice.day;
}

/// A workout is in progress: go back to it, no new proposal.
class SmartContinue extends SmartEntry {
  const SmartContinue(this.workoutId, super.advice);

  final String workoutId;
}

/// Lifting is still needed today: a workout for today, which counts what
/// cardio was done ([TodayTraining.cardio]).
class SmartForToday extends SmartEntry {
  const SmartForToday(super.advice);
}

/// Today is covered: what was done, and the next lifting day ([day], the
/// plan's [planned] item or tomorrow). No workout is proposed unless the
/// lifter asks to see it or to train again today.
class SmartForLater extends SmartEntry {
  const SmartForLater(super.advice);

  /// The plan's lifting item on [day]; `null` without a plan.
  PlannedSession? get planned => advice.planned;
}

/// What the Smart workout opens with; see [strengthAdvice].
SmartEntry smartEntry(
  TodayTraining training, {
  int plannedToday = 0,
  List<PlannedSession> upcoming = const [],
}) {
  final advice = strengthAdvice(
    training,
    plannedToday: plannedToday,
    upcoming: upcoming,
  );
  if (advice.continueId case final id?) return SmartContinue(id, advice);
  return advice.forToday ? SmartForToday(advice) : SmartForLater(advice);
}
