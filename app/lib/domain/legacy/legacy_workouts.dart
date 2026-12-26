import 'package:collection/collection.dart';

import '../model/planned_set.dart';
import '../model/routine.dart';
import '../model/slot_change.dart';
import '../model/workout.dart';
import '../program_resolver.dart';
import 'legacy_index.dart';

/// Rebuilds workouts from the v2 export's flat set log.
///
/// v2 kept one list of sets per exercise name and knew a set by its cycle,
/// week, day, type and index; a training restarted midway got a second
/// `sessionId`. So all sets of one day of the run make one workout, and of
/// several rows for the same set the latest counts, as it did in v2. Sets
/// outside the program are grouped by their session, or else by date.
/// Sets that only survive in `globalExerciseHistory` are taken in as well.
List<Workout> importLegacyWorkouts(
  Map<String, Object?> export,
  LegacyIndex index,
  List<SlotChange> changes,
  List<String> warnings,
) {
  final groups = <String, List<_Row>>{};
  for (final row in _rows(export)) {
    groups.putIfAbsent(row.workoutId(index), () => []).add(row);
  }
  final completed = _CompletedDays(export['completedDays']);
  final slots = _SlotFinder(index, changes);
  var unplaced = 0;
  final workouts = <Workout>[];
  for (final MapEntry(key: id, value: rows) in groups.entries) {
    rows.sort((a, b) => a.loggedAt.compareTo(b.loggedAt));
    final position = rows.first.position(index);
    if (position == null) unplaced++;
    workouts.add(
      Workout(
        id: id,
        startedAt: rows.first.loggedAt,
        completedAt: completed.of(rows.first),
        position: position,
        exercises: [
          for (final entry in groupBy(rows, (r) => r.exerciseName).entries)
            WorkoutExercise(
              exerciseId: index.exerciseIdOf(entry.key),
              slotId: slots.find(position, index.exerciseIdOf(entry.key)),
              sets: _sets(entry.value),
            ),
        ],
      ),
    );
  }
  if (unplaced > 0) {
    warnings.add('$unplaced workouts could not be placed in the program');
  }
  return workouts.sortedBy((workout) => workout.startedAt);
}

/// Rows of `logs`, then the rows of the cross-program history that the
/// program's own log no longer has.
Iterable<_Row> _rows(Map<String, Object?> export) sync* {
  final seen = <String>{};
  for (final source in const ['logs', 'globalExerciseHistory']) {
    final byExercise = (export[source] as Map<String, Object?>?) ?? const {};
    for (final MapEntry(key: name, value: rows) in byExercise.entries) {
      for (final data
          in (rows! as List<Object?>).cast<Map<String, Object?>>()) {
        final row = _Row(name, data);
        if (seen.add(row.identity)) yield row;
      }
    }
  }
}

List<LoggedSet> _sets(List<_Row> rows) => [
  for (final row in _latestPerSet(rows))
    LoggedSet(
      type: row.type,
      index: row.setIndex,
      loggedAt: row.loggedAt,
      weight: row.weight,
      weightText: row.weightText,
      reps: (row.data['reps'] as num?)?.toInt(),
      rir: row.data['rir'] as num?,
      restSecondsActual: (row.data['restSecondsActual'] as num?)?.toInt(),
      modifiedAt: row.modifiedAt,
    ),
];

/// One row per set, in set order; [rows] come oldest first.
List<_Row> _latestPerSet(List<_Row> rows) {
  final latest = <(int, int), _Row>{for (final row in rows) row.order: row};
  return latest.values.sortedByCompare((r) => r.order, _compareOrders);
}

int _compareOrders((int, int) a, (int, int) b) =>
    a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2);

class _Row {
  _Row(this.exerciseName, this.data);

  final String exerciseName;
  final Map<String, Object?> data;

  late final _modifiedAt = data['modifiedAt'] == null
      ? null
      : DateTime.parse(data['modifiedAt']! as String);

  /// v2 kept the previous cycle's date on a set redone in a later cycle
  /// and put the real time into `modifiedAt`; like v2 itself, take the
  /// later one when they are more than ten days apart.
  late final bool _hasStaleDate = () {
    final recorded = DateTime.parse(data['date']! as String);
    final modified = _modifiedAt;
    return cycle > 1 &&
        modified != null &&
        modified.difference(recorded) > const Duration(days: 10);
  }();

