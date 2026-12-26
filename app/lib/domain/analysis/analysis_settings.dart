import '../profile/training_profile.dart';
import 'finding.dart';
import 'plan_standards.dart';

/// Who the plan is graded for: the goal and level of the training
/// profile and, where the lifter gave it, their time for a session.
class AnalysisSettings {
  const AnalysisSettings({
    this.goal = TrainingGoal.buildMuscle,
    this.level = ExperienceLevel.intermediate,
    this.sessionMinutes,
    this.tracksEffort = true,
  });

  /// From [profile]; its session length only when the lifter set one
  /// ([knowsTime]), as the default would grade time against a guess.
  factory AnalysisSettings.of(
    TrainingProfile profile, {
    required bool knowsTime,
    bool tracksEffort = true,
  }) => AnalysisSettings(
    goal: profile.goal,
    level: profile.level,
    sessionMinutes: knowsTime ? profile.sessionMinutes : null,
    tracksEffort: tracksEffort,
  );

  final TrainingGoal goal;
  final ExperienceLevel level;

  /// Minutes a session may take; `null` when not known.
  final int? sessionMinutes;

  /// Whether the lifter tracks effort (`AppPrefs.trackEffort`); a plan
  /// may decide otherwise for itself. Where effort is not tracked, a plan
  /// without effort targets is just as meant.
  final bool tracksEffort;

  PlanStandard get standard => standardFor(goal, level);

  /// [status] as a check may give it: a strength goal grades muscle work
  /// below its main lifts, so that never holds its plan back.
  CheckStatus capForGoal(CheckStatus status) =>
      standard.gradesKeyLifts && status == CheckStatus.holdingBack
      ? CheckStatus.worthALook
      : status;
}

/// One finding that says [kind] found nothing to change.
Finding allOnTarget(CheckKind kind, {double value = 0, Band? target}) =>
    Finding(
      kind: kind,
      status: CheckStatus.onTarget,
      value: value,
      target: target,
    );

/// [findings], or the one that says all is well when there are none.
List<Finding> orOnTarget(
  CheckKind kind,
  List<Finding> findings, {
  double value = 0,
  Band? target,
}) => findings.isEmpty
    ? [allOnTarget(kind, value: value, target: target)]
    : findings;

/// Whole sets, at least one.
int wholeSets(double sets) => sets.ceil() < 1 ? 1 : sets.ceil();
