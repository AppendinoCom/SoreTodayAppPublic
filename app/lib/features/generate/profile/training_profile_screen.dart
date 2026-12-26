import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../data/training_profile_providers.dart';
import '../../../domain/profile/exercise_preference.dart';
import '../../../domain/profile/training_profile.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/option_sheet.dart';
import '../../common/stats/stats_widgets.dart';
import '../generate_controller.dart';
import '../../common/choices/choice_group.dart';
import '../../common/choices/stepper_row.dart';
import '../../common/choices/value_row.dart';
import '../smart_labels.dart';
import '../../common/glass/glass.dart';

/// The lifter's goal, experience, week and taste, and the exercises they
/// marked: what the Smart workout is made for. Every change is saved at
/// once.
class TrainingProfileScreen extends ConsumerWidget {
  const TrainingProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final setup = ref.watch(trainingSetupProvider).value;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.profileTitle)),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => setup == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  4,
                  20,
                  32,
                ).underBars(context),
                children: [
                  _ProfileCard(
                    profile: setup.ownProfile,
                    tracksEffort: setup.tracksEffort,
                  ),
                  const SizedBox(height: 22),
                  _PreferencesCard(preferences: setup.preferences),
                ],
              ),
      ),
    );
  }
}

class _ProfileCard extends ConsumerWidget {
  const _ProfileCard({required this.profile, required this.tracksEffort});

  final TrainingProfile profile;

  /// Whether effort is tracked at all; when not, plans get no effort
  /// targets and there is nothing to choose here.
  final bool tracksEffort;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    void save(TrainingProfile next) =>
        ref.read(trainingSetupProvider.notifier).saveProfile(next);
    Future<void> pick<T>(
      String title,
      List<T> values,
      T selected,
      String Function(T value) labelOf,
      TrainingProfile Function(T value) apply,
    ) async {
      final picked = await pickOne<T>(
        context,
        title: title,
        selected: selected,
        options: [for (final v in values) SheetOption(v, labelOf(v))],
      );
      if (picked != null && picked != selected) save(apply(picked));
    }

    return ChoiceGroup(
      children: [
        ValueRow(
          key: const Key('profile_goal'),
          label: l10n.profileGoal,
          value: goalLabel(l10n, profile.goal),
          onTap: () => pick(
            l10n.profileGoal,
            TrainingGoal.values,
            profile.goal,
            (goal) => goalLabel(l10n, goal),
            (goal) => profile.copyWith(goal: goal),
          ),
        ),
        ValueRow(
          key: const Key('profile_level'),
          label: l10n.profileLevel,
          value: levelLabel(l10n, profile.level),
          onTap: () => pick(
            l10n.profileLevel,
            ExperienceLevel.values,
            profile.level,
            (level) => levelLabel(l10n, level),
            (level) => profile.copyWith(level: level),
          ),
        ),
        StepperRow<int>(
          key: const Key('profile_days'),
          label: l10n.profileDays,
          values: const [1, 2, 3, 4, 5, 6, 7],
          value: profile.daysPerWeek,
          onChanged: (days) => save(profile.copyWith(daysPerWeek: days)),
        ),
        StepperRow<int>(
          key: const Key('profile_minutes'),
          label: l10n.profileMinutes,
          values: generateMinutes,
          value: profile.sessionMinutes,
          labelOf: l10n.minutesShort,
          onChanged: (minutes) =>
              save(profile.copyWith(sessionMinutes: minutes)),
        ),
        ValueRow(
          key: const Key('profile_split'),
          label: l10n.profileSplit,
          value: splitLabel(l10n, profile.split),
          hint: profile.split == SplitPreference.auto
              ? l10n.profileSplitAutoHint(
                  splitLabel(l10n, profile.resolvedSplit),
                  profile.daysPerWeek,
                )
              : null,
          onTap: () => pick(
            l10n.profileSplit,
            SplitPreference.values,
            profile.split,
            (split) => splitLabel(l10n, split),
            (split) => profile.copyWith(split: split),
          ),
        ),
        ValueRow(
          key: const Key('profile_variety'),
          label: l10n.profileVariety,
          value: varietyLabel(l10n, profile.variety),
          hint: l10n.profileVarietyHint,
          onTap: () => pick(
            l10n.profileVariety,
            ExerciseVariety.values,
            profile.variety,
            (variety) => varietyLabel(l10n, variety),
            (variety) => profile.copyWith(variety: variety),
          ),
        ),
        if (tracksEffort)
          ChoiceSwitchRow(
            key: const Key('profile_rir'),
            title: l10n.profileRir,
            hint: l10n.profileRirHint,
            value: profile.prescribeRir,
            onChanged: (on) => save(profile.copyWith(prescribeRir: on)),
          ),
      ],
    );
  }
}

class _PreferencesCard extends ConsumerWidget {
  const _PreferencesCard({required this.preferences});

  final ExercisePreferences preferences;

  Future<void> _change(
    BuildContext context,
    WidgetRef ref,
    String exerciseId,
    String name,
  ) async {
    final l10n = AppLocalizations.of(context);
    const clear = 'clear';
    final chosen = await showOptionSheet<String>(
      context,
      title: name,
      selected: {?preferences.of(exerciseId)?.name},
      groups: [
        SheetOptionGroup([
          for (final preference in ExercisePreference.values)
            SheetOption(preference.name, preferenceLabel(l10n, preference)),
          SheetOption(clear, l10n.profilePrefClear),
        ]),
      ],
    );
    final value = chosen?.firstOrNull;
    if (value == null) return;
    await ref
        .read(trainingSetupProvider.notifier)
        .setPreference(exerciseId, ExercisePreferences.parse(value));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final exercises = ref.watch(exerciseCatalogueProvider).value ?? const {};
    final marked = [
      for (final preference in ExercisePreference.values)
        for (final id in preferences.marked(preference))
          if (exercises[id] case final exercise?) (exercise, preference),
    ]..sort((a, b) => a.$1.name.compareTo(b.$1.name));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            l10n.profileExercises,
            style: AppText.section.copyWith(color: c.tx),
          ),
        ),
        if (marked.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l10n.profileExercisesEmpty,
              style: AppText.secondary.copyWith(color: c.mu),
            ),
          )
        else
          StatsCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final (exercise, preference) in marked)
                  ListTile(
                    key: Key('profile_pref_${exercise.id}'),
                    title: Text(
                      exercise.name,
                      style: AppText.cardTitleSm.copyWith(color: c.tx),
                    ),
                    trailing: Text(
                      preferenceLabel(l10n, preference),
                      style: AppText.secondary.copyWith(
                        color: preference == ExercisePreference.never
                            ? c.am
                            : c.acd,
                      ),
                    ),
                    onTap: () =>
                        _change(context, ref, exercise.id, exercise.name),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
