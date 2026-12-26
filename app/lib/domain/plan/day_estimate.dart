import 'dart:math';

import '../cardio/cardio_segment.dart';
import '../model/planned_set.dart';
import '../model/routine.dart';
import '../model/slot.dart';

/// Seconds a set takes to do, by kind, when the plan does not say.
const _workSeconds = {
  SetType.warmup: 30,
  SetType.working: 45,
  SetType.drop: 30,
  SetType.partial: 20,
  SetType.hold: 30,
  SetType.myoRep: 20,
  SetType.extension: 30,
};

/// Rest after a set, by kind, when the plan does not say. Set extensions
/// follow their working set with barely a breath.
const _restSeconds = {
  SetType.warmup: 30,
  SetType.working: 120,
  SetType.drop: 10,
  SetType.partial: 0,
  SetType.hold: 0,
  SetType.myoRep: 15,
  SetType.extension: 15,
};

/// Changing stations and setting up, per exercise.
const _setupSeconds = 60;

/// Seconds a set takes to do. A part of a cardio session lasts as long as
/// it says, or as its distance takes at its pace.
int _workOf(PlannedSet set) {
  final part = CardioSegment(
    target: set.cardio ?? const CardioTarget(kind: SegmentKind.work, effort: 5),
    seconds: set.seconds,
    meters: set.meters,
  );
  if (set.cardio != null) return part.estimatedSeconds();
  return set.holdSeconds ??
      set.seconds ??
      max(_workSeconds[set.type]!, part.estimatedSeconds());
}

/// Rest after a set. The parts of a cardio session follow one another: a
/// recovery is a part of its own.
int _restOf(PlannedSet set) =>
    set.restSeconds ?? (set.cardio != null ? 0 : _restSeconds[set.type]!);

/// Seconds one slot takes: setting up, every set and its rest.
int estimateSlotSeconds(Slot slot) => slot.sets.fold(
  _setupSeconds,
  (sum, set) => sum + _workOf(set) + _restOf(set),
);

/// Seconds a day takes: the sum of its slots.
int estimateDaySeconds(Routine day) =>
    day.slots.fold(0, (sum, slot) => sum + estimateSlotSeconds(slot));

/// Roughly how long a day takes, in minutes rounded to five: every set
/// with its rest plus the setup of each exercise. `0` for a rest day.
int estimateDayMinutes(Routine day) {
  if (day.isRest) return 0;
  final minutes = (estimateDaySeconds(day) / 60 / 5).round() * 5;
  return minutes < 5 ? 5 : minutes;
}

/// Sets of a day that count as work: everything but warm-ups and the parts
/// of a cardio session, which are not sets.
int countWorkSets(Routine day) => day.slots
    .expand((slot) => slot.sets)
    .where((set) => set.type != SetType.warmup && set.cardio == null)
    .length;
