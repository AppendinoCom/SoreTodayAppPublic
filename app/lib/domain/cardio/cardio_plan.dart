import '../model/planned_set.dart';
import '../model/routine.dart';
import '../model/slot.dart';
import 'cardio_block.dart';
import 'cardio_segment.dart';
import 'cardio_session.dart';
import 'cardio_template.dart';

/// [session] as a slot of a plan: one planned set per segment, in order,
/// each with its time or distance target and its [CardioTarget]. The
/// warm-up is a warm-up set; every other segment a working set, so the
/// sets keep the segments' order on the workout screen.
Slot cardioSlot(
  CardioSession session, {
  required String id,
  required String exerciseId,
}) => Slot(
  id: id,
  exerciseId: exerciseId,
  inputMode: SetInputMode.distance,
  sets: plannedSetsOf(session.segments),
);

/// [segments] as the planned sets of a slot, warm-ups first.
List<PlannedSet> plannedSetsOf(List<CardioSegment> segments) => [
  for (final segment in _warmupsFirst(segments))
    PlannedSet(
      type: segment.kind == SegmentKind.warmup
          ? SetType.warmup
          : SetType.working,
      seconds: segment.seconds,
      meters: segment.meters,
      cardio: segment.target,
    ),
];

/// The blocks a cardio slot's [sets] make for the builder: a structured
/// session read back as it was built; plain sets of time or distance each
/// a part at zone 2 (a warm-up set a warm-up), so an older plan opens
/// too. A set with neither time nor distance gets 10 minutes.
List<CardioBlock> blocksOfSets(List<PlannedSet> sets) {
  final segments = segmentsOf(sets);
  if (segments != null) return blocksOfSegments(segments);
  return [
    for (final set in sets)
      StepBlock(
        CardioSegment(
          seconds: set.seconds ?? (set.meters == null ? 600 : null),
          meters: set.meters,
          target:
              set.cardio ??
              zoneTarget(
                set.type == SetType.warmup
                    ? SegmentKind.warmup
                    : SegmentKind.steady,
                2,
                2,
              ),
        ),
      ),
  ];
}

/// [slot] with its sets replaced by the session [blocks] make; the rest
/// of the slot (notes, weeks, substitutions) stays.
Slot slotWithBlocks(Slot slot, List<CardioBlock> blocks) {
  final fresh = Slot(
    id: slot.id,
    exerciseId: slot.exerciseId,
    inputMode: SetInputMode.distance,
    sets: plannedSetsOf(segmentsOfBlocks(blocks)),
  ).toJson();
  const groups = ['warmups', 'sets', 'extensions'];
  return Slot.fromJson({
    for (final MapEntry(:key, :value) in slot.toJson().entries)
      if (!groups.contains(key)) key: value,
    for (final key in groups)
      if (fresh[key] != null) key: fresh[key],
  });
}

/// The template a built session [blocks] read as: the guided intent its
/// parts carry, else custom.
CardioTemplate templateOfBlocks(List<CardioBlock> blocks) {
  for (final s in segmentsOfBlocks(blocks)) {
    if (s.target.guide case final intent?) {
      return CardioTemplate.ofIntent(intent);
    }
  }
  return CardioTemplate.custom;
}

/// Warm-ups lead: a plan lists its warm-up sets before the others.
List<CardioSegment> _warmupsFirst(List<CardioSegment> segments) => [
  ...segments.where((s) => s.kind == SegmentKind.warmup),
  ...segments.where((s) => s.kind != SegmentKind.warmup),
];

/// A plan of its own for a workout that is just [session].
Routine cardioRoutine(
  CardioSession session, {
  required String id,
  required String name,
  required String exerciseId,
}) => Routine(
  id: id,
  name: name,
  slots: [cardioSlot(session, id: '$id-cardio', exerciseId: exerciseId)],
);

/// The segments of [sets] when they make up a structured session: at
/// least two sets, every one with a cardio target. `null` otherwise, for
/// a plain cardio exercise of a few sets.
List<CardioSegment>? segmentsOf(List<PlannedSet> sets) {
  if (sets.length < 2 || sets.any((set) => set.cardio == null)) return null;
  return [
    for (final set in sets)
      CardioSegment(
        seconds: set.seconds,
        meters: set.meters,
        target: set.cardio!,
      ),
  ];
}

/// Whether [segments] are a beginner's run/walk: its "hard" parts are
/// runs at a moderate effort between walks, read as run and walk.
bool isRunWalkPlan(List<CardioSegment> segments) {
  final work = segments.where((s) => s.kind == SegmentKind.work);
  return work.isNotEmpty && work.every((s) => s.target.effort <= 5);
}
