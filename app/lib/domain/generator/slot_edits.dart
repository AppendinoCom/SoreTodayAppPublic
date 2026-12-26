import '../library/movement.dart';
import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/slot.dart';
import 'goal_prescription.dart';
import 'prescription.dart';

/// [slot] with its fields changed; `null` leaves a field as it is, the
/// functions set a nullable one (to `null` too). For another exercise the
/// percentages count from its own maximum. Without [withChoices] its load is
/// typed as a number, not picked from the list the slot had.
Slot copySlot(
  Slot slot, {
  String? exerciseId,
  List<PlannedSet>? sets,
  String? Function()? note,
  String? Function()? supersetGroup,
  int? Function()? supersetRestSeconds,
  bool withChoices = true,
}) => Slot(
  id: slot.id,
  exerciseId: exerciseId ?? slot.exerciseId,
  sets: sets ?? slot.sets,
  techniqueId: slot.techniqueId,
  note: note == null ? slot.note : note(),
  restNote: slot.restNote,
  inputMode: withChoices ? slot.inputMode : SetInputMode.numeric,
  choices: withChoices ? slot.choices : null,
  supersetGroup: supersetGroup == null ? slot.supersetGroup : supersetGroup(),
  supersetRestSeconds: supersetRestSeconds == null
      ? slot.supersetRestSeconds
      : supersetRestSeconds(),
  substitutionIds: slot.substitutionIds,
  onlyWeeks: slot.onlyWeeks,
  progression: slot.progression,
  percentOf: exerciseId == null || exerciseId == slot.exerciseId
      ? slot.percentOf
      : null,
);

/// A new slot of [exercise]: [warmups] warm-ups, then [working] sets as
/// [prescription] has them.
Slot newSlot(
  String id,
  Exercise exercise,
  GoalPrescription prescription, {
  required bool withRir,
  required int working,
  int warmups = 0,
}) => Slot(
  id: id,
  exerciseId: exercise.id,
  sets: [
    ...warmupSets(warmups),
    for (var i = 0; i < working; i++)
      goalWorkingSet(exercise, prescription, withRir: withRir),
  ],
);

/// [slot] for [exercise]: as many working sets as before, prescribed for
/// it; its warm-ups kept only with [keepWarmups].
Slot withExerciseSets(
  Slot slot,
  Exercise exercise,
  GoalPrescription prescription, {
  required bool withRir,
  required bool keepWarmups,
}) {
  final warmups = slot.sets.where((s) => s.type == SetType.warmup).length;
  final fresh = newSlot(
    slot.id,
    exercise,
    prescription,
    withRir: withRir,
    working: slot.sets.length - warmups,
    warmups: keepWarmups ? warmups : 0,
  );
  return copySlot(
    slot,
    exerciseId: exercise.id,
    sets: fresh.sets,
    // How the old exercise picks its load says nothing about the new one.
    withChoices: false,
  );
}

/// [slot] with [count] working sets: the last one repeated, or the last
/// ones taken away. Warm-ups stay.
Slot withWorkingCount(Slot slot, int count) {
  final warmups = [
    for (final set in slot.sets)
      if (set.type == SetType.warmup) set,
  ];
  final working = [
    for (final set in slot.sets)
      if (set.type != SetType.warmup) set,
  ];
  if (working.isEmpty) return slot;
  return copySlot(
    slot,
    sets: [
      ...warmups,
      for (var i = 0; i < count; i++)
        i < working.length ? working[i] : working.last,
    ],
  );
}

Slot withNote(Slot slot, String? note) =>
    note == null ? slot : copySlot(slot, note: () => note);

/// [slots] with every superset group that no longer has two neighbouring
/// members taken apart.
List<Slot> tidySupersets(List<Slot> slots) => [
  for (final (index, slot) in slots.indexed)
    if (slot.supersetGroup == null ||
        _neighbourIn(slots, index, slot.supersetGroup!))
      slot
    else
      copySlot(
        slot,
        supersetGroup: () => null,
        supersetRestSeconds: () => null,
      ),
];

bool _neighbourIn(List<Slot> slots, int index, String group) =>
    (index > 0 && slots[index - 1].supersetGroup == group) ||
    (index + 1 < slots.length && slots[index + 1].supersetGroup == group);

const _pushes = {
  MovementFamily.horizontalPress,
  MovementFamily.overheadPress,
  MovementFamily.dip,
};
const _pulls = {
  MovementFamily.row,
  MovementFamily.pullUp,
  MovementFamily.pulldown,
};

/// Whether [a] and [b] can be done as a superset: two small lifts, or,
/// with [compounds], a press and a pull, which rest each other.
bool canPair(Exercise a, Exercise b, {required bool compounds}) {
  final fa = movementOf(a), fb = movementOf(b);
  if (!fa.isCompound && !fb.isCompound) return true;
  if (!compounds) return false;
  return (_pushes.contains(fa) && _pulls.contains(fb)) ||
      (_pulls.contains(fa) && _pushes.contains(fb));
}

/// [slots] paired into supersets, two neighbours at a time in their
/// order, so a short session fits more work: small lifts with each other
/// and, with [compounds], a press with a pull. The first lift, the
/// heaviest of the day, stays alone.
List<Slot> pairSupersets(
  List<Slot> slots,
  Map<String, Exercise> exercises, {
  required int switchSeconds,
  bool compounds = true,
}) {
  final result = [...slots];
  var group = 0;
  for (var i = 1; i + 1 < result.length; i++) {
    final a = exercises[result[i].exerciseId];
    final b = exercises[result[i + 1].exerciseId];
    if (a == null || b == null) continue;
    if (!canPair(a, b, compounds: compounds)) continue;
    final name = String.fromCharCode(0x41 + group++);
    result[i] = copySlot(
      result[i],
      supersetGroup: () => name,
      supersetRestSeconds: () => switchSeconds,
    );
    result[i + 1] = copySlot(result[i + 1], supersetGroup: () => name);
    i++;
  }
  return result;
}
