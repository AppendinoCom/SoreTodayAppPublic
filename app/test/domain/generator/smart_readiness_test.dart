import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_conditioning.dart';
import 'package:soretoday/domain/generator/ahead_plan.dart';
import 'package:soretoday/domain/generator/conditioning.dart';
import 'package:soretoday/domain/generator/smart_readiness.dart';
import 'package:soretoday/domain/generator/smart_workout.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/readiness_apply.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

import 'smart_support.dart';

const _lighter = ReadinessAdjustment(
  level: ReadinessEase.lighter,
  band: ReadinessBand.low,
  score: 28,
);
const _hold = ReadinessAdjustment(
  level: ReadinessEase.hold,
  band: ReadinessBand.moderate,
  score: 48,
);

List<int> _sets(SmartWorkout workout) => [
  for (final slot in workout.routine.slots) workingSetsOf(slot),
];

LiftSets _lift(int sets, {bool small = false, int? ahead}) =>
    (own: sets, ahead: ahead ?? sets, small: small);

/// A Smart workout on a Readiness day: the worked examples of
/// READINESS_PLAN.md §11.6 that concern the generator (the two soreness
/// rows are slice 1's `soreness_counted_once_test.dart`).
void main() {
  group('the lighter cut', () {
    test('4, 3, 3, 3, 2 with the last two small: 3, 3, 2, 2, 2', () {
      expect(
        lighterSetCounts([
          _lift(4),
          _lift(3),
          _lift(3),
          _lift(3, small: true),
          _lift(2, small: true),
        ]),
        [3, 3, 2, 2, 2],
      );
    });

    test('never under two: 2, 2, 2 stays', () {
      expect(lighterSetCounts([_lift(2), _lift(2), _lift(2)]), [2, 2, 2]);
    });

    test('a tie goes to the later lift, not the leading one twice', () {
      expect(
        lighterSetCounts([_lift(3), _lift(3), _lift(3), _lift(3), _lift(3)]),
        [3, 3, 2, 2, 2],
      );
      expect(lighterSetCounts([_lift(4), _lift(4)]), [3, 3]);
    });

    test('ahead and Readiness: the smaller count, not both cuts', () {
      // Legs spared 4 → 3 by the plans ahead, and lighter 4 → 3.
      expect(lighterSetCounts([_lift(4, ahead: 3), _lift(3), _lift(3)]), [
        3,
        3,
        2,
      ]);
    });

    test('a race taper keeps its own floor of one set', () {
      expect(lighterSetCounts([_lift(3, ahead: 1), _lift(3, ahead: 1)]), [
        1,
        1,
      ]);
    });
  });

  group('the generator', () {
    test('lighter keeps the muscles and exercises and cuts the sets', () {
      final usual = smart();
      final low = smart(readiness: _lighter);
      expect(idsOf(low), idsOf(usual));
      expect(
        [for (final p in low.picks) p.muscle],
        [for (final p in usual.picks) p.muscle],
      );
      expect(low.workSets, (usual.workSets * 0.8).round());
      expect(low.uncutWorkSets, usual.workSets);
      for (final (index, slot) in low.routine.slots.indexed) {
        expect(workingSetsOf(slot), greaterThanOrEqualTo(2));
        expect(
          low.cutAt(index),
          workingSetsOf(usual.routine.slots[index]) - workingSetsOf(slot),
        );
      }
    });

    test('not refilled: a 55 min session is shorter and gets no lift', () {
      final usual = smart(minutes: 55);
      final low = smart(minutes: 55, readiness: _lighter);
      expect(idsOf(low), idsOf(usual));
      expect(low.estimatedMinutes, lessThan(usual.estimatedMinutes));
      expect(low.estimatedMinutes, lessThan(55));
      expect(low.uncutEstimatedMinutes, usual.estimatedMinutes);
    });

    test('hold changes no set; lighter adds a rep in reserve with RIR', () {
      const rir = TrainingProfile(prescribeRir: true);
      final usual = smart(profile: rir);
      expect(_sets(smart(profile: rir, readiness: _hold)), _sets(usual));
      final low = smart(profile: rir, readiness: _lighter);
      for (final (index, slot) in low.routine.slots.indexed) {
        final before = usual.routine.slots[index].sets.firstWhere(
          (s) => s.type == SetType.working,
        );
        final after = slot.sets.firstWhere((s) => s.type == SetType.working);
        expect(after.rir, before.rir! + 1);
      }
      expect(low.readiness.patched, [
        for (final slot in low.routine.slots) slot.id,
      ]);
      // Without RIR targets none is added.
      expect(smart(readiness: _lighter).readiness.patched, isEmpty);
    });

    test('ahead and Readiness: a spared lift keeps the smaller count', () {
      const spared = AheadAdjustment(legs: 0.6, upper: 0.6);
      final aheadOnly = smart(ahead: spared, minutes: 90);
      final both = smart(ahead: spared, minutes: 90, readiness: _lighter);
      expect(idsOf(both), idsOf(aheadOnly));
      final own = smart(minutes: 90, ahead: spared, readiness: _lighter);
      for (final (index, sets) in _sets(both).indexed) {
        // Never both cuts: at most one under the plans ahead's count.
        expect(sets, lessThanOrEqualTo(_sets(aheadOnly)[index]));
        expect(sets, greaterThanOrEqualTo(_sets(aheadOnly)[index] - 1));
        expect(sets, _sets(own)[index]);
      }
      expect(both.workSets, lessThan(aheadOnly.workSets + 1));
    });

    test('rest tomorrow and Low: the extra set goes, then the Low cut', () {
      Slot lift(String id, int sets) => Slot(
        id: id,
        exerciseId: id,
        sets: [for (var i = 0; i < sets; i++) const PlannedSet()],
      );
      // `harder` gave the first two lifts a fourth set (3 → 4).
      final cut = lighterSlots(
        slots: [lift('a', 4), lift('b', 4), lift('c', 3), lift('d', 3)],
        small: [false, false, false, false],
        raw: {'a': 3, 'b': 3, 'c': 3, 'd': 3},
        aheadOnly: {'a': 3, 'b': 3, 'c': 3, 'd': 3},
        adjustment: _lighter,
      );
      // 12 × 0.8 = 10 (9.6): 3, 3, 2, 2, never the extra set.
      expect([for (final slot in cut.slots) workingSetsOf(slot)], [3, 3, 2, 2]);
      expect(cut.readiness.uncut, {'a': 4, 'b': 4, 'c': 3, 'd': 3});
    });

    test('rest tomorrow and Low, generated: as Low alone', () {
      const harder = AheadAdjustment(harder: true);
      final low = smart(minutes: 90, readiness: _lighter);
      final both = smart(minutes: 90, ahead: harder, readiness: _lighter);
      expect(idsOf(both), idsOf(low));
      expect(_sets(both), _sets(low));
    });

    test('rest tomorrow and hold: the extra sets stay, nothing is cut', () {
      const harder = AheadAdjustment(harder: true);
      final usual = smart(minutes: 90);
      final more = smart(minutes: 90, ahead: harder);
      final held = smart(minutes: 90, ahead: harder, readiness: _hold);
      expect(idsOf(held), idsOf(more));
      expect(_sets(held), _sets(more));
      expect(held.workSets, greaterThanOrEqualTo(usual.workSets));
      expect(held.readiness.uncut, isEmpty);
    });

    test('weights held where the progression would raise them', () {
      final first = smart(minutes: 45);
      final pick = first.picks.first;
      final reps = first.routine.slots.first.sets
          .firstWhere((s) => s.type == SetType.working)
          .reps!;
      // Every set at the top of the range: the rule steps up.
      final log = <Workout>[
        trained(pick.exercise.id, 4, [
          for (var i = 0; i < 3; i++) (60, reps.max!),
        ]),
      ];
      final usual = smart(minutes: 45, workouts: log);
      final index = usual.picks.indexWhere(
        (p) => p.exercise.id == pick.exercise.id,
      );
      expect(index, isNonNegative);
      final up = usual.picks[index].load!;
      expect(up.kilograms, greaterThan(60));
      expect(up.held, isFalse);
      final held = smart(minutes: 45, workouts: log, readiness: _hold);
      expect(held.picks[index].load!.kilograms, 60);
      expect(held.picks[index].load!.held, isTrue);
      // Lighter, no RIR targets: about 95 % of the held weight.
      final low = smart(minutes: 45, workouts: log, readiness: _lighter);
      expect(low.picks[index].load!.kilograms, 57.5);
    });
  });

  group('the cardio block', () {
    const fatLoss = TrainingProfile(goal: TrainingGoal.loseFat);

    test('a finisher of 15 min on a Low day: zone 2, 10 min', () {
      final usual = smart(
        profile: fatLoss,
        conditioning: const CardioConditioning(),
        cardio: CardioBlockChoice.finisher,
      );
      expect(usual.conditioning!.placement, CardioBlockPlacement.finisher);
      expect(usual.conditioning!.minutes, greaterThan(10));
      final low = smart(
        profile: fatLoss,
        conditioning: const CardioConditioning(),
        cardio: CardioBlockChoice.finisher,
        readiness: _lighter,
      );
      expect(low.conditioning!.placement, CardioBlockPlacement.zone2);
      expect(low.conditioning!.minutes, 10);
      expect(low.conditioning!.exerciseId, usual.conditioning!.exerciseId);
      expect(low.readiness.blockBefore!.minutes, usual.conditioning!.minutes);
      // Hold keeps the cardio as planned.
      final held = smart(
        profile: fatLoss,
        conditioning: const CardioConditioning(),
        cardio: CardioBlockChoice.finisher,
        readiness: _hold,
      );
      expect(held.conditioning!.placement, CardioBlockPlacement.finisher);
    });

    test('a warm-up stays; none stays none', () {
      final warmUp = smart(
        conditioning: const CardioConditioning(),
        cardio: CardioBlockChoice.warmUp,
        readiness: _lighter,
      );
      expect(warmUp.conditioning!.placement, CardioBlockPlacement.warmUp);
      expect(warmUp.readiness.blockBefore, isNull);
      final none = smart(
        profile: fatLoss,
        conditioning: const CardioConditioning(),
        cardio: CardioBlockChoice.none,
        readiness: _lighter,
      );
      expect(none.conditioning, isNull);
    });

    test('cardio takes the easier: the plans ahead say none, no block', () {
      const noBlock = AheadAdjustment(
        legs: 0.6,
        cardio: CardioBlockChoice.none,
      );
      final low = smart(
        profile: fatLoss,
        conditioning: const CardioConditioning(),
        ahead: noBlock,
        readiness: _lighter,
      );
      expect(low.conditioning, isNull);
    });

    test('the plans ahead ask zone 2: at most 10 min', () {
      const zone2 = AheadAdjustment(legs: 0.6, cardio: CardioBlockChoice.zone2);
      final low = smart(
        minutes: 75,
        profile: fatLoss,
        conditioning: const CardioConditioning(),
        ahead: zone2,
        readiness: _lighter,
      );
      expect(low.conditioning!.placement, CardioBlockPlacement.zone2);
      expect(low.conditioning!.minutes, lessThanOrEqualTo(10));
    });
  });

  group('the started workout', () {
    test('starts uncut with the cut sets removed and a mark; Undo puts '
        'the RIR and the block back', () {
      final low = smart(
        profile: const TrainingProfile(
          goal: TrainingGoal.loseFat,
          prescribeRir: true,
        ),
        conditioning: const CardioConditioning(),
        cardio: CardioBlockChoice.finisher,
        readiness: _lighter,
      );
      final start = smartStartOf(low.planToStart('Smart'), low.readiness);
      final mark = start.mark!;
      expect(mark.level, ReadinessEase.lighter);
      expect(mark.score, 28);
      expect(mark.removed, start.removed);
      expect(mark.removed, isNotEmpty);
      for (final MapEntry(key: id, value: removed) in mark.removed.entries) {
        final slot = start.plan.slots.firstWhere((s) => s.id == id);
        expect(workingSetsOf(slot), low.readiness.uncut[id]);
        final kept = workingSetsOf(
          low.routine.slots.firstWhere((s) => s.id == id),
        );
        expect(removed, [
          for (var i = kept; i < low.readiness.uncut[id]!; i++) i,
        ]);
      }
      expect(mark.patched, low.readiness.patched);
      expect(mark.cardio.keys, ['conditioning']);
      final undone = undoneReadiness(mark: mark, day: start.plan, free: true);
      final block = undone.plan!.slots.firstWhere(
        (s) => s.id == 'conditioning',
      );
      expect(
        block.toJson()['sets'],
        low.readiness.blockBefore!.slot!.toJson()['sets'],
      );
      final lift = undone.plan!.slots.first;
      final uncut = smart(
        profile: const TrainingProfile(
          goal: TrainingGoal.loseFat,
          prescribeRir: true,
        ),
        conditioning: const CardioConditioning(),
        cardio: CardioBlockChoice.finisher,
      ).routine.slots.first;
      expect(
        lift.sets.where((s) => s.type == SetType.working).map((s) => s.rir),
        uncut.sets.where((s) => s.type == SetType.working).map((s) => s.rir),
      );
    });

    test('hold starts as it is, with the mark alone', () {
      final held = smart(readiness: _hold);
      final start = smartStartOf(held.planToStart('Smart'), held.readiness);
      expect(start.mark!.level, ReadinessEase.hold);
      expect(start.removed, isEmpty);
      expect(start.plan.slots.length, held.routine.slots.length);
    });

    test('an ordinary day has no mark', () {
      final usual = smart();
      expect(
        smartStartOf(usual.planToStart('S'), usual.readiness).mark,
        isNull,
      );
    });

    test('a count the lifter sets is theirs: nothing to put back', () {
      final low = smart(readiness: _lighter);
      final cut = low.routine.slots.indexed.firstWhere(
        (e) => low.cutAt(e.$1) > 0,
      );
      final edited = low.withWorkingSets(cut.$1, 2);
      expect(edited.cutAt(cut.$1), 0);
      final start = smartStartOf(edited.planToStart('S'), edited.readiness);
      expect(start.removed.containsKey(cut.$2.id), isFalse);
    });
  });
}
