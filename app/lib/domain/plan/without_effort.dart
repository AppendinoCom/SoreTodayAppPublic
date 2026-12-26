import '../model/routine.dart';
import '../model/slot.dart';
import 'edit/slot_edit.dart';

/// [slot] without effort targets: no set aims for a RIR. Everything else
/// it plans stays.
Slot withoutEffortTargets(Slot slot) {
  if (!slot.sets.any((set) => set.rir != null)) return slot;
  final json = slot.toJson()
    ..remove('warmups')
    ..remove('extensions');
  return Slot.fromJson({
    ...json,
    'sets': [for (final set in slot.sets) withRir(set, null).toJson()],
  });
}

/// [plan] for a lifter who does not track effort: its sets aim for reps
/// and load only. What was logged stays as it was.
Routine withoutEffort(Routine plan) => plan.copyWith(
  slots: [for (final slot in plan.slots) withoutEffortTargets(slot)],
);
