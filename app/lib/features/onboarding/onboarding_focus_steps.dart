import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/settings/app_focus.dart';
import '../../domain/settings/focus_switch.dart';
import '../../l10n/generated/app_localizations.dart';
import '../settings/focus/focus_cards.dart';
import 'onboarding_controller.dart';
import 'onboarding_widgets.dart';

/// O1: the mark, one line and *Get started*; nothing about workouts yet,
/// so a wellness lifter is not told on screen one that the app is not for
/// them (docs/APP_FOCUS.md 2.1).
class WelcomeStep extends ConsumerWidget {
  const WelcomeStep({required this.onSkip, super.key});

  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            children: [
              const SizedBox(height: 96),
              Center(
                child: Image.asset(
                  'assets/brand/mark.png',
                  width: 128,
                  height: 128,
                ),
              ),
              const SizedBox(height: 32),
              StepHeading(
                title: l10n.obWelcomeName,
                hint: l10n.obWelcomeLine,
                centered: true,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                key: const ValueKey('ob_begin'),
                onPressed: ref.read(onboardingControllerProvider.notifier).next,
                child: Text(l10n.obGetStarted),
              ),
              const SizedBox(height: 4),
              TextButton(
                key: const ValueKey('ob_skip_setup'),
                onPressed: onSkip,
                style: TextButton.styleFrom(foregroundColor: c.tx),
                child: Text(l10n.obSkipSetup),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// O2: Workouts, with the Wellness switch under it, or Wellness. Nothing
/// is picked at first; *Continue* keeps the choice (2.2).
class FocusStep extends ConsumerWidget {
  const FocusStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final choice = ref.watch(onboardingControllerProvider).choice;
    final controller = ref.read(onboardingControllerProvider.notifier);
    // The switch under Workouts keeps its state while Wellness is picked.
    final wellness = choice?.wellness ?? false;
    void pick(AppFocus focus, {bool? on}) =>
        controller.pick(FocusChoice(focus, wellness: on ?? wellness));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            children: [
              StepHeading(title: l10n.obFocusTitle),
              const SizedBox(height: 20),
              WorkoutsFocusCard(
                selected: choice?.focus == AppFocus.workouts,
                wellness: wellness,
                onTap: () => pick(AppFocus.workouts),
                onWellness: (on) => pick(AppFocus.workouts, on: on),
              ),
              const SizedBox(height: 12),
              WellnessFocusCard(
                selected: choice?.focus == AppFocus.wellness,
                onTap: () => pick(AppFocus.wellness),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.obFocusNote,
                textAlign: TextAlign.center,
                style: AppText.caption.copyWith(color: c.mu),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            key: const ValueKey('ob_focus_continue'),
            onPressed: choice == null ? null : controller.chooseFocus,
            child: Text(l10n.obContinue),
          ),
        ),
      ],
    );
  }
}
