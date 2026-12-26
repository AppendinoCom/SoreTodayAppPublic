import '../model/planned_set.dart';
import '../model/program.dart';
import '../model/routine.dart';
import '../model/workout.dart';
import '../program_resolver.dart';
import 'cardio.dart';
import '../workout_sheet.dart';
import 'cardio_block.dart';
import 'cardio_plan.dart';
import 'cardio_segment.dart';

/// One phase of a structured cardio session as planned, with what was
/// logged for it (`null`: not run) and the round of an interval set it is
/// in.
typedef CardioPhase = ({
  CardioSegment planned,
  LoggedSet? logged,
  ({int round, int rounds})? round,
});

/// The phases of a session planned as [planned] (in order: warm-ups first,
/// as a slot lists them) with [logged] beside each; `null` when the sets
/// are not a structured session (`segmentsOf`).
List<CardioPhase>? cardioPhasesOf(
  List<PlannedSet> planned,
  List<LoggedSet?> logged,
) {
  final segments = segmentsOf(planned);
  if (segments == null || logged.length != segments.length) return null;
  return [
    for (final (i, segment) in segments.indexed)
      (planned: segment, logged: logged[i], round: roundOf(segments, i)),
  ];
}

/// The phases of [exercise] read from [plan] (the plan a free workout
/// carries); `null` without one or when its slot is not a structured
/// session. Logged sets are matched to planned ones by kind and place, as
/// the workout screen does.
List<CardioPhase>? cardioPhasesOfPlan(Routine? plan, WorkoutExercise exercise) {
  final slot = plan?.slots.where((s) => s.id == exercise.slotId).firstOrNull;
  if (slot == null) return null;
  final counts = <SetType, int>{};
  final places = [
    for (final set in slot.sets)
      (set.type, counts.update(set.type, (n) => n + 1, ifAbsent: () => 0)),
  ];
  return cardioPhasesOf(slot.sets, [
    for (final (type, index) in places)
      exercise.sets
          .where((s) => s.type == type && s.index == index)
          .firstOrNull,
  ]);
}

/// The plan [workout] was done to: a free workout's own, or its program
/// day's as the program reads now; `null` when that is no longer known.
Routine? planOfWorkout(Map<String, Program> programs, Workout workout) {
  if (workout.plan case final plan?) return plan;
  final position = workout.position;
  final program = position == null ? null : programs[position.programId];
  if (position == null || program == null) return null;
  if (!program.days.any((day) => day.id == position.dayId)) return null;
  return resolveProgramDay(program, position.weekNumber, position.dayId);
}

/// How [workout] reads as cardio: whether every exercise done was cardio,
/// and how far its structured sessions got under [plan] (`null` without
/// any).
({bool isCardioOnly, CardioDone? done}) cardioOfWorkout(
  Workout workout,
  Routine? plan, {
  Set<String> distanceIds = const {},
}) {
  CardioDone? done;
  var any = false, onlyCardio = true;
  for (final exercise in workout.exercises) {
    if (exercise.sets.isEmpty) continue;
    any = true;
    onlyCardio = onlyCardio && isCardioExercise(exercise, distanceIds);
    if (cardioPhasesOfPlan(plan, exercise) case final phases?) {
      final one = CardioDone.of(phases);
      done = done == null ? one : done + one;
    }
  }
  return (isCardioOnly: any && onlyCardio, done: done);
}

/// The phases of [sheet]'s planned sets with what is logged of them;
/// `null` when they are not a structured session.
List<CardioPhase>? cardioPhasesOfSheet(ExerciseSheet sheet) {
  final lines = [
    for (final line in sheet.lines)
      if (!line.isExtra) line,
  ];
  final planned = [for (final line in lines) ?line.planned];
  if (planned.length != lines.length) return null;
  return cardioPhasesOf(planned, [for (final line in lines) line.logged]);
}

/// The phases of each block of a session, by their places in [phases]:
/// an interval set's work and rest parts together, every other block
/// alone. With [CardioBlock] to say which kind each is.
List<({CardioBlock block, List<int> places})> phaseBlocksOf(
  List<CardioPhase> phases,
) {
  var start = 0;
  return [
    for (final block in blocksOfSegments([for (final p in phases) p.planned]))
      () {
        final count = block.segments(1).length;
        final places = [for (var i = start; i < start + count; i++) i];
        start += count;
        return (block: block, places: places);
      }(),
  ];
}

/// How far a structured session got: its blocks done (every phase of the
/// block logged), the rounds of its interval sets done (a work part
/// logged), and the seconds logged against the seconds planned.
class CardioDone {
  const CardioDone({
    required this.blocksDone,
    required this.blocks,
    required this.roundsDone,
    required this.rounds,
    required this.doneSeconds,
    required this.plannedSeconds,
  });

  factory CardioDone.of(List<CardioPhase> phases) {
    final segments = [for (final p in phases) p.planned];
    var start = 0, blocksDone = 0, roundsDone = 0, rounds = 0;
    final blocks = blocksOfSegments(segments);
    for (final block in blocks) {
      final count = block.segments(1).length;
      final part = phases.sublist(start, start + count);
      if (part.every((p) => p.logged != null)) blocksDone++;
      if (block is IntervalBlock) {
        rounds += block.rounds;
        roundsDone += part
            .where(
              (p) => p.planned.kind != SegmentKind.recovery && p.logged != null,
            )
            .length;
      }
      start += count;
    }
    return CardioDone(
      blocksDone: blocksDone,
      blocks: blocks.length,
      roundsDone: roundsDone,
      rounds: rounds,
      doneSeconds: phases.fold(0, (sum, p) => sum + (p.logged?.seconds ?? 0)),
      plannedSeconds: phases.fold(
        0,
        (sum, p) => sum + p.planned.estimatedSeconds(),
      ),
    );
  }

  final int blocksDone;
  final int blocks;

  /// Over all interval sets; 0 of 0 when there are none.
  final int roundsDone;
  final int rounds;
  final int doneSeconds;
  final int plannedSeconds;

  /// Several sessions of one workout added up.
  CardioDone operator +(CardioDone other) => CardioDone(
    blocksDone: blocksDone + other.blocksDone,
    blocks: blocks + other.blocks,
    roundsDone: roundsDone + other.roundsDone,
    rounds: rounds + other.rounds,
    doneSeconds: doneSeconds + other.doneSeconds,
    plannedSeconds: plannedSeconds + other.plannedSeconds,
  );
}
