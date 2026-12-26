import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/gym_providers.dart';
import '../../data/health/health_providers.dart';
import '../../data/onboarding_providers.dart';
import '../../data/prefs_provider.dart';
import '../../domain/gym/gym.dart';
import '../../domain/health/health_store.dart';
import '../../domain/onboarding/onboarding_flow.dart';
import '../../domain/onboarding/onboarding_profile.dart';
import '../../domain/onboarding/onboarding_wellness.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/settings/focus_switch.dart';
import '../wellness/wellness.dart' show guideActionsProvider;

/// Where the lifter is in the first start and what they picked on the way
/// that is not an answer to keep.
class OnboardingState {
  const OnboardingState(this.flow, {this.place, this.gymId, this.choice});

  final OnboardingFlow flow;

  /// Where they train, once picked in this run of the first start.
  final TrainingPlace? place;

  /// The gym this run of the first start made, to change rather than add
  /// to when the lifter picks another place.
  final String? gymId;

  /// The card picked on the focus question (O2); none until one is
  /// tapped, so the choice is a real one.
  final FocusChoice? choice;

  OnboardingStep get step => flow.step;

  OnboardingState copyWith({
    OnboardingFlow? flow,
    TrainingPlace? place,
    String? gymId,
    FocusChoice? choice,
  }) => OnboardingState(
    flow ?? this.flow,
    place: place ?? this.place,
    gymId: gymId ?? this.gymId,
    choice: choice ?? this.choice,
  );
}

/// The equipment a gym starts with for each place to train.
GymPreset presetFor(TrainingPlace place) => switch (place) {
  TrainingPlace.commercialGym => GymPreset.commercial,
  TrainingPlace.homeGym => GymPreset.home,
  TrainingPlace.hotel => GymPreset.hotel,
  TrainingPlace.bodyweight => GymPreset.bodyweight,
};

final onboardingControllerProvider =
    NotifierProvider.autoDispose<OnboardingController, OnboardingState>(
      OnboardingController.new,
    );

/// Moves through the first start, saving each answer as it is given and
/// the step the lifter is on, so a first start left half-way opens there
/// again. Read once the settings and the health store's availability are
/// loaded: the path follows from them.
class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() {
    final profile = ref.read(onboardingProfileProvider).value;
    final prefs = ref.read(prefsProvider).value ?? const AppPrefs();
    final available =
        ref.read(healthAvailabilityProvider).value ==
        HealthAvailability.available;
    final flow = OnboardingFlow.resume(
      profile?.resumeStep,
      outcome: focusOutcome(
        focus: prefs.focus,
        wellnessEnabled: prefs.wellness.enabled,
      ),
      canConnect: available,
    );
    // Back on the question after answering it shows the answer.
    final answered =
        flow.steps.indexOf(flow.step) >
        flow.steps.indexOf(OnboardingStep.focus);
    return OnboardingState(
      flow,
      choice: answered
          ? FocusChoice.current(
              focus: prefs.focus,
              wellnessEnabled: prefs.wellness.enabled,
            )
          : null,
    );
  }

  OnboardingProfileController get _profile =>
      ref.read(onboardingProfileProvider.notifier);

  PrefsController get _prefs => ref.read(prefsProvider.notifier);

  Future<void> next() => _go(state.flow.next());

  Future<void> back() => _go(state.flow.back());

  /// Skips the step in front: the check-in takes its default, anything
  /// else is left unanswered.
  Future<void> skip() => switch (state.step) {
    OnboardingStep.checkIn => checkIn(on: checkInDefault),
    _ => next(),
  };

  /// Shows the app in [language] at once; it stays on the question until
  /// *Continue*.
  Future<void> chooseLanguage(AppLanguage language) =>
      _prefs.set(AppPrefs.keyLanguage, language.code);

  /// Keeps [changes] (by `OnboardingProfile.key…`) and moves on.
  Future<void> answer(Map<String, Object?> changes) async {
    await _profile.setAll(changes);
    await next();
  }

  /// Picks a card on the focus question; the steps after it, and the
  /// progress bar, follow at once. Nothing is kept until *Continue*.
  void pick(FocusChoice choice) => state = state.copyWith(
    choice: choice,
    flow: state.flow.withOutcome(
      focusOutcome(focus: choice.focus, wellnessEnabled: choice.wellness),
    ),
  );

  /// *Continue* on the focus question: keeps the choice, as the focus
  /// sheet in Profile would, and marks the Wellness guide seen.
  Future<void> chooseFocus() async {
    final choice = state.choice;
    if (choice == null) return;
    final prefs = await ref.read(prefsProvider.future);
    final from = FocusChoice(prefs.focus, wellness: prefs.wellness.enabled);
    await _prefs.setAll(focusAnswerWrites(choice));
    if (focusSwitchTurnsWellnessOn(from, choice)) {
      unawaited(ref.read(wellnessSyncProvider).refresh());
    }
    await next();
  }

  /// Connects the health store: reads only in Wellness focus (decision
  /// 7). `true` when connected; moves on either way.
  Future<bool> connect() async {
    final connected = await ref.read(guideActionsProvider).connect();
    await next();
    return connected;
  }

  /// Whether the check-in is on unless the lifter says otherwise.
  bool get checkInDefault => checkInOnByDefault(
    outcome: state.flow.outcome,
    connected: ref.read(healthEnabledProvider).value ?? false,
  );

  /// The morning check-in on or off, then on.
  Future<void> checkIn({required bool on}) async {
    await _prefs.set(WellnessPrefs.keyDailyCheckIn, on);
    await next();
  }

  /// Keeps the sleep goal and moves on.
  Future<void> sleepGoal(int minutes) async {
    await _prefs.set(WellnessPrefs.keySleepGoalMinutes, minutes);
    await next();
  }

  /// Sets up the lifter's gym for [place] under [name] and makes it the
  /// one they train at, then moves on. Picking again changes that gym.
  Future<void> choosePlace(TrainingPlace place, String name) async {
    final gyms = ref.read(gymsProvider.notifier);
    final equipment = presetFor(place).equipment;
    final made = state.gymId;
    final gym = made == null
        ? gyms.draft(name: name, equipment: equipment)
        : Gym(id: made, name: name, equipment: equipment);
    await gyms.save(gym);
    await gyms.setActive(gym.id);
    state = state.copyWith(place: place, gymId: gym.id);
    await next();
  }

  /// The first start is over; Today takes it from here.
  Future<void> finish() => _profile.complete();

  Future<void> _go(OnboardingFlow flow) async {
    if (flow.step == state.step) return;
    state = state.copyWith(flow: flow);
    await _profile.setAll({OnboardingProfile.keyStep: flow.step.name});
  }
}
