import '../library/muscles.dart';
import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/routine.dart';
import '../week_plan/calendar_day.dart';
import 'planned_session.dart';
import 'program_proposals.dart';

/// How a program day is made lighter once the lifter accepted it: on the
/// lifts of [part] one working set fewer (a milder day before a key
/// activity), or on every lift [share] of the working sets (a taper
/// before a race), or one working set fewer on every lift with at least
/// [oneFewerFrom] (a Low Readiness day, docs/WELLNESS.md §3.4). Weights
/// and reps stay as the program has them.
class Lighter {
  const Lighter.milder(ProtectedPart this.part)
    : share = 1,
      oneFewerFrom = null;
  const Lighter.taper(this.share) : part = null, oneFewerFrom = null;
  const Lighter.oneFewer(int this.oneFewerFrom) : part = null, share = 1;

  final ProtectedPart? part;
  final double share;
  final int? oneFewerFrom;
}

/// What an accepted proposal of [activity] about [day] makes lighter: a
/// milder day for the part it loads when [day] is within its protected
/// hours, else a race's taper; `null` when neither applies.
Lighter? lighterFor(PlannedSession activity, CalendarDay day) {
  final part = partOf(activity);
  if (part != null && isProtecting(activity, day)) return Lighter.milder(part);
  if (activity.importance != ActivityImportance.race) return null;
  final share = taperShare(day.daysUntil(activity.day));
  return share < 1 ? Lighter.taper(share) : null;
}

/// The working sets to take out of each slot of [day] (by slot id, with
/// the slot's exercise), the last ones first: [lighter] says which and how
/// many. A lift keeps one working set at least.
Map<String, ({String exerciseId, List<int> removed})> lighterRemovals(
  Routine day,
  Map<String, Exercise> exercises,
  Lighter lighter,
) {
  final out = <String, ({String exerciseId, List<int> removed})>{};
  for (final slot in day.slots) {
    final working = slot.sets.where((s) => s.type == SetType.working).length;
    if (working <= 1) continue;
    final part = lighter.part;
    final from = lighter.oneFewerFrom;
    final int keep;
    if (from != null) {
      if (working < from) continue;
      keep = working - 1;
    } else if (part != null) {
      if (!_works(exercises[slot.exerciseId], part)) continue;
      keep = working - 1;
    } else {
      final cut = (working * lighter.share).round();
      keep = cut < 1 ? 1 : cut;
    }
    if (keep >= working) continue;
    out[slot.id] = (
      exerciseId: slot.exerciseId,
      removed: [for (var i = keep; i < working; i++) i],
    );
  }
  return out;
}

/// Whether [exercise] works [part] first of all.
bool _works(Exercise? exercise, ProtectedPart part) {
  final primary = exercise?.primaryMuscles ?? const <String>[];
  return primary.any(
    (m) => switch (muscleRegionOf(m)) {
      MuscleRegion.legs => part == ProtectedPart.legs,
      MuscleRegion.back ||
      MuscleRegion.shoulders => part == ProtectedPart.upper,
      _ => false,
    },
  );
}
