import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/language_providers.dart';
import '../../domain/settings/weight_unit.dart';
import '../common/formatting.dart';

import '../../data/body_weight_providers.dart';
import '../../data/gym_providers.dart';
import '../../data/history_providers.dart';
import '../../data/routine_providers.dart';
import '../../domain/bands/band_load.dart';
import '../../domain/bands/band_role_of.dart';
import '../../domain/bands/band_scale.dart';
import '../../domain/choices/choice_progress.dart';
import '../../domain/model/choice_scale.dart';
import '../../domain/model/routine.dart';
import '../../data/providers.dart';
import '../common/unit_text.dart';

/// The list an exercise is logged on by choice, for its progress and
/// records: from the plan of the newest free workout that has it, else a
/// program day, else a routine; else, for an exercise that picks a band
/// per set by default, the band ladder. A list of the gym's bands reads
/// the bands of the gym the lifter trains at now. `null` for an exercise
/// no plan logs that way.
final exerciseChoiceScaleProvider = Provider.family<ChoiceScale?, String>((
  ref,
  exerciseId,
) {
  final weights = ref.watch(activeGymProvider)?.weights;
  final planned = ref.watch(_plannedScaleProvider(exerciseId));
  if (planned != null) return resolveChoices(planned, weights);
  final exercise = ref.watch(exerciseCatalogueProvider).value?[exerciseId];
  final role = exercise == null ? null : defaultBandRoleOf(exercise);
  if (role == null || !role.isPicked) return null;
  return resolveChoices(gymBandScale(role), weights);
});

final _plannedScaleProvider = Provider.family<ChoiceScale?, String>((
  ref,
  exerciseId,
) {
  final log = ref.watch(trainingLogProvider).value ?? const [];
  final programs = ref.watch(programsProvider).value ?? const {};
  final routines = ref.watch(routinesProvider).value ?? const [];
  final newestFirst = [...log]
    ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  return choiceScaleFor(exerciseId, <Routine>[
    for (final workout in newestFirst) ?workout.plan,
    for (final program in programs.values) ...program.days,
    for (final stored in routines) stored.routine,
  ]);
});

/// The estimated load of a set at [label] of a band ladder, in [unit]:
/// the body less the band for assistance, the band for resistance, from
/// the latest weigh-in and the bands of the gym trained at now. `null`
/// when a number is missing; never made up.
String? bandEstimate(
  WidgetRef ref,
  ChoiceScale scale,
  String label,
  WeightUnit unit,
) {
  final role = scale.bandRole;
  if (!scale.isGymBands || role == null) return null;
  final kg = estimatedBandLoadKg(
    role: role,
    label: label,
    bands: ref.read(activeGymProvider)?.weights.bandList ?? const [],
    bodyweightKg: ref.read(latestBodyWeightProvider)?.kilograms,
  );
  if (kg == null) return null;
  final locale = ref.read(appLanguageProvider).code;
  final shown = (unit.fromKg(kg) * 10).round() / 10;
  return '${formatNumber(shown, locale)} ${unit.shownIn(locale)}';
}
