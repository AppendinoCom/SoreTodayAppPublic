import '../gym/gym.dart';
import '../gym/substitutes.dart';
import '../gym/taken_equipment.dart';
import '../model/exercise.dart';
import 'watch_view.dart';

/// How many swaps the watch offers for an exercise (W10).
const watchSubstituteCount = 5;

/// Why a swap is offered; the watch shows it under the exercise's name.
enum WatchSwapReason {
  /// The program's own exercise, when another stands in for it.
  original,

  /// An alternative the plan names.
  planned,

  /// The same movement on other equipment.
  elsewhere,
  sameMuscle,
}

/// What the watch offers in place of the exercise done now ([currentId]),
/// best first: the program's own exercise when another stands in, the
/// alternatives the plan names, then exercises for the same muscle that
/// [gym] allows. Those done elsewhere in the gym lead
/// ([substitutesElsewhere]): a swap from the wrist is for this workout
/// only, mostly because somebody is on the machine.
List<WatchSubstitute> watchSubstitutes({
  required String currentId,
  required Exercise? original,
  required List<Exercise> planned,
  required Iterable<Exercise> catalogue,
  Gym? gym,
  Set<String> trained = const {},
  required String Function(WatchSwapReason reason) reasonText,
}) {
  final offered = <WatchSubstitute>[];
  final seen = {currentId};
  void offer(Exercise exercise, WatchSwapReason reason) {
    if (offered.length >= watchSubstituteCount) return;
    if (exercise.isArchived || !seen.add(exercise.id)) return;
    offered.add(
      WatchSubstitute(
        exerciseId: exercise.id,
        name: exercise.name,
        reason: reasonText(reason),
      ),
    );
  }

  if (original != null) offer(original, WatchSwapReason.original);
  for (final exercise in planned) {
    offer(exercise, WatchSwapReason.planned);
  }
  final current = _find(catalogue, currentId);
  final like = original ?? current;
  if (like != null && current != null) {
    for (final exercise in substitutesElsewhere(
      current: current,
      like: like,
      catalogue: catalogue,
      gym: gym,
      trained: trained,
      except: seen,
      limit: watchSubstituteCount,
    )) {
      offer(exercise, WatchSwapReason.elsewhere);
    }
  }
  if (like != null && offered.length < watchSubstituteCount) {
    for (final exercise in rankSubstitutes(
      like,
      catalogue,
      gym: gym,
      trained: trained,
      except: seen,
      limit: watchSubstituteCount,
    )) {
      offer(exercise, WatchSwapReason.sameMuscle);
    }
  }
  return offered;
}

Exercise? _find(Iterable<Exercise> catalogue, String id) {
  for (final exercise in catalogue) {
    if (exercise.id == id) return exercise;
  }
  return null;
}
