import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../data/onboarding_providers.dart';
import '../../data/workout_starter.dart';
import '../../domain/onboarding/onboarding_profile.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/rest_alerts_prompt.dart';
import 'history_sources.dart';
import 'onboarding_controller.dart';
import 'onboarding_widgets.dart';

/// "Bring your history": an app to import from, or a fresh start.
class HistoryStep extends ConsumerWidget {
  const HistoryStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(onboardingControllerProvider.notifier);
    return ChoiceList(
      title: l10n.obHistoryTitle,
      hint: l10n.obHistoryHint,
      children: [
        HistorySources(
          onFresh: () => controller.answer({
            OnboardingProfile.keyHistory: HistorySource.fresh.name,
          }),
          doneAction: FilledButton(
            key: const ValueKey('ob_continue'),
            onPressed: controller.next,
            child: Text(l10n.obContinue),
          ),
        ),
      ],
    );
  }
}

/// How the lifter wants to begin: a program, a Smart workout made each
/// day, a routine of their own, or a workout right now. Each ends the
/// first start and is kept ([StartChoice]).
class StartStep extends ConsumerWidget {
  const StartStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ChoiceList(
      title: l10n.obStartTitle,
      hint: l10n.obStartHint,
      children: [
        ChoiceCard(
          key: const ValueKey('ob_start_program'),
          icon: Icons.event_note_rounded,
          label: l10n.obStartProgram,
          hint: l10n.obStartProgramHint,
          onTap: () => _finish(context, ref, StartChoice.program, (router) {
            // The ready-made programs and templates.
            router.go(templatesRoute);
          }),
        ),
        // After the program: the app decides here too, a day at a time.
        ChoiceCard(
          key: const ValueKey('ob_start_smart'),
          icon: Icons.auto_awesome_rounded,
          label: l10n.obStartSmart,
          hint: l10n.obStartSmartHint,
          onTap: () => _finish(context, ref, StartChoice.smart, (router) {
            // Today's Smart workout, to look over and start.
            router
              ..go(todayRoute)
              ..push(generateRoute);
          }),
        ),
        ChoiceCard(
          key: const ValueKey('ob_start_routine'),
          icon: Icons.playlist_add_rounded,
          label: l10n.obStartRoutine,
          hint: l10n.obStartRoutineHint,
          onTap: () => _finish(context, ref, StartChoice.routine, (router) {
            router
              ..go(todayRoute)
              ..push(routineEditorRoute());
          }),
        ),
        ChoiceCard(
          key: const ValueKey('ob_start_workout'),
          icon: Icons.play_arrow_rounded,
          label: l10n.obStartWorkout,
          hint: l10n.obStartWorkoutHint,
          onTap: () async {
            final id = await ref.read(workoutStarterProvider).start();
            if (!context.mounted) return;
            await _finish(context, ref, StartChoice.workout, (router) {
              router
                ..go(todayRoute)
                ..push(workoutRoute(id));
            });
          },
        ),
      ],
    );
  }

  /// Keeps [choice], ends the first start and goes on with [then].
  Future<void> _finish(
    BuildContext context,
    WidgetRef ref,
    StartChoice choice,
    void Function(GoRouter router) then,
  ) async {
    final router = GoRouter.of(context);
    // The calm moment to offer rest alerts, before the first workout.
    await offerRestAlerts(context, ref);
    final profile = ref.read(onboardingProfileProvider.notifier);
    await profile.setAll({OnboardingProfile.keyStart: choice.name});
    await profile.complete();
    then(router);
  }
}
