import '../settings/focus_switch.dart';

export '../settings/focus_switch.dart' show FocusOutcome;

/// The screens of the first start (docs/APP_FOCUS.md 2.3). Which of them
/// a lifter sees, and in what order, depends on the answer to [focus]:
/// see [onboardingSteps]. Stored by name as the step to resume at.
enum OnboardingStep {
  /// The language of the app, the phone's picked at first.
  language,

  /// O1, neutral: the mark, one line, *Get started*.
  welcome,

  /// O2: Workouts (with the Wellness switch) or Wellness.
  focus,
  goal,
  experience,
  days,
  place,

  /// O4: connect Apple Health or Health Connect.
  connect,

  /// O5: the morning check-in.
  checkIn,

  /// O6: the sleep goal, Wellness only.
  sleepGoal,
  history,

  /// Where the lifter's data lives: this phone, the Sore Today server or
  /// another server (ADR 0003). The last question, before the page that
  /// only opens the app.
  server,
  start,

  /// O7: what fills in, and when; Wellness only.
  ready,
}

/// The steps of the first start for [outcome], in order (2.3). The
/// connect step is left out where the phone has no health store
/// ([canConnect] off), as the Wellness guide does.
List<OnboardingStep> onboardingSteps(
  FocusOutcome outcome, {
  bool canConnect = true,
}) => [
  OnboardingStep.language,
  OnboardingStep.welcome,
  OnboardingStep.focus,
  if (outcome != FocusOutcome.wellness) ...const [
    OnboardingStep.goal,
    OnboardingStep.experience,
    OnboardingStep.days,
    OnboardingStep.place,
  ],
  if (outcome != FocusOutcome.workouts) ...[
    if (canConnect) OnboardingStep.connect,
    OnboardingStep.checkIn,
  ],
  if (outcome == FocusOutcome.wellness) ...const [
    OnboardingStep.sleepGoal,
    OnboardingStep.server,
    OnboardingStep.ready,
  ] else ...const [
    OnboardingStep.history,
    OnboardingStep.server,
    OnboardingStep.start,
  ],
];

/// Where the lifter is in the first start, on the path their focus gives.
class OnboardingFlow {
  const OnboardingFlow(
    this.step, {
    this.outcome = FocusOutcome.workouts,
    this.canConnect = true,
  });

  /// Opens where the lifter left off on the path of [outcome], or at the
  /// language question when [stepName] names no step of that path (1.2): a
  /// step of an older version, or one the path does not have.
  factory OnboardingFlow.resume(
    String? stepName, {
    FocusOutcome outcome = FocusOutcome.workouts,
    bool canConnect = true,
  }) {
    final steps = onboardingSteps(outcome, canConnect: canConnect);
    final step = steps.where((step) => step.name == stepName).firstOrNull;
    return OnboardingFlow(
      step ?? OnboardingStep.language,
      outcome: outcome,
      canConnect: canConnect,
    );
  }

  final OnboardingStep step;

  /// The path: what the focus question was answered with, or is picked on
  /// it right now.
  final FocusOutcome outcome;

  /// Whether the phone has a health store to connect.
  final bool canConnect;

  List<OnboardingStep> get steps =>
      onboardingSteps(outcome, canConnect: canConnect);

  int get _index => steps.indexOf(step);

  bool get isFirst => _index <= 0;
  bool get isLast => _index == steps.length - 1;

  /// Whether this is one of the two opening screens, the language and the
  /// welcome, which have no progress bar.
  bool get isOpening => _index <= _welcomeIndex;

  int get _welcomeIndex => steps.indexOf(OnboardingStep.welcome);

  /// The steps after the welcome, counted from 1, for the progress bar;
  /// the welcome itself is 0.
  int get position => _index - _welcomeIndex;

  /// How many steps follow the welcome on this path.
  int get questionCount => steps.length - 1 - _welcomeIndex;

  /// The next step; the last one stays where it is.
  OnboardingFlow next() => isLast ? this : _at(steps[_index + 1]);

  /// The step before; the first one stays where it is.
  OnboardingFlow back() => isFirst ? this : _at(steps[_index - 1]);

  /// The same step on the path of [outcome]: the focus question changes
  /// the steps that follow it, and the progress bar with them.
  OnboardingFlow withOutcome(FocusOutcome outcome) =>
      OnboardingFlow(step, outcome: outcome, canConnect: canConnect);

  OnboardingFlow _at(OnboardingStep step) =>
      OnboardingFlow(step, outcome: outcome, canConnect: canConnect);
}
