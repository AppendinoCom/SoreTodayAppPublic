import '../model/workout.dart';
import '../tips/tip.dart';
import '../workout_sheet.dart';
import '../workout_sheet/set_entry.dart';
import '../workout_sheet/weight_hint.dart';

/// What the sets of an exercise start from, picked with one tap on the
/// watch (docs/watch/protocol.md, `start` and `startChosen`): today's
/// suggestion or what was done last time.
enum StartSource {
  suggested,
  last;

  /// The source named [name]; `null` for any other text.
  static StartSource? named(Object? name) =>
      values.where((s) => s.name == name).firstOrNull;
}

/// What [line] of [sheet] starts from with [source], in kilograms: the
/// values a tick on an empty row logs, and what the watch shows.
///
/// - [StartSource.suggested]: the weight of the set's [tip], else the
///   weight a set extension carries over, else the row's reference; the
///   reps of the plan (inside a rep range: last time's, kept in it), else
///   last time's.
/// - [StartSource.last]: what this set was last time; the suggestion when
///   there was none.
///
/// `null` [source] is the phone's own row: its reference, as before.
SetEntry setStartOf(
  ExerciseSheet sheet,
  SetLine line, {
  required SetTip? tip,
  StartSource? source,
}) {
  final previous = line.previous;
  if (source == StartSource.last && previous != null && _hasValues(previous)) {
    return SetEntry(
      weight: previous.weight,
      weightText: previous.weightText,
      reps: previous.reps,
      seconds: previous.seconds,
      meters: previous.meters,
    );
  }
  final reference = line.reference;
  if (source == null) {
    return SetEntry(
      weight: carriedWeight(sheet, line) ?? reference?.weight,
      weightText: reference?.weightText,
      reps: reference?.reps,
      seconds: reference?.seconds,
      meters: reference?.meters,
    );
  }
  final planned = line.planned?.reps;
  final weight = tip?.weight ?? carriedWeight(sheet, line) ?? reference?.weight;
  return SetEntry(
    weight: weight,
    weightText: weight == null ? reference?.weightText : null,
    reps: startReps(
      tip?.repsMin ?? planned?.min,
      tip?.repsMax ?? planned?.max,
      reference?.reps,
    ),
    seconds:
        line.planned?.holdSeconds ??
        line.planned?.seconds ??
        reference?.seconds,
    meters: line.planned?.meters ?? reference?.meters,
  );
}

bool _hasValues(LoggedSet set) =>
    set.weight != null ||
    set.weightText != null ||
    set.reps != null ||
    set.seconds != null ||
    set.meters != null;
