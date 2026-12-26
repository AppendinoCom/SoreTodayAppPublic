import '../../model/planned_set.dart';
import '../../model/slot.dart';
import '../../program_resolver.dart';

/// The kinds of set a lifter can add after the working sets.
const intensitySetTypes = [
  SetType.drop,
  SetType.partial,
  SetType.myoRep,
  SetType.hold,
  SetType.extension,
];

bool isIntensitySet(PlannedSet set) =>
    set.type != SetType.warmup && set.type != SetType.working;

/// A set with some of its fields changed: a JSON merge patch of the set's
/// file form, where `null` clears a field. A warm-up never takes a RIR.
PlannedSet patchSet(PlannedSet set, Map<String, Object?> patch) {
  final json = set.toJson();
  for (final MapEntry(:key, :value) in patch.entries) {
    if (value == null) {
      json.remove(key);
    } else {
      json[key] = value;
    }
  }
  final patched = PlannedSet.fromJson(json);
  if (patched.type != SetType.warmup || patched.rir == null) return patched;
  return PlannedSet.fromJson(json..remove('rir'));
}

/// The rep target as the lifter typed it: a count, a range, a time or any
/// words. Nothing typed is no target.
PlannedSet withReps(PlannedSet set, String? text) {
  final trimmed = text?.trim() ?? '';
  return patchSet(set, {'reps': trimmed.isEmpty ? null : trimmed});
}

/// The effort target; `null` is a set without one.
PlannedSet withRir(PlannedSet set, num? rir) => patchSet(set, {'rir': rir});

/// The load as a percentage of the one-rep max; `null` is a set without
/// one.
PlannedSet withPercent(PlannedSet set, PercentTarget? percent) =>
    patchSet(set, {'percent': percent?.toJson()});

/// The rest after the set; `null` or nothing is no rest of its own.
PlannedSet withRest(PlannedSet set, int? seconds) =>
    patchSet(set, {'rest': seconds == null || seconds <= 0 ? null : seconds});

/// A slot's sets in the three groups the editor shows them in.
class SlotSets {
  SlotSets.of(Slot slot)
    : warmups = [
        for (final set in slot.sets)
          if (set.type == SetType.warmup) set,
      ],
      working = [
        for (final set in slot.sets)
          if (set.type == SetType.working) set,
      ],
      intensity = [
        for (final set in slot.sets)
          if (isIntensitySet(set)) set,
      ];

  final List<PlannedSet> warmups;
  final List<PlannedSet> working;
  final List<PlannedSet> intensity;
}

/// A slot for an exercise the lifter just added: three working sets of
/// 8-12 with two minutes of rest and no effort target. An exercise that is
/// timed or logged as text gets its sets without a rep target; one logged
/// by time and distance gets one set without a target or a rest.
Slot newSlot({
  required String id,
  required String exerciseId,
  SetInputMode inputMode = SetInputMode.numeric,
}) {
  if (inputMode == SetInputMode.distance) {
    return Slot(
      id: id,
      exerciseId: exerciseId,
      sets: const [PlannedSet()],
      inputMode: inputMode,
    );
  }
  final set = inputMode == SetInputMode.numeric
      ? PlannedSet.fromJson(const {'reps': '8-12', 'rest': 120})
      : const PlannedSet(restSeconds: 120);
  return Slot(
    id: id,
    exerciseId: exerciseId,
    sets: [set, set, set],
    inputMode: inputMode,
  );
}

/// The slot with other sets, written warm-ups first, then working sets,
/// then intensity sets.
Slot withSets(
  Slot slot, {
  List<PlannedSet>? warmups,
  List<PlannedSet>? working,
  List<PlannedSet>? intensity,
}) {
  final current = SlotSets.of(slot);
  return Slot(
    id: slot.id,
    exerciseId: slot.exerciseId,
    sets: [
      ...warmups ?? current.warmups,
      ...working ?? current.working,
      ...intensity ?? current.intensity,
    ],
    techniqueId: slot.techniqueId,
    note: slot.note,
    restNote: slot.restNote,
    inputMode: slot.inputMode,
    supersetGroup: slot.supersetGroup,
    supersetRestSeconds: slot.supersetRestSeconds,
    substitutionIds: slot.substitutionIds,
    onlyWeeks: slot.onlyWeeks,
    progression: slot.progression,
    choices: slot.choices,
    percentOf: slot.percentOf,
  );
}

