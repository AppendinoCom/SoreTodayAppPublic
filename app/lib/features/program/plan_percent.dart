import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/gym_providers.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../data/tips_providers.dart';
import '../../domain/model/slot.dart';
import '../../domain/progression/percent_load.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/workout_sheet/sheet_tips.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/percent_text.dart';
import 'run_state.dart';

/// The exercise a percentage is planned for and the one whose one-rep max
/// it counts from, mostly the same.
typedef PercentRef = ({String exerciseId, String maxExerciseId});

/// What percentages come to for an exercise by the lifter's log so far;
/// `null` while that cannot be told (`percentLoadOf`). Counted again after
/// every finished workout.
final percentLoadProvider = FutureProvider.autoDispose
    .family<PercentLoad?, PercentRef>((ref, key) async {
      ref.watch(dataEpochProvider);
      ref.watch(
        runStateProvider.select(
          (state) => state.value?.lastFinished?.workout.id,
        ),
      );
      final repository = ref.watch(tipsRepositoryProvider);
      final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
      final gym = ref.watch(activeGymProvider);
      final now = ref.watch(clockProvider)();
      final exercises = await ref.watch(exerciseCatalogueProvider.future);
      final exercise = exercises[key.exerciseId];
      return percentLoadOf(
        exercise,
        history: await repository.historyOf(key.maxExerciseId),
        grid: plannedGrid(exercise, gym, prefs),
        now: now,
      );
    });

/// What the percentages of [slot] come to, looked at outside a workout.
PercentLoad? watchPercentLoad(WidgetRef ref, Slot slot) => slot.usesPercent
    ? ref
          .watch(
            percentLoadProvider((
              exerciseId: slot.exerciseId,
              maxExerciseId: slot.maxExerciseId,
            )),
          )
          .value
    : null;

/// How the percentages of [slot] read in a plan looked at outside a
/// workout, a maximum of another exercise by its name.
PercentText watchPercentText(WidgetRef ref, AppLocalizations l10n, Slot slot) {
  if (!slot.usesPercent) return (percent) => percentText(l10n, percent);
  final load = watchPercentLoad(ref, slot);
  final unit = (ref.watch(prefsProvider).value ?? const AppPrefs()).weightUnit;
  final maxName = slot.percentOf == null
      ? null
      : ref.watch(exerciseCatalogueProvider).value?[slot.percentOf]?.name;
  return (percent) =>
      percentText(l10n, percent, load: load, unit: unit, maxName: maxName);
}
