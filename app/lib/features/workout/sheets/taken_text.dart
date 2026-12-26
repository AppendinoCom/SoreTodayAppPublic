import '../../../domain/gym/gym.dart';
import '../../../domain/gym/taken_equipment.dart';
import '../../../domain/library/equipment.dart';
import '../../../domain/model/exercise.dart';
import '../../../domain/model/slot.dart';
import '../../../domain/model/workout.dart';
import '../../../domain/settings/weight_unit.dart';
import '../../../domain/stats/exercise_sessions.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/cardio_text.dart';
import '../../common/sentence_case.dart';
import '../../common/stats/muscle_labels.dart';
import '../../common/stats/stats_format.dart';

/// The best set of the last workout of [log] that had [exercise], the
/// workout being done aside; `null` when it was never done.
LoggedSet? lastSetOf(
  Exercise exercise,
  Iterable<Workout> log, {
  required String exceptWorkoutId,
}) {
  final sessions = sessionsOf(
    exercise.id,
    log.where((workout) => workout.id != exceptWorkoutId),
  );
  for (final session in sessions.reversed) {
    final best = session.topSet ?? session.workSets.firstOrNull;
    if (best != null) return best;
  }
  return null;
}

/// What an exercise offered for a taken one is done on in [gym] and how it
/// went last time: `Dumbbells, bench · last time 22 kg × 9`.
String takenChoiceText(
  AppLocalizations l10n,
  Exercise exercise, {
  required Gym gym,
  required LoggedSet? last,
  required WeightUnit unit,
  required DistanceUnit distance,
  required bool isOriginal,
}) {
  final needs = shownEquipment(exercise, gym);
  final equipment = [
    for (final (index, id)
        in (needs.isEmpty ? const [Equipment.bodyweight] : needs).indexed)
      index == 0
          ? equipmentLabel(l10n, id)
          : l10n.inSentence(equipmentLabel(l10n, id)),
  ].join(', ');
  // A hold keeps its seconds where a lift keeps its weight.
  final done = last == null
      ? null
      : exercise.inputMode == SetInputMode.time && last.weight != null
      ? l10n.secondsShort(last.weight!.round())
      : formatSet(l10n, last, unit, distance: distance);
  return [
    if (isOriginal) l10n.alternativeOriginal,
    equipment,
    done == null ? l10n.takenNotDone : l10n.takenLastTime(done),
  ].join(' · ');
}