/// As many warm-ups as [count]: the last ones are dropped, new ones repeat
/// the last warm-up there is.
Slot setWarmupCount(Slot slot, int count) {
  final warmups = SlotSets.of(slot).warmups;
  final wanted = count < 0 ? 0 : count;
  final template = warmups.lastOrNull ?? const PlannedSet(type: SetType.warmup);
  return withSets(
    slot,
    warmups: [
      ...warmups.take(wanted),
      for (var i = warmups.length; i < wanted; i++) template,
    ],
  );
}

/// One more working set, the same as the last one.
Slot addWorkingSet(Slot slot) {
  final working = SlotSets.of(slot).working;
  return withSets(
    slot,
    working: [...working, working.lastOrNull ?? const PlannedSet()],
  );
}

Slot updateWorkingSet(Slot slot, int index, PlannedSet set) => withSets(
  slot,
  working: [...SlotSets.of(slot).working]
    ..[index] = patchSet(set, const {'type': 'working'}),
);

Slot updateWarmup(Slot slot, int index, PlannedSet set) =>
    withSets(slot, warmups: [...SlotSets.of(slot).warmups]..[index] = set);

Slot removeWorkingSet(Slot slot, int index) =>
    withSets(slot, working: [...SlotSets.of(slot).working]..removeAt(index));

/// The same effort target on every working set; `null` leaves the whole
/// exercise without one.
Slot setRirOfAll(Slot slot, num? rir) => withSets(
  slot,
  working: [for (final set in SlotSets.of(slot).working) withRir(set, rir)],
);

/// The same rest after every working set.
Slot setRestOfAll(Slot slot, int? seconds) => withSets(
  slot,
  working: [
    for (final set in SlotSets.of(slot).working) withRest(set, seconds),
  ],
);

/// One more intensity set of [type] after the others. A second one of a
/// kind repeats the first; a first one starts from what that kind needs.
Slot addIntensitySet(Slot slot, SetType type) {
  assert(intensitySetTypes.contains(type), 'not an intensity set: $type');
  final intensity = SlotSets.of(slot).intensity;
  final same = intensity.where((set) => set.type == type).lastOrNull;
  return withSets(
    slot,
    intensity: [
      ...intensity,
      same ??
          switch (type) {
            SetType.drop => const PlannedSet(
              type: SetType.drop,
              weightChange: '-25%',
            ),
            SetType.hold => const PlannedSet(
              type: SetType.hold,
              holdSeconds: 30,
            ),
            _ => PlannedSet(type: type),
          },
    ],
  );
}

Slot updateIntensitySet(Slot slot, int index, PlannedSet set) =>
    withSets(slot, intensity: [...SlotSets.of(slot).intensity]..[index] = set);

Slot removeIntensitySet(Slot slot, int index) => withSets(
  slot,
  intensity: [...SlotSets.of(slot).intensity]..removeAt(index),
);

/// The slot's own note; nothing typed goes back to the exercise's note.
Slot withNote(Slot slot, String? note) => _patch(slot, 'note', note);

/// The exercise whose one-rep max the percentages count from; `null`, or
/// the slot's own, is the slot's exercise.
Slot withPercentOf(Slot slot, String? exerciseId) => applySlotPatch(slot, {
  'percentOf': exerciseId == slot.exerciseId ? null : exerciseId,
});

/// Rest guidance in words, e.g. `2-3 min`.
Slot withRestNote(Slot slot, String? note) => _patch(slot, 'restNote', note);

Slot withInputMode(Slot slot, SetInputMode mode) => applySlotPatch(slot, {
  'input': mode == SetInputMode.numeric ? null : mode.name,
});

/// Another exercise in the same slot. The id and the sets stay, so the
/// slot's log and its place in the plan stay too; the note, the
/// substitutions and whose maximum its percentages count from described
/// the old exercise and go.
Slot withExercise(
  Slot slot,
  String exerciseId, {
  SetInputMode inputMode = SetInputMode.numeric,
}) => applySlotPatch(slot, {
  'exercise': exerciseId,
  'note': null,
  'subs': null,
  'percentOf': null,
  'input': inputMode == SetInputMode.numeric ? null : inputMode.name,
});

Slot _patch(Slot slot, String field, String? text) {
  final trimmed = text?.trim() ?? '';
  return applySlotPatch(slot, {field: trimmed.isEmpty ? null : trimmed});
}
