import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/workout_sheet/exercise_completion.dart';
import '../../domain/workout_sheet/set_entry.dart';

/// What the lifter typed into set rows and has not ticked, per exercise
/// (`ExerciseSheet.key`) and set: what the watch starts those sets from
/// (docs/watch/protocol.md, `entered`).
typedef EnteredValues = Map<String, Map<SetPlace, SetEntry>>;

/// How long typing must pause before a value counts, so that the "2" of
/// a "22" being typed never reaches the watch. Leaving the field counts
/// at once (`EnteredSets.settle`).
final enteredPauseProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 700),
);

/// The typed values of the workout with the given id. Unlike
/// `setDraftsProvider` it is watched: the watch's state follows it.
final enteredSetsProvider =
    NotifierProvider.family<EnteredSets, EnteredValues, String>(
      EnteredSets.new,
    );

typedef _Row = (String sheetKey, SetPlace place);

class EnteredSets extends Notifier<EnteredValues> {
  EnteredSets(this.workoutId);

  final String workoutId;

  /// Values typed and not counted yet, by row; `null`: the row was emptied.
  final _waiting = <_Row, SetEntry?>{};
  final _timers = <_Row, Timer>{};

  @override
  EnteredValues build() {
    ref.onDispose(() {
      for (final timer in _timers.values) {
        timer.cancel();
      }
    });
    return const {};
  }

  /// The row at [place] of [sheetKey] holds [typed] (`null` or empty:
  /// nothing). Counts once typing pauses.
  void type(String sheetKey, SetPlace place, SetEntry? typed) {
    final row = (sheetKey, place);
    _waiting[row] = typed == null || typed.isEmpty ? null : typed;
    _timers[row]?.cancel();
    _timers[row] = Timer(ref.read(enteredPauseProvider), () => _count(row));
  }

  /// The lifter left the row's field: what it holds counts now.
  void settle(String sheetKey, SetPlace place) {
    final row = (sheetKey, place);
    if (_waiting.containsKey(row)) _count(row);
  }

  /// The row was logged or went away: it holds nothing typed any more,
  /// at once.
  void forget(String sheetKey, SetPlace place) {
    final row = (sheetKey, place);
    _waiting[row] = null;
    _count(row);
  }

  void _count(_Row row) {
    _timers.remove(row)?.cancel();
    if (!_waiting.containsKey(row)) return;
    final typed = _waiting.remove(row);
    final (sheetKey, place) = row;
    final rows = {...?state[sheetKey]};
    if (typed == null) {
      if (!rows.containsKey(place)) return;
      rows.remove(place);
    } else {
      if (_same(rows[place], typed)) return;
      rows[place] = typed;
    }
    state = {
      for (final entry in state.entries)
        if (entry.key != sheetKey) entry.key: entry.value,
      if (rows.isNotEmpty) sheetKey: rows,
    };
  }
}

bool _same(SetEntry? a, SetEntry b) =>
    a != null &&
    a.weight == b.weight &&
    a.weightText == b.weightText &&
    a.reps == b.reps &&
    a.seconds == b.seconds &&
    a.meters == b.meters &&
    a.rir == b.rir;
