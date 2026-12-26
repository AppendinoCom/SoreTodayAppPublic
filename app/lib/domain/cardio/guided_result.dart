import 'package:collection/collection.dart';

import '../model/planned_set.dart';
import '../model/workout.dart';
import 'cardio_segment.dart';
import 'guided_intent.dart';
import 'target_range.dart';

/// How a guided session went: what it was for and how long the heart
/// rate stayed in range over its main parts (warm-up and cool-down
/// left out).
typedef GuidedResult = ({GuidedIntent intent, TimeInRange range});

/// The first guided session of [workout] that has a measured heart rate;
/// `null` without one. A logged set is matched to its planned segment by
/// its type and its index among the sets of that type.
GuidedResult? guidedResultOf(Workout workout) {
  for (final done in workout.exercises) {
    final planned =
        workout.plan?.slots
            .firstWhereOrNull((slot) => slot.id == done.slotId)
            ?.sets ??
        const <PlannedSet>[];
    final intent = planned.map((set) => set.cardio?.guide).nonNulls.firstOrNull;
    if (intent == null) continue;
    final range = timeInRange([
      for (final set in done.sets)
        if (_targetOf(planned, set) case final target?
            when target.kind != SegmentKind.warmup &&
                target.kind != SegmentKind.cooldown)
          (span: target.zoneSpan, zoneSeconds: set.cardio?.zoneSeconds),
    ]);
    if (range != null) return (intent: intent, range: range);
  }
  return null;
}

CardioTarget? _targetOf(List<PlannedSet> planned, LoggedSet set) =>
    planned.where((p) => p.type == set.type).elementAtOrNull(set.index)?.cardio;
