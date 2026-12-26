import 'package:collection/collection.dart';

import '../model/planned_set.dart';
import '../model/slot.dart';

/// The same planned set a number of times in a row: "3 × 8-10, RIR 1".
class SetRun {
  const SetRun(this.set, this.count);

  final PlannedSet set;
  final int count;
}

const _equality = DeepCollectionEquality();

/// Folds neighbouring identical sets into runs, keeping their order.
List<SetRun> groupSetRuns(Iterable<PlannedSet> sets) {
  final runs = <SetRun>[];
  Map<String, Object?>? last;
  for (final set in sets) {
    final json = set.toJson();
    if (last != null && _equality.equals(last, json)) {
      runs.last = SetRun(runs.last.set, runs.last.count + 1);
    } else {
      runs.add(SetRun(set, 1));
    }
    last = json;
  }
  return runs;
}

/// A slot's sets by what they are for: getting ready, the work itself and
/// what is added on top of the last set.
class SlotPlan {
  SlotPlan.of(Slot slot)
    : warmups = groupSetRuns(
        slot.sets.where((set) => set.type == SetType.warmup),
      ),
      working = groupSetRuns(
        slot.sets.where((set) => set.type == SetType.working),
      ),
      extensions = groupSetRuns(
        slot.sets.where(
          (set) => set.type != SetType.warmup && set.type != SetType.working,
        ),
      );

  final List<SetRun> warmups;
  final List<SetRun> working;
  final List<SetRun> extensions;
}
