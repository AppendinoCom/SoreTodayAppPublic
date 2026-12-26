import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../domain/onboarding/onboarding_flow.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../data/health/health_providers.dart';
import '../../data/prefs_provider.dart';
import 'onboarding_controller.dart';
import 'onboarding_finish.dart';
import 'onboarding_focus_steps.dart';
import 'onboarding_language_step.dart';
import 'onboarding_ready_step.dart';
import 'onboarding_server_step.dart';
import 'onboarding_steps.dart';
import 'onboarding_wellness_steps.dart';
import '../common/glass/glass.dart';

/// The first start: the language, a neutral welcome, the focus question,
/// then the steps its answer gives (docs/APP_FOCUS.md 2.3): the training
/// questions, the health store and the check-in, the sleep goal, the lifter's history
/// and how they want to begin. Every step but the focus question can be
/// skipped, and the whole of it too; it ends on Today.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The path follows from the settings and from whether the phone has a
    // health store: the steps wait for both.
    final prefs = ref.watch(prefsProvider);
    final health = ref.watch(healthAvailabilityProvider);
    final loading =
        (!prefs.hasValue && !prefs.hasError) ||
        (!health.hasValue && !health.hasError);
    return PageScaffold(
      body: SafeArea(child: loading ? const SizedBox.expand() : const _Steps()),
    );
  }
}

class _Steps extends ConsumerWidget {
  const _Steps();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final flow = state.flow;
    Future<void> skipAll() async {
      final router = GoRouter.of(context);
      await controller.finish();
      router.go(todayRoute);
    }

    return PopScope(
      // Android's back steps back through the questions.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || flow.isFirst) return;
        controller.back();
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: KeyedSubtree(
          key: ValueKey(flow.step),
          child: flow.isOpening
              ? _opening(flow.step, skipAll)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _TopBar(
                      flow: flow,
                      onBack: controller.back,
                      onSkip: switch (flow.step) {
                        // Real choices, and the page that only closes.
                        OnboardingStep.focus ||
                        OnboardingStep.server ||
                        OnboardingStep.ready => null,
                        _ when flow.isLast => skipAll,
                        _ => controller.skip,
                      },
                    ),
                    Expanded(child: _body(flow.step)),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _opening(OnboardingStep step, VoidCallback skipAll) =>
      step == OnboardingStep.language
      ? const LanguageStep()
      : WelcomeStep(onSkip: skipAll);

  Widget _body(OnboardingStep step) => switch (step) {
    OnboardingStep.language ||
    OnboardingStep.welcome => const SizedBox.shrink(),
    OnboardingStep.focus => const FocusStep(),
    OnboardingStep.goal => const GoalStep(),
    OnboardingStep.experience => const ExperienceStep(),
    OnboardingStep.days => const DaysStep(),
    OnboardingStep.place => const PlaceStep(),
    OnboardingStep.connect => const ConnectStep(),
    OnboardingStep.checkIn => const CheckInStep(),
    OnboardingStep.sleepGoal => const SleepGoalStep(),
    OnboardingStep.history => const HistoryStep(),
    OnboardingStep.server => const ServerStep(),
    OnboardingStep.start => const StartStep(),
    OnboardingStep.ready => const ReadyStep(),
  };
}

/// Back, how far along, and Skip.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.flow,
    required this.onBack,
    required this.onSkip,
  });

  final OnboardingFlow flow;
  final VoidCallback onBack;

  /// None on a step that cannot be skipped; the place stays.
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final total = flow.questionCount;
    final onSkip = this.onSkip;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 8, 8),
      child: Row(
        children: [
          IconButton(
            key: const ValueKey('ob_back'),
            tooltip: l10n.obBack,
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Semantics(
              label: l10n.obProgress(flow.position, total),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.pill),
                child: LinearProgressIndicator(
                  value: flow.position / total,
                  minHeight: 6,
                  color: c.ac,
                  backgroundColor: c.bd,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Kept in place where there is no Skip, so the bar does not move.
          Opacity(
            opacity: onSkip == null ? 0 : 1,
            child: TextButton(
              key: onSkip == null ? null : const ValueKey('ob_skip'),
              onPressed: onSkip,
              child: Text(l10n.obSkip),
            ),
          ),
        ],
      ),
    );
  }
}
