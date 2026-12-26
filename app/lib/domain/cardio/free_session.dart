import '../model/planned_set.dart';
import 'cardio_modality.dart';
import 'cardio_segment.dart';
import 'cardio_session.dart';
import 'session_goal.dart';

/// The effort a free session is planned at: easy, so it reads as an easy
/// session in the stats until the lifter says how it felt.
const freeSessionEffort = 4;

/// A session the lifter starts on [modality] of their own choice rather
/// than the suggestion: one steady segment carrying [goal], whose time or
/// distance is the goal's (neither for no goal).
CardioSession freeCardioSession(CardioModality modality, SessionGoal goal) {
  final allowed = allowsGoal(modality, goal.kind)
      ? goal
      : const SessionGoal.open();
  return CardioSession(
    type: CardioSessionType.easy,
    modality: modality,
    segments: [
      CardioSegment(
        seconds: allowed.seconds,
        meters: allowed.meters,
        target: CardioTarget(
          kind: SegmentKind.steady,
          effort: freeSessionEffort,
          goal: allowed,
        ),
      ),
    ],
  );
}

/// The goal of a cardio exercise planned as [sets] when it is a free
/// session: a single set whose target carries a goal. `null` otherwise.
SessionGoal? freeGoalOf(List<PlannedSet> sets) =>
    sets.length == 1 ? sets.single.cardio?.goal : null;

/// The goal the lifter last started each activity with, stored as one
/// JSON object (`{"run": {"kind": "time", "value": 1800}}`) under [key].
class LastSessionGoals {
  const LastSessionGoals([this.goals = const {}]);

  factory LastSessionGoals.fromJson(Object? json) {
    if (json is! Map) return const LastSessionGoals();
    return LastSessionGoals({
      for (final MapEntry(:key, :value) in json.entries)
        ?CardioModality.ofId(key as String?): ?SessionGoal.fromJson(value),
    });
  }

  /// The settings key.
  static const key = 'cardioGoals';

  final Map<CardioModality, SessionGoal> goals;

  /// The goal to offer first for [modality]: the last one it was started
  /// with, when it still fits; else no goal.
  SessionGoal of(CardioModality modality) {
    final goal = goals[modality];
    return goal != null && allowsGoal(modality, goal.kind)
        ? goal
        : const SessionGoal.open();
  }

  LastSessionGoals withGoal(CardioModality modality, SessionGoal goal) =>
      LastSessionGoals({...goals, modality: goal});

  Map<String, Object?> toJson() => {
    for (final MapEntry(:key, :value) in goals.entries) key.id: value.toJson(),
  };
}
