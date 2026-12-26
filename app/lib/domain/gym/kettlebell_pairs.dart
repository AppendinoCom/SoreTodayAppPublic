import '../library/equipment.dart';
import '../model/exercise.dart';
import 'gym.dart';
import 'name_rules.dart';

/// What says an exercise holds a kettlebell in each hand. An exercise
/// does not list how many bells it takes, so its name decides: "double",
/// "alternating", "seesaw", "renegade", "Arnold", a two-arm press or row,
/// a seated press, or two kettlebells named outright. The catalogue's
/// kettlebell exercises all read right by it; one-bell work (a swing, a
/// goblet squat, a two-handed clean) does not match.
final _twoBells = RegExp(
  r'\b(double|alternating|seesaw|renegade|arnold|seated press|'
  r'two arm (military|row)|(two|2|pair of) (kettlebells|kettle bells|kbs|bells))\b',
);

/// Whether [exercise] is done with two kettlebells at once, so a weight
/// the gym has only one of will not do. An exercise whose name does not
/// say so is taken as one bell: then no weight the gym has is held back.
bool holdsTwoKettlebells(Exercise exercise) =>
    exercise.equipment.contains(Equipment.kettlebell) &&
    _twoBells.hasMatch(normalizedName(exercise.storedName));

/// Whether [gym] has the kettlebells [exercise] needs: false only for a
/// two-bell exercise in a gym that said how many of each it has and has
/// no weight twice. A gym that did not say is never short.
bool hasKettlebellsFor(Exercise exercise, Gym gym) {
  if (!holdsTwoKettlebells(exercise)) return true;
  final pairs = gym.weights.kettlebellsWith(2);
  return pairs == null || pairs.isNotEmpty;
}
