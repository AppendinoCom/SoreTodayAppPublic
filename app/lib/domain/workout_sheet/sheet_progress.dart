import '../cardio/cardio_progress.dart';
import '../workout_sheet.dart';

/// How much of a workout's counted sets is logged.
class WorkoutProgress {
  const WorkoutProgress({
    required this.doneSets,
    required this.totalSets,
    this.doneWarmups = 0,
    this.cardio,
  });

  /// A structured cardio session is counted by its blocks and time, never
  /// as sets: its phases are kept out of [doneSets] and [totalSets].
  factory WorkoutProgress.of(List<ExerciseSheet> sheets) {
    CardioDone? cardio;
    final lifting = <ExerciseSheet>[];
    for (final sheet in sheets) {
      final phases = cardioPhasesOfSheet(sheet);
      if (phases == null) {
        lifting.add(sheet);
      } else {
        final done = CardioDone.of(phases);
        cardio = cardio == null ? done : cardio + done;
      }
    }
    return WorkoutProgress(
      doneSets: lifting.fold(0, (sum, sheet) => sum + sheet.doneCount),
      doneWarmups: lifting.fold(
        0,
        (sum, sheet) =>
            sum + sheet.lines.where((l) => l.isWarmup && l.isLogged).length,
      ),
      // A skipped exercise, or one completed early, asks for no more than
      // was done of it.
      totalSets: lifting.fold(0, (sum, sheet) => sum + sheet.askedCount),
      cardio: cardio,
    );
  }

  final int doneSets;
  final int totalSets;

  /// Warm-ups logged; they are not among [doneSets].
  final int doneWarmups;

  /// Warm-ups were done and nothing else yet: "0 of 10 sets" alone would
  /// read as if nothing had been logged, so the warm-ups are named too.
  bool get showsWarmups => doneSets == 0 && doneWarmups > 0;

  /// The structured cardio sessions of the workout added up; `null`
  /// without any.
  final CardioDone? cardio;

  /// Sets done when there are any to do, otherwise the planned cardio
  /// time run.
  double get fraction {
    if (totalSets > 0) return doneSets / totalSets;
    final cardio = this.cardio;
    if (cardio == null || cardio.plannedSeconds == 0) return 0;
    return (cardio.doneSeconds / cardio.plannedSeconds).clamp(0, 1).toDouble();
  }
}

/// The exercise to work on now: the first planned one that is neither
/// complete nor skipped. `null` once nothing is left.
String? activeSheetKey(List<ExerciseSheet> sheets) {
  for (final sheet in sheets) {
    if (sheet.slot != null && sheet.totalCount > 0 && !sheet.isSettled) {
      return sheet.key;
    }
  }
  return null;
}

/// The card a correction of a finished workout opens on: the first
/// exercise something was logged in, otherwise the first one.
String? editSheetKey(List<ExerciseSheet> sheets) =>
    sheets
        .where((sheet) => sheet.lines.any((line) => line.isLogged))
        .firstOrNull
        ?.key ??
    sheets.firstOrNull?.key;

/// The exercise to move on to after [fromKey] is settled: the next open one
/// below it, otherwise the first open one of the workout.
String? nextSheetKey(List<ExerciseSheet> sheets, String fromKey) {
  final from = sheets.indexWhere((sheet) => sheet.key == fromKey);
  return activeSheetKey(sheets.sublist(from + 1)) ?? activeSheetKey(sheets);
}

/// The planned exercises sharing the superset of [sheet], in plan order.
/// Empty when [sheet] is in no superset, or alone in it.
List<ExerciseSheet> supersetMembers(
  List<ExerciseSheet> sheets,
  ExerciseSheet sheet,
) {
  final group = sheet.supersetGroup;
  if (group == null) return const [];
  final members = [
    for (final other in sheets)
      if (other.slot != null && other.supersetGroup == group) other,
  ];
  return members.length < 2 ? const [] : members;
}

/// Runs of neighbouring exercises: a superset's members together, every
/// other exercise on its own.
List<List<ExerciseSheet>> sheetBlocks(List<ExerciseSheet> sheets) {
  final blocks = <List<ExerciseSheet>>[];
  for (final sheet in sheets) {
    final last = blocks.lastOrNull;
    final group = sheet.slot == null ? null : sheet.supersetGroup;
    final continues =
        last != null &&
        group != null &&
        last.last.slot != null &&
        last.last.supersetGroup == group;
    if (continues) {
      last.add(sheet);
    } else {
      blocks.add([sheet]);
    }
  }
  return blocks;
}
