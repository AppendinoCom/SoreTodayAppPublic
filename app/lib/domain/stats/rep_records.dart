import 'exercise_sessions.dart';

/// The heaviest weight lifted for one number of reps.
class RepRecord {
  const RepRecord({
    required this.reps,
    required this.weight,
    required this.at,
    required this.workoutId,
    required this.setReps,
  });

  final int reps;

  /// The reps of the set behind it: more than [reps] where a set of more
  /// reps was the heaviest for this count too.
  final int setReps;

  /// Kilograms.
  final num weight;
  final DateTime at;
  final String workoutId;
}

/// For each number of reps from 1 to [maxReps], the heaviest weight a work
/// set of [sessions] was done for. A set counts for its own reps and every
/// lower count: 100 kg for 5 is also a 3-rep best, unless something heavier
/// was done for 3. The earliest set that reached a weight holds it. A count
/// no set reached is left out, as are bodyweight sets without added weight.
List<RepRecord> repRecordsOf(
  Iterable<ExerciseSession> sessions, {
  int maxReps = 12,
}) {
  final best = <int, RepRecord>{};
  final ordered = sessions.toList()..sort((a, b) => a.at.compareTo(b.at));
  for (final session in ordered) {
    for (final set in session.workSets) {
      final (weight, reps) = (set.weight, set.reps);
      if (weight == null || weight <= 0 || reps == null || reps < 1) continue;
      for (var count = 1; count <= reps && count <= maxReps; count++) {
        final known = best[count];
        if (known == null || weight > known.weight) {
          best[count] = RepRecord(
            reps: count,
            weight: weight,
            at: session.at,
            workoutId: session.workoutId,
            setReps: reps,
          );
        }
      }
    }
  }
  return [for (var count = 1; count <= maxReps; count++) ?best[count]];
}
