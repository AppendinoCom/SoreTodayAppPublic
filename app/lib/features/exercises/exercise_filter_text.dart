import 'package:collection/collection.dart';

import '../../domain/library/equipment.dart';
import '../../domain/library/muscles.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/muscle_labels.dart';
import 'exercise_list_logic.dart';

/// [filter] with every filter off: any muscle and equipment, all
/// exercises, not only the gym's. The search stays.
ExerciseFilter clearedFilter(ExerciseFilter filter) => filter.copyWith(
  muscles: const {},
  equipment: const {},
  scope: ExerciseScope.all,
  gym: () => null,
);

/// How many filters are on, for the badge of the Filter button.
int activeFilterCount(ExerciseFilter filter) => [
  filter.muscles.isNotEmpty,
  filter.equipment.isNotEmpty,
  filter.scope != ExerciseScope.all,
  filter.gym != null,
].where((on) => on).length;

/// The filters that are on, as the words of the summary line:
/// `Chest`, `Dumbbell`, `Mine`, `Home Gym`.
List<String> filterParts(AppLocalizations l10n, ExerciseFilter filter) => [
  if (filter.muscles.isNotEmpty) muscleText(l10n, filter.muscles),
  if (filter.equipment.isNotEmpty) equipmentText(l10n, filter.equipment),
  if (filter.scope != ExerciseScope.all) scopeText(l10n, filter.scope),
  if (filter.gym case final gym?) gym.name,
];

/// `All muscles`, `Biceps`, `Biceps, Triceps` (head to toe), or
/// `3 muscles` once names would not fit on one line.
String muscleText(AppLocalizations l10n, Set<String> muscles) =>
    switch (muscles.length) {
      0 => l10n.libFilterAllMuscles,
      1 || 2 => [
        for (final muscle in muscles.sorted(_headToToe))
          muscleLabel(l10n, muscle),
      ].join(', '),
      final count => l10n.libFilterMuscleCount(count),
    };

final _bodyOrder = {
  for (final (index, muscle) in muscleVocabulary.indexed) muscle: index,
};

int _headToToe(String a, String b) =>
    (_bodyOrder[canonicalMuscle(a)] ?? muscleVocabulary.length).compareTo(
      _bodyOrder[canonicalMuscle(b)] ?? muscleVocabulary.length,
    );

/// `All equipment`, `Dumbbells`, `Dumbbells, Cable` (in catalogue
/// order), or `Equipment · 3` once names would not fit on one line.
String equipmentText(AppLocalizations l10n, Set<String> equipment) =>
    switch (equipment.length) {
      0 => l10n.libFilterAnyEquipment,
      1 || 2 => [
        for (final id in Equipment.all)
          if (equipment.contains(id)) equipmentLabel(l10n, id),
        for (final id in equipment)
          if (!Equipment.all.contains(id)) equipmentLabel(l10n, id),
      ].join(', '),
      final count => l10n.libFilterEquipmentCount(count),
    };

String scopeText(AppLocalizations l10n, ExerciseScope scope) => switch (scope) {
  ExerciseScope.all => l10n.libSourceAll,
  ExerciseScope.used => l10n.libSourceUsed,
  ExerciseScope.mine => l10n.libSourceMine,
  ExerciseScope.library => l10n.libSourceLibrary,
};
