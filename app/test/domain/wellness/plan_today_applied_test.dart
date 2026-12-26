import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';
import 'package:soretoday/domain/wellness/eased_cardio.dart';
import 'package:soretoday/domain/wellness/plan_as_applied.dart';
import 'package:soretoday/domain/wellness/readiness_advice.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

const _exercises = {
  'squat': Exercise(id: 'squat', name: 'Squat', primaryMuscles: [Muscle.quads]),
  'run': Exercise(
    id: 'run',
    name: 'Treadmill',
    inputMode: SetInputMode.distance,
  ),
};

/// Squat 4 × RIR 1 (all hard sets) and a 40 min tempo run.
const _plan = Routine(
  id: 'd',
  name: 'Lower',
  slots: [
    Slot(
      id: 'squat',
      exerciseId: 'squat',
      sets: [
        PlannedSet(type: SetType.warmup),
        PlannedSet(rir: 1),
        PlannedSet(rir: 1),
        PlannedSet(rir: 1),
        PlannedSet(rir: 1),
      ],
    ),
    Slot(
      id: 'run',
      exerciseId: 'run',
      inputMode: SetInputMode.distance,
      sets: [
        PlannedSet(
          type: SetType.warmup,
          seconds: 480,
          cardio: CardioTarget(kind: SegmentKind.warmup, effort: 3),
        ),
        PlannedSet(
          seconds: 1680,
          cardio: CardioTarget(kind: SegmentKind.work, effort: 7),
        ),
        PlannedSet(
          seconds: 240,
          cardio: CardioTarget(kind: SegmentKind.cooldown, effort: 2),
        ),
      ],
    ),
  ],
);

/// The plan's expected Strain counts the plan as the day's answer applies
/// it, before the workout starts (READINESS_PLAN.md §11.5).
void main() {
  // Zones: warm-up 1 (0.4), tempo 4 (1.6), cool-down 1 (0.4).
  const cardioPlanned = 8 * 0.4 + 28 * 1.6 + 4 * 0.4;
  // Eased: 8 at zone 1, 21 at zone 2 (0.6), 4 at zone 1.
  const cardioEased = 8 * 0.4 + 21 * 0.6 + 4 * 0.4;

  test('as planned and hold: the full plan', () {
    for (final ease in [ReadinessEase.none, ReadinessEase.hold]) {
      expect(
        plannedLoadOf(planAsApplied(_plan, ease), _exercises),
        closeTo(4 * 3 + cardioPlanned, 1e-9),
        reason: ease.name,
      );
    }
  });

  test('lighter: one set fewer, one more rep in reserve, eased cardio', () {
    final applied = planAsApplied(_plan, ReadinessEase.lighter);
    final squat = applied.slots.first;
    expect(squat.sets.where((s) => s.type == SetType.working), hasLength(3));
    expect(squat.sets.where((s) => s.type == SetType.warmup), hasLength(1));
    expect(squat.sets.last.rir, 2);
    expect(
      plannedLoadOf(applied, _exercises),
      closeTo(3 * 3 + cardioEased, 1e-9),
    );
  });

  test('cardio only: the lifts count in full, the cardio eased', () {
    expect(
      plannedLoadOf(
        planAsApplied(_plan, ReadinessEase.lighter, cardioOnly: true),
        _exercises,
      ),
      closeTo(4 * 3 + cardioEased, 1e-9),
    );
  });

  group('a week-plan cardio item', () {
    const tempo = CardioItem(
      type: CardioSessionType.tempo,
      modality: CardioModality.treadmill,
    );

    test('is eased below what the plan counts', () {
      final eased = easedCardioLoad(tempo, 40)!;
      expect(eased, lessThan(plannedCardioLoad(40)));
      expect(eased, greaterThan(0));
    });

    test('built from blocks is eased from its blocks', () {
      const target = CardioTarget(kind: SegmentKind.steady, effort: 6);
      const built = CardioItem(
        type: CardioSessionType.tempo,
        modality: CardioModality.treadmill,
        segments: [CardioSegment(target: target, seconds: 2400)],
      );
      final eased = easedCardio(built.segments)!;
      expect(easedCardioLoad(built, 40), segmentsLoad(eased));
      expect(easedCardioLoad(built, 40), isNot(easedCardioLoad(tempo, 40)));
    });

    test('a recovery walk or nothing known counts as planned', () {
      const walk = CardioItem(
        type: CardioSessionType.recoveryWalk,
        modality: CardioModality.walk,
      );
      expect(easedCardioLoad(walk, 30), isNull);
      expect(easedCardioLoad(null, 30), isNull);
    });

    test('the block after lifting is shortened at zone 2', () {
      expect(easedBlockLoad(20), closeTo(15 * 0.6, 1e-9));
      expect(easedBlockLoad(10), closeTo(10 * 0.6, 1e-9));
    });
  });
}
