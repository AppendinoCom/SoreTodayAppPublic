import '../model/exercise.dart';
import 'equipment_needs.dart';
import 'gym.dart';

export 'equipment_needs.dart'
    show EquipmentNeed, NeedSource, needsOf, usesCoarseFallback;

/// Whether an exercise can be done in a gym.
enum GymFit {
  /// The gym has everything the exercise needs.
  possible,

  /// The exercise does not say what it needs (a program's exercise the
  /// library does not know). Lists and filters let it through; the
  /// workout generator does not build on it.
  unknown,

  /// Something the exercise needs is not in the gym.
  missing,
}

/// Everything [exercise] needs, as the ids that name each need: a coarse
/// value where any item of it will do, a catalogue item where the need is
/// that item. See [needsOf] for the items behind each.
Set<String> requiredEquipment(Exercise exercise) => {
  for (final need in needsOf(exercise)) need.label,
};

/// The needs of [exercise] that [gym] does not meet.
List<EquipmentNeed> unmetNeeds(Exercise exercise, Gym gym) => [
  for (final need in needsOf(exercise))
    if (!need.metBy(gym.items)) need,
];

/// What [exercise] needs that [gym] lacks, one id per need it does not
/// meet (see [requiredEquipment]); empty when it can be done there or does
/// not say what it needs. A body is always there, and so is running
/// outdoors, so neither is ever missing.
List<String> missingEquipment(Exercise exercise, Gym gym) => [
  for (final need in unmetNeeds(exercise, gym)) need.label,
];

/// How [exercise] fits [gym]. Without a gym everything is possible.
GymFit gymFitOf(Exercise exercise, Gym? gym) {
  if (gym == null) return GymFit.possible;
  if (exercise.equipment.isEmpty) return GymFit.unknown;
  return unmetNeeds(exercise, gym).isEmpty ? GymFit.possible : GymFit.missing;
}

/// Whether [exercise] can be done in [gym]: every need is met there. An
/// exercise that does not say what it needs counts as possible, and so
/// does every exercise when there is no gym.
bool canDoIn(Exercise exercise, Gym? gym) =>
    gymFitOf(exercise, gym) != GymFit.missing;
