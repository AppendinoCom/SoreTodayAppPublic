import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/onboarding_providers.dart';
import '../../domain/onboarding/onboarding_profile.dart';
import '../../l10n/generated/app_localizations.dart';
import 'onboarding_controller.dart';
import 'onboarding_widgets.dart';

/// The main goal, one tap.
class GoalStep extends ConsumerWidget {
  const GoalStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final chosen = ref.watch(onboardingProfileProvider).value?.goal;
    final options = [
      (
        TrainingGoal.loseFat,
        Icons.local_fire_department_rounded,
        l10n.obGoalLoseFat,
        l10n.obGoalLoseFatHint,
      ),
      (
        TrainingGoal.generalFitness,
        Icons.favorite_rounded,
        l10n.obGoalGeneral,
        l10n.obGoalGeneralHint,
      ),
      (
        TrainingGoal.buildMuscle,
        Icons.fitness_center_rounded,
        l10n.obGoalMuscle,
        l10n.obGoalMuscleHint,
      ),
      (
        TrainingGoal.getStronger,
        Icons.bolt_rounded,
        l10n.obGoalStrength,
        l10n.obGoalStrengthHint,
      ),
    ];
    return ChoiceList(
      title: l10n.obGoalTitle,
      hint: l10n.obGoalHint,
      children: [
        for (final (goal, icon, label, hint) in options)
          ChoiceCard(
            key: ValueKey('ob_goal_${goal.name}'),
            icon: icon,
            label: label,
            hint: hint,
            isSelected: goal == chosen,
            onTap: () => ref.read(onboardingControllerProvider.notifier).answer(
              {OnboardingProfile.keyGoal: goal.name},
            ),
          ),
      ],
    );
  }
}

/// How long the lifter has trained, one tap.
class ExperienceStep extends ConsumerWidget {
  const ExperienceStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final chosen = ref.watch(onboardingProfileProvider).value?.experience;
    final options = [
      (
        ExperienceLevel.beginner,
        Icons.spa_rounded,
        l10n.obExpBeginner,
        l10n.obExpBeginnerHint,
      ),
      (
        ExperienceLevel.intermediate,
        Icons.directions_run_rounded,
        l10n.obExpIntermediate,
        l10n.obExpIntermediateHint,
      ),
      (
        ExperienceLevel.advanced,
        Icons.workspace_premium_rounded,
        l10n.obExpAdvanced,
        l10n.obExpAdvancedHint,
      ),
    ];
    return ChoiceList(
      title: l10n.obExpTitle,
      hint: l10n.obExpHint,
      children: [
        for (final (level, icon, label, hint) in options)
          ChoiceCard(
            key: ValueKey('ob_exp_${level.name}'),
            icon: icon,
            label: label,
            hint: hint,
            isSelected: level == chosen,
            onTap: () => ref.read(onboardingControllerProvider.notifier).answer(
              {OnboardingProfile.keyExperience: level.name},
            ),
          ),
      ],
    );
  }
}

/// Training days a week, one tap.
class DaysStep extends ConsumerWidget {
  const DaysStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final chosen = ref.watch(onboardingProfileProvider).value?.daysPerWeek;
    final options = [
      (2, l10n.obDays2Hint),
      (3, l10n.obDays3Hint),
      (4, l10n.obDays4Hint),
      (5, l10n.obDays5Hint),
      (6, l10n.obDays6Hint),
    ];
    return ChoiceList(
      title: l10n.obDaysTitle,
      hint: l10n.obDaysHint,
      children: [
        for (final (days, hint) in options)
          ChoiceCard(
            key: ValueKey('ob_days_$days'),
            label: l10n.obDaysCount(days),
            hint: hint,
            isSelected: days == chosen,
            trailing: days == chosen
                ? Icon(Icons.check_circle_rounded, color: c.ac)
                : _DayDots(days),
            onTap: () => ref.read(onboardingControllerProvider.notifier).answer(
              {OnboardingProfile.keyDaysPerWeek: days},
            ),
          ),
      ],
    );
  }
}

/// A week of seven dots, [days] of them filled.
class _DayDots extends StatelessWidget {
  const _DayDots(this.days);

  final int days;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 7; i++)
            Container(
              width: 7,
              height: 7,
              margin: const EdgeInsets.only(left: 3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < days ? c.ac : c.bd,
              ),
            ),
        ],
      ),
    );
  }
}

/// Where the lifter trains; the answer sets up their first gym.
class PlaceStep extends ConsumerWidget {
  const PlaceStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final chosen = ref.watch(onboardingControllerProvider).place;
    final options = [
      (
        TrainingPlace.commercialGym,
        Icons.apartment_rounded,
        l10n.obPlaceCommercial,
        l10n.obPlaceCommercialHint,
        l10n.obGymNameCommercial,
      ),
      (
        TrainingPlace.homeGym,
        Icons.home_rounded,
        l10n.obPlaceHome,
        l10n.obPlaceHomeHint,
        l10n.obGymNameHome,
      ),
      (
        TrainingPlace.hotel,
        Icons.luggage_rounded,
        l10n.obPlaceHotel,
        l10n.obPlaceHotelHint,
        l10n.obGymNameHotel,
      ),
      (
        TrainingPlace.bodyweight,
        Icons.accessibility_new_rounded,
        l10n.obPlaceBodyweight,
        l10n.obPlaceBodyweightHint,
        l10n.obGymNameBodyweight,
      ),
    ];
    return ChoiceList(
      title: l10n.obPlaceTitle,
      hint: l10n.obPlaceHint,
      footer: Text(
        l10n.obPlaceFooter,
        style: AppText.caption.copyWith(color: c.mu),
      ),
      children: [
        for (final (place, icon, label, hint, gymName) in options)
          ChoiceCard(
            key: ValueKey('ob_place_${place.name}'),
            icon: icon,
            label: label,
            hint: hint,
            isSelected: place == chosen,
            onTap: () => ref
                .read(onboardingControllerProvider.notifier)
                .choosePlace(place, gymName),
          ),
      ],
    );
  }
}
