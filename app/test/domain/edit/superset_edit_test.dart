import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/plan/edit/slot_edit.dart';
import 'package:soretoday/domain/plan/edit/superset_edit.dart';

import '../../support/plan_builders.dart';

void main() {
  // a, then the superset A of b, c and d (three exercises), then e.
  final day = Routine(
    id: 'd1',
    name: 'Push',
    slots: [
      planSlot('a'),
      planSlot('b', superset: 'A'),
      planSlot('c', superset: 'A'),
      planSlot('d', superset: 'A'),
      planSlot('e'),
    ],
  );

  Map<String, String?> groups(Routine day) => {
    for (final slot in day.slots) slot.id: slot.supersetGroup,
  };

  List<List<String>> blocks(Routine day) => [
    for (final block in slotBlocks(day)) [for (final s in block.slots) s.id],
  ];

  test('a day is listed as exercises and supersets', () {
    expect(blocks(day), [
      ['a'],
      ['b', 'c', 'd'],
      ['e'],
    ]);
    final keys = [for (final block in slotBlocks(day)) block.key];
    expect(keys, ['slot.a', 'superset.A.0', 'slot.e']);
  });

  test('a superset moves as one, and nothing lands inside it', () {
    expect(slotIds(moveBlock(day, 1, 0)), ['b', 'c', 'd', 'a', 'e']);
    expect(slotIds(moveBlock(day, 1, 2)), ['a', 'e', 'b', 'c', 'd']);
    final aDown = moveBlock(day, 0, 1);
    expect(slotIds(aDown), ['b', 'c', 'd', 'a', 'e']);
    expect(groups(aDown)['a'], isNull);
    expect(groups(moveBlock(day, 1, 0)), groups(day));
  });

  test('the exercises of a superset are put in order within it', () {
    expect(slotIds(moveInSuperset(day, 'b', 2)), ['a', 'c', 'd', 'b', 'e']);
    expect(slotIds(moveInSuperset(day, 'd', 0)), ['a', 'd', 'b', 'c', 'e']);
    expect(groups(moveInSuperset(day, 'd', 0)), groups(day));
  });

  test('unlinking leaves every exercise on its own, in place', () {
    final unlinked = unlinkSuperset(
      updateSlots(day, setRoundRest(supersetOf(day, 'c')!.slots, 90)),
      'c',
    );
    expect(slotIds(unlinked), slotIds(day));
    expect(groups(unlinked).values, everyElement(isNull));
    expect(unlinked.slots[1].supersetRestSeconds, isNull);
    expect(blocks(unlinked), hasLength(5));
  });

  test('taking one out puts it below the superset; the last pair stays', () {
    final out = takeOutOfSuperset(day, 'c');
    expect(slotIds(out), ['a', 'b', 'd', 'c', 'e']);
    expect(groups(out), {'a': null, 'b': 'A', 'd': 'A', 'c': null, 'e': null});
    final pair = takeOutOfSuperset(out, 'b');
    expect(slotIds(pair), ['a', 'd', 'b', 'c', 'e']);
    expect(groups(pair).values, everyElement(isNull));
  });

  test('a superset is removed whole', () {
    expect(slotIds(removeSuperset(day, 'c')), ['a', 'e']);
  });

  test('an exercise added to a superset takes its rounds and rest', () {
    final rested = updateSlots(
      day,
      setRoundRest(supersetOf(day, 'b')!.slots, 75),
    );
    final added = addToSuperset(
      rested,
      'b',
      newSlot(id: 'f', exerciseId: 'curl'),
    );
    expect(slotIds(added), ['a', 'b', 'c', 'd', 'f', 'e']);
    final f = added.slots[4];
    expect(f.supersetGroup, 'A');
    expect(SlotSets.of(f).working, hasLength(2));
    expect(f.supersetRestSeconds, 75);
    expect(SlotSets.of(f).working.map((s) => s.restSeconds), [75, 75]);
  });

  group('rounds', () {
    final members = supersetOf(day, 'b')!.slots;

    test('are the most working sets of any exercise', () {
      expect(supersetRoundCount(members), 2);
      final uneven = [addWorkingSet(members[0]), members[1]];
      expect(supersetRoundCount(uneven), 3);
    });

    test('change for every exercise at once', () {
      final four = setRoundCount(members, 4);
      expect([for (final s in four) SlotSets.of(s).working.length], [4, 4, 4]);
      // A new round repeats the exercise's last set.
      expect(SlotSets.of(four[0]).working[3].reps?.label, '8-10');
      final one = setRoundCount(four, 0);
      expect([for (final s in one) SlotSets.of(s).working.length], [1, 1, 1]);
    });

    test('one round is taken out of every exercise, never the last', () {
      final three = setRoundCount(members, 3);
      final edited = [
        updateWorkingSet(
          three[0],
          1,
          withReps(SlotSets.of(three[0]).working[1], '5'),
        ),
        ...three.skip(1),
      ];
      final two = removeRound(edited, 1);
      expect([for (final s in two) SlotSets.of(s).working.length], [2, 2, 2]);
      expect(SlotSets.of(two[0]).working.map((s) => s.reps?.label), [
        '8-10',
        '8-10',
      ]);
      final last = setRoundCount(members, 1);
      expect(removeRound(last, 0), last);
    });

    test('rest after the round is what the workout rests', () {
      // Each set rests 2 minutes: the round does too.
      expect(supersetRoundRest(members), 120);
      final rested = setRoundRest(members, 90);
      expect(supersetRoundRest(rested), 90);
      for (final slot in rested) {
        expect(slot.supersetRestSeconds, 90);
        expect(SlotSets.of(slot).working.map((s) => s.restSeconds), [90, 90]);
      }
      // A longer rest of one set is what the workout would take.
      final longer = [setRestOfAll(rested[0], 150), ...rested.skip(1)];
      expect(supersetRoundRest(longer), 150);
      final none = setRoundRest(rested, null);
      expect(supersetRoundRest(none), isNull);
      expect(none.every((s) => s.supersetGroup == 'A'), isTrue);
    });

    test('warm-ups stay each exercise\'s own', () {
      final warmed = [setWarmupCount(members[0], 2), ...members.skip(1)];
      final four = setRoundCount(setRoundRest(warmed, 60), 4);
      expect(SlotSets.of(four[0]).warmups, hasLength(2));
      expect(SlotSets.of(four[1]).warmups, hasLength(1));
      // The round's rest is not the warm-ups'.
      expect(SlotSets.of(four[0]).warmups.first.restSeconds, 30);
    });
  });

  test('a superset that comes back in the stored shape reads the same', () {
    final stored = Routine.fromJson(
      updateSlots(day, setRoundRest(supersetOf(day, 'b')!.slots, 90)).toJson(),
    );
    expect(blocks(stored), blocks(day));
    expect(supersetRoundRest(supersetOf(stored, 'b')!.slots), 90);
    expect(stored.slots[1], isA<Slot>());
  });
}
