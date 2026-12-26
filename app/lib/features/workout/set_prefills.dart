import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/workout_sheet/exercise_completion.dart';
import '../../domain/workout_sheet/set_entry.dart';

/// Values a set row starts from once, as if typed: a set duplicated from
/// another one. The row that appears at the place takes them and they are
/// gone; nothing is logged.
class SetPrefills {
  final _byPlace = <(String, SetPlace), SetEntry>{};

  /// Keeps [entry] for the row of [sheetKey] that will appear at [place].
  void put(String sheetKey, SetPlace place, SetEntry entry) =>
      _byPlace[(sheetKey, place)] = entry;

  /// The values waiting for the row at [place], taken away.
  SetEntry? take(String sheetKey, SetPlace place) =>
      _byPlace.remove((sheetKey, place));
}

/// The prefills of the workout with the given id.
final setPrefillsProvider = Provider.family<SetPrefills, String>(
  (ref, workoutId) => SetPrefills(),
);
