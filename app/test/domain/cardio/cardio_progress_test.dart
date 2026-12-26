import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_block.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/cardio/cardio_plan.dart';
import 'package:soretoday/domain/cardio/cardio_progress.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_template.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/workout_sheet/workout_summary.dart';

final _at = DateTime(2026, 12, 21, 7);

/// Warm-up 5:00, 30:00 zone 2, 7 × 0:30 / 0:30, cool-down 5:00: the
/// owner's session, 44:30 planned.
List<PlannedSet> owners() => plannedSetsOf(
  segmentsOfBlocks([
    newStepBlock(SegmentKind.warmup),
    StepBlock(
      CardioSegment(
        seconds: 1800,
        target: zoneTarget(SegmentKind.steady, 2, 2),
      ),
    ),
    newIntervalBlock().copyWith(rounds: 7),
    newStepBlock(SegmentKind.cooldown),
  ]),
);

LoggedSet _done(SetType type, int index, int seconds, {int? heart}) =>
    LoggedSet(
      type: type,
      index: index,
      loggedAt: _at,
      seconds: seconds,
      meters: 100,
      cardio: heart == null ? null : CardioMetrics(heartRate: heart),
    );

/// The first [count] phases of [planned] logged as planned.
List<LoggedSet?> _ran(List<PlannedSet> planned, int count) {
  final counts = <SetType, int>{};
  return [
    for (final (i, set) in planned.indexed)
      () {
        final index = counts.update(set.type, (n) => n + 1, ifAbsent: () => 0);
        return i < count ? _done(set.type, index, set.seconds ?? 0) : null;
      }(),
  ];
}

void main() {
  test('the owner\'s session plans 46:30 over four blocks', () {
    final planned = owners();
    final phases = cardioPhasesOf(planned, _ran(planned, 0))!;
    final done = CardioDone.of(phases);
    expect(done.blocks, 4);
    expect(done.rounds, 7);
    expect(done.plannedSeconds, 46 * 60 + 30);
    expect(done.blocksDone, 0);
  });

  test('blocks count once all their phases are run; rounds by work', () {
    final planned = owners();
    // Warm-up, steady, then work, rest, work: two rounds of seven.
    final phases = cardioPhasesOf(planned, _ran(planned, 5))!;
    final done = CardioDone.of(phases);
    expect(done.blocksDone, 2);
    expect(done.roundsDone, 2);
    expect(done.doneSeconds, 300 + 1800 + 30 + 30 + 30);
    expect(phases[3].round, (round: 1, rounds: 7));
    expect(phases[4].round, (round: 2, rounds: 7));
  });

  test('sets that are not a structured session have no phases', () {
    final sets = [const PlannedSet(type: SetType.working, seconds: 1200)];
    expect(cardioPhasesOf(sets, [null]), isNull);
  });

  test('a past workout finds its phases in the plan it carries', () {
    final planned = owners();
    final slot = Slot(
      id: 's1',
      exerciseId: 'treadmill',
      sets: planned,
      inputMode: SetInputMode.distance,
    );
    final logged = WorkoutExercise(
      exerciseId: 'treadmill',
      slotId: 's1',
      sets: [for (final set in _ran(planned, 3)) ?set],
    );
    final workout = Workout(
      id: 'w',
      startedAt: _at,
      plan: Routine(id: 'r', name: 'Run', slots: [slot]),
      exercises: [logged],
    );
    final phases = cardioPhasesOfPlan(planOfWorkout(const {}, workout), logged);
    expect(phases, hasLength(planned.length));
    expect(phases!.where((p) => p.logged != null), hasLength(3));
    final cardio = cardioOfWorkout(
      workout,
      workout.plan,
      distanceIds: const {'treadmill'},
    );
    expect(cardio.isCardioOnly, isTrue);
    expect(cardio.done?.blocksDone, 2);
  });

  group('summary of cardio alone', () {
    Workout run({List<WorkoutExercise> more = const []}) => Workout(
      id: 'w',
      startedAt: _at,
      completedAt: _at.add(const Duration(minutes: 45)),
      exercises: [
        WorkoutExercise(
          exerciseId: 'treadmill',
          sets: [
            _done(SetType.working, 0, 600, heart: 120),
            _done(SetType.working, 1, 200, heart: 160),
          ],
        ),
        ...more,
      ],
    );

    test('counts no lifted sets and reads as cardio only', () {
      final summary = WorkoutSummary.of(
        run(),
        now: _at,
        distanceIds: const {'treadmill'},
      );
      expect(summary.isCardioOnly, isTrue);
      expect(summary.setCount, 0);
      expect(summary.isWarmupOnly, isFalse);
      expect(summary.cardio.seconds, 800);
    });

    test('the heart rate is averaged by time', () {
      final totals = CardioTotals.ofWorkout(
        run(),
        distanceIds: const {'treadmill'},
      );
      expect(totals.heartRate, 130);
    });

    test('a workout with lifting counts the lifted sets only', () {
      final summary = WorkoutSummary.of(
        run(
          more: [
            WorkoutExercise(
              exerciseId: 'squat',
              sets: [
                LoggedSet(
                  type: SetType.working,
                  index: 0,
                  loggedAt: _at,
                  weight: 100,
                  reps: 5,
                ),
              ],
            ),
          ],
        ),
        now: _at,
        distanceIds: const {'treadmill'},
      );
      expect(summary.isCardioOnly, isFalse);
      expect(summary.setCount, 1);
      expect(summary.exerciseCount, 2);
      expect(summary.volume, 500);
    });
  });
}
