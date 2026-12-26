import '../generator/load_advice.dart';
import '../model/exercise.dart';
import '../plates/bar_kind.dart';
import '../plates/plate_loading.dart';
import '../settings/app_prefs.dart';
import '../tips/weight_grid.dart';
import 'gym.dart';
import 'gym_loads.dart';

/// The weights a load for [exercise] is rounded to: what [gym] really has
/// for it (`weightStepsFor`), else the lifter's bar and plates where
/// plates go on it, else steps of the lifter's unit.
WeightGrid weightGridFor(Exercise exercise, Gym? gym, AppPrefs prefs) {
  final steps = gym == null
      ? null
      : weightStepsFor(exercise, gym, settings: prefs.plates);
  final bar = detectBarKind(exercise.storedName, equipment: exercise.equipment);
  return WeightGrid(
    prefs.weightUnit,
    loading: bar == null
        ? null
        : PlateLoading.of(bar, platesAt(gym, prefs.plates)),
    steps: steps,
    choice: prefs.weightStep,
  );
}

/// The bar and plates the lifter loads in [gym]: the gym's own, else
/// their [settings].
PlatesConfig platesAt(Gym? gym, PlatesConfig settings) =>
    gym?.weights.platesOr(settings) ?? settings;

/// [weightGridFor] for every exercise, in [gym].
LoadGrid loadGridFor(Gym? gym, AppPrefs prefs) =>
    (exercise) => weightGridFor(exercise, gym, prefs);
