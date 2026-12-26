import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/program_resolver.dart';
import 'package:soretoday/domain/wellness/readiness_apply.dart';
import 'package:soretoday/domain/wellness/readiness_cardio_apply.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

const _tempo = Slot(
  id: 'run',
  exerciseId: 'running',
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
);

const _squat = Slot(
  id: 'squat',
  exerciseId: 'squat',
  sets: [PlannedSet(rir: 2), PlannedSet(rir: 2), PlannedSet(rir: 2)],
);

Routine _day(List<Slot> slots) => Routine(id: 'd', name: 'D', slots: slots);

List<int?> _seconds(Slot slot) => [for (final s in slot.sets) s.seconds];

List<int?> _efforts(Slot slot) => [for (final s in slot.sets) s.cardio?.effort];

/// Planned cardio on a `lighter` day as the applier eases it and *Undo*
/// puts it back (READINESS_PLAN.md §11.5, §11.3), on a program day
/// (patches) and on a free workout (its plan).
void main() {
  group('a program day', () {
    test('lighter eases the cardio slot through a patch and records it', () {
      final applied = applyReadiness(
        level: ReadinessEase.lighter,
        day: _day([_squat, _tempo]),
        free: false,
      );
      final run = applySlotPatch(_tempo, applied.patches!['run']);
      expect(_seconds(run), [480, 1260, 240]);
      expect(_efforts(run), [3, 5, 2]);
      expect(applied.mark.cardio.keys, ['run']);
      expect(applied.mark.patched, ['squat'], reason: 'lifts as before');
      expect(applied.patches!.keys, containsAll(['squat', 'run']));
    });

    test('Undo puts the day\'s own cardio back and drops the patch', () {
      final day = _day([_squat, _tempo]);
      final applied = applyReadiness(
        level: ReadinessEase.lighter,
        day: day,
        free: false,
      );
      // Through sync and back, as the stored mark travels.
      final mark = WorkoutReadiness.fromJson(
        jsonDecode(jsonEncode(applied.mark.toJson())),
      )!;
      final undone = undoneReadiness(
        mark: mark,
        day: day,
        free: false,
        patches: applied.patches!,
      );
      expect(undone.patches, isEmpty);
    });

    test('Undo keeps a patch the lifter had before', () {
      final day = _day([_tempo]);
      final own = {
        'run': <String, Object?>{'note': 'hilly'},
      };
      final applied = applyReadiness(
        level: ReadinessEase.lighter,
        day: day,
        free: false,
        patches: own,
      );
      expect(applied.patches!['run']!['note'], 'hilly');
      final undone = undoneReadiness(
        mark: applied.mark,
        day: day,
        free: false,
        patches: applied.patches!,
      );
      expect(undone.patches, own);
    });
  });

  group('a free workout', () {
    test('lighter eases the cardio in the plan it carries', () {
      final applied = applyReadiness(
        level: ReadinessEase.lighter,
        day: _day([_squat, _tempo]),
        free: true,
      );
      final run = applied.plan!.slots[1];
      expect(_seconds(run), [480, 1260, 240]);
      expect(applied.plan!.slots[0].sets.first.rir, 3);
      expect(applied.patches, isNull);
    });

    test('Undo puts the planned cardio back', () {
      final applied = applyReadiness(
        level: ReadinessEase.lighter,
        day: _day([_squat, _tempo]),
        free: true,
      );
      final undone = undoneReadiness(
        mark: applied.mark,
        day: applied.plan!,
        free: true,
      );
      final run = undone.plan!.slots[1];
      expect(_seconds(run), [480, 1680, 240]);
      expect(_efforts(run), [3, 7, 2]);
      expect(undone.plan!.slots[0].sets.first.rir, 2);
    });
  });

  test('cardio only: the cardio is eased, no lift is cut or patched', () {
    final applied = applyReadiness(
      level: ReadinessEase.lighter,
      day: _day([_squat, _tempo]),
      free: true,
      cardioOnly: true,
    );
    expect(applied.removals, isEmpty);
    expect(applied.mark.removed, isEmpty);
    expect(applied.mark.patched, isEmpty);
    expect(applied.plan!.slots[0].sets.first.rir, 2);
    expect(_seconds(applied.plan!.slots[1]), [480, 1260, 240]);
    expect(easedCardioOnly(applied.mark), isTrue);
  });

  test('hold leaves the cardio as planned', () {
    final applied = applyReadiness(
      level: ReadinessEase.hold,
      day: _day([_tempo]),
      free: false,
    );
    expect(applied.patches, isNull);
    expect(applied.mark.cardio, isEmpty);
  });

  test('a cardio slot that stays (12 min easy) is not recorded', () {
    const easy = Slot(
      id: 'walk',
      exerciseId: 'walk',
      inputMode: SetInputMode.distance,
      sets: [
        PlannedSet(
          seconds: 720,
          cardio: CardioTarget(kind: SegmentKind.steady, effort: 4),
        ),
      ],
    );
    final eased = easeCardio(day: _day([easy]), free: true);
    expect(eased.before, isEmpty);
    expect(eased.plan, isNull);
  });
}
