import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/plan/edit/slot_edit.dart';

import '../../support/plan_builders.dart';

List<String?> _reps(Iterable<PlannedSet> sets) => [
  for (final set in sets) set.reps?.label,
];

void main() {
  final press = planSlot('d1.press', exercise: 'press', note: 'Elbows in');

  group('sets', () {
    test(
      'warm-ups are added as copies of the last and dropped from the end',
      () {
        final more = setWarmupCount(press, 3);
        expect(SlotSets.of(more).warmups, hasLength(3));
        expect(_reps(SlotSets.of(more).warmups), ['10', '10', '10']);
        expect(SlotSets.of(setWarmupCount(more, 0)).warmups, isEmpty);
        // The working sets are left alone.
        expect(SlotSets.of(setWarmupCount(more, 0)).working, hasLength(2));
      },
    );

    test('a first warm-up asks for nothing in particular', () {
      final bare = setWarmupCount(const Slot(id: 's', exerciseId: 'e'), 1);
      expect(bare.sets.single.toJson(), {'type': 'warmup'});
    });

    test('a working set is added like the last one', () {
      final more = addWorkingSet(press);
      expect(SlotSets.of(more).working, hasLength(3));
      expect(SlotSets.of(more).working.last.toJson(), {
        'reps': '8-10',
        'rir': 1,
        'rest': 120,
      });
    });

    test('one working set can change without the others', () {
      final working = SlotSets.of(press).working;
      final edited = updateWorkingSet(press, 1, withReps(working[1], '12-15'));
      expect(_reps(SlotSets.of(edited).working), ['8-10', '12-15']);
      expect(SlotSets.of(removeWorkingSet(edited, 0)).working, hasLength(1));
    });

    test('a rep target can be a range, a time or words, or nothing', () {
      const set = PlannedSet();
      expect(withReps(set, ' 6-8 ').reps?.label, '6-8');
      expect(withReps(set, '45 s').reps?.isNumeric, isFalse);
      expect(withReps(set, 'AMRAP').reps?.label, 'AMRAP');
      expect(withReps(withReps(set, '8'), '  ').reps, isNull);
    });
  });

  group('effort target', () {
    test('a set can be left without RIR', () {
      final working = SlotSets.of(press).working;
      final edited = updateWorkingSet(press, 0, withRir(working[0], null));
      expect(
        [for (final set in SlotSets.of(edited).working) set.rir],
        [null, 1],
      );
      expect(edited.sets[1].toJson().containsKey('rir'), isFalse);
    });

    test('a whole exercise can be left without RIR, or get one', () {
      final none = setRirOfAll(press, null);
      expect(SlotSets.of(none).working.every((set) => set.rir == null), isTrue);
      final hard = setRirOfAll(none, 0);
      expect([for (final set in SlotSets.of(hard).working) set.rir], [0, 0]);
    });

    test('a warm-up never takes a RIR', () {
      final warmup = SlotSets.of(press).warmups.single;
      expect(withRir(warmup, 2).rir, isNull);
      expect(setRirOfAll(press, 2).sets.first.rir, isNull);
    });

    test('a new exercise starts with no RIR', () {
      final slot = newSlot(id: 's1', exerciseId: 'curl');
      expect(slot.sets, hasLength(3));
      expect(slot.sets.every((set) => set.rir == null), isTrue);
      expect(_reps(slot.sets), ['8-12', '8-12', '8-12']);
    });

    test('a timed exercise starts without a rep target', () {
      final slot = newSlot(
        id: 's1',
        exerciseId: 'plank',
        inputMode: SetInputMode.time,
      );
      expect(slot.inputMode, SetInputMode.time);
      expect(slot.sets.every((set) => set.reps == null), isTrue);
    });
  });

  group('rest', () {
    test('rest is set per set or for all, and cleared with nothing', () {
      final all = setRestOfAll(press, 90);
      expect(
        [for (final set in SlotSets.of(all).working) set.restSeconds],
        [90, 90],
      );
      expect(withRest(all.sets.last, 0).restSeconds, isNull);
      expect(withRest(all.sets.last, null).restSeconds, isNull);
    });
  });

  group('intensity sets', () {
    test('they go after the working sets, each kind with its own start', () {
      var slot = addIntensitySet(press, SetType.drop);
      slot = addIntensitySet(slot, SetType.hold);
      slot = addIntensitySet(slot, SetType.myoRep);
      expect(
        [for (final set in slot.sets) set.type],
        [
          SetType.warmup,
          SetType.working,
          SetType.working,
          SetType.drop,
          SetType.hold,
          SetType.myoRep,
        ],
      );
      final intensity = SlotSets.of(slot).intensity;
      expect(intensity[0].weightChange, '-25%');
      expect(intensity[1].holdSeconds, 30);
    });

    test('a second one of a kind repeats the first', () {
      var slot = addIntensitySet(press, SetType.drop);
      slot = updateIntensitySet(
        slot,
        0,
        patchSet(SlotSets.of(slot).intensity[0], {'weightChange': '-40%'}),
      );
      slot = addIntensitySet(slot, SetType.drop);
      expect(
        [for (final set in SlotSets.of(slot).intensity) set.weightChange],
        ['-40%', '-40%'],
      );
      expect(SlotSets.of(removeIntensitySet(slot, 0)).intensity, hasLength(1));
    });

    test('each kind keeps its own fields', () {
      final hold = patchSet(const PlannedSet(type: SetType.hold), {
        'holdSeconds': 20,
        'holdPosition': 'stretched',
      });
      expect((hold.holdSeconds, hold.holdPosition), (20, 'stretched'));
      final myo = patchSet(const PlannedSet(type: SetType.myoRep), {
        'reps': '3-5',
        'rest': 5,
        'allowExtraSets': true,
      });
      expect(
        (myo.reps?.label, myo.restSeconds, myo.allowExtraSets),
        ('3-5', 5, true),
      );
      expect(patchSet(myo, {'allowExtraSets': null}).allowExtraSets, isNull);
    });
  });

  group('slot fields', () {
    test('the note is the slot’s own, and nothing typed clears it', () {
      expect(
        withNote(press, ' Pause at the chest ').note,
        'Pause at the chest',
      );
      expect(withNote(press, '  ').note, isNull);
      expect(withRestNote(press, '2-3 min').restNote, '2-3 min');
    });

    test('how sets are recorded can change', () {
      final timed = withInputMode(press, SetInputMode.time);
      expect(timed.inputMode, SetInputMode.time);
      expect(
        withInputMode(timed, SetInputMode.numeric).toJson()['input'],
        null,
      );
    });

    test('another exercise keeps the slot, its id and its sets', () {
      final swapped = withExercise(
        Slot.fromJson({
          ...press.toJson(),
          'subs': ['dip'],
        }),
        'fly',
      );
      expect(swapped.id, press.id);
      expect(swapped.exerciseId, 'fly');
      expect(slotView(swapped)['sets'], slotView(press)['sets']);
      // The note and the substitutions described the old exercise.
      expect((swapped.note, swapped.substitutionIds), (null, null));
    });
  });
}