  late final loggedAt = _hasStaleDate
      ? _modifiedAt!
      : DateTime.parse(data['date']! as String);

  DateTime? get modifiedAt => _hasStaleDate ? null : _modifiedAt;

  SetType get type =>
      data['setType'] == 'warmup' ? SetType.warmup : SetType.working;

  int get setIndex => (data['setIndex'] as num?)?.toInt() ?? 0;

  int get cycle => (data['cycle'] as num?)?.toInt() ?? 1;

  (int, int) get order => (type == SetType.warmup ? 0 : 1, setIndex);

  String get identity => '$exerciseName|${data['date']}|${type.name}|$setIndex';

  num? get weight {
    final value = data['weight'];
    return value is num ? value : num.tryParse('${value ?? ''}');
  }

  String? get weightText {
    final value = data['weight'];
    return value is String && num.tryParse(value) == null && value.isNotEmpty
        ? value
        : null;
  }

  String workoutId(LegacyIndex index) {
    final at = position(index);
    if (at != null) {
      return '${at.programId}-c${at.cycle}-w${at.weekNumber}-${at.dayId}';
    }
    final sessionId = data['sessionId'] as String?;
    if (sessionId != null) return sessionId;
    return 'legacy-free-${loggedAt.toIso8601String().substring(0, 10)}';
  }

  ProgramPosition? position(LegacyIndex index) {
    final dayId = index.dayIdOf(data['day']);
    final week = LegacyIndex.weekNumberOf(data['week']);
    if (dayId == null || week == null) return null;
    return ProgramPosition(
      programId: (data['programId'] as String?) ?? index.program.id,
      cycle: cycle,
      weekNumber: week,
      dayId: dayId,
    );
  }
}

/// v2 `completedDays`, keyed `Cycle 2_Week 3_Day 1: Upper` (older exports
/// leave the cycle out).
class _CompletedDays {
  _CompletedDays(Object? completedDays)
    : _entries = ((completedDays as Map<String, Object?>?) ?? const {})
          .cast<String, Map<String, Object?>>();

  final Map<String, Map<String, Object?>> _entries;

  /// When the day of the run [row] belongs to was marked done.
  DateTime? of(_Row row) {
    final dayKey = '${row.data['week']}_${row.data['day']}';
    final entry =
        _entries['Cycle ${row.cycle}_$dayKey'] ??
        (row.cycle == 1 ? _entries[dayKey] : null);
    final completedAt = entry?['completedAt'] as String?;
    return completedAt == null ? null : DateTime.parse(completedAt);
  }
}

/// Finds the slot an exercise was done for on a given day of the run.
class _SlotFinder {
  _SlotFinder(this.index, this.changes);

  final LegacyIndex index;
  final List<SlotChange> changes;

  String? find(ProgramPosition? position, String exerciseId) {
    if (position == null || position.programId != index.program.id) {
      return null;
    }
    final planned = resolveRunDay(
      index.program,
      changes,
      cycle: position.cycle,
      weekNumber: position.weekNumber,
      dayId: position.dayId,
    );
    final base = resolveProgramDay(
      index.program,
      position.weekNumber,
      position.dayId,
    );
    return _slotWith(planned, exerciseId) ??
        _slotWith(base, exerciseId) ??
        _slotSwappedTo(base, exerciseId) ??
        _slotOffering(base, exerciseId);
  }

  String? _slotWith(Routine day, String exerciseId) =>
      day.slots.firstWhereOrNull((s) => s.exerciseId == exerciseId)?.id;

  /// A slot of the day that was swapped to the exercise at some point.
  String? _slotSwappedTo(Routine day, String exerciseId) {
    final slotIds = {for (final slot in day.slots) slot.id};
    return changes
        .firstWhereOrNull(
          (change) =>
              slotIds.contains(change.slotId) &&
              change.patch?['exercise'] == exerciseId,
        )
        ?.slotId;
  }

  /// A slot of the day that lists the exercise as a substitution.
  String? _slotOffering(Routine day, String exerciseId) {
    final exercises = {for (final e in index.program.exercises) e.id: e};
    return day.slots.firstWhereOrNull((slot) {
      final offered =
          slot.substitutionIds ??
          exercises[slot.exerciseId]?.substitutionIds ??
          const <String>[];
      return offered.contains(exerciseId);
    })?.id;
  }
}
