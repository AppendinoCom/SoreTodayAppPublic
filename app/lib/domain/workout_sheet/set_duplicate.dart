import '../workout_sheet.dart';
import 'set_entry.dart';

/// What a copy of the set [line] starts from: what it was logged with, or
/// else what its fields hold ([typed]). Only the load, count, time and
/// distance: never its RIR (a warm-up takes none, a working set is rated
/// anew) and never marked done. `null` when there is nothing to copy.
SetEntry? duplicateValuesOf(SetLine line, {SetEntry? typed}) {
  final logged = line.logged;
  final entry = logged == null
      ? typed
      : SetEntry(
          weight: logged.weight,
          weightText: logged.weightText,
          reps: logged.reps,
          seconds: logged.seconds,
          meters: logged.meters,
        );
  if (entry == null) return null;
  final copy = SetEntry(
    weight: entry.weight,
    weightText: entry.weightText,
    reps: entry.reps,
    seconds: entry.seconds,
    meters: entry.meters,
  );
  return copy.isEmpty ? null : copy;
}
