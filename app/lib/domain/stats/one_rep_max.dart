import '../epley.dart';

/// Past this many reps a set tells more about endurance than about the
/// heaviest single, and an estimate from it would flatter.
const oneRepMaxRepCap = 12;

/// The one-rep max a set of [reps] at [weight] stands for, by Epley, in the
/// unit of the weight.
///
/// `null` where the set says nothing about it: no weight or no reps, or
/// more than [maxReps] of them. A caller that only compares scores of long
/// sets may allow more.
double? estimateOneRepMax(
  num? weight,
  int? reps, {
  int maxReps = oneRepMaxRepCap,
}) {
  if (weight == null || weight <= 0) return null;
  if (reps == null || reps < 1 || reps > maxReps) return null;
  // Epley's formula puts a single over the weight that was lifted.
  return reps == 1 ? weight.toDouble() : epleyOneRepMax(weight, reps);
}
