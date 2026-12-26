import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/plan/edit/day_edit.dart';
import 'package:soretoday/domain/plan/edit/slot_edit.dart';

import '../../support/plan_builders.dart';

void main() {
  final day = Routine(
    id: 'd1',
    name: 'Push',
    slots: [planSlot('a'), planSlot('b'), planSlot('c'), planSlot('d')],
  );

  Map<String, String?> groups(Routine day) => {
    for (final slot in day.slots) slot.id: slot.supersetGroup,
  };

  test('a day is renamed without touching its slots', () {
    final renamed = renameDay(day, '  Chest and arms ');
    expect(renamed.name, 'Chest and arms');
    expect(slotIds(renamed), slotIds(day));
  });

  test('a slot moves up, down and to either end', () {
    expect(slotIds(moveSlot(day, 0, 2)), ['b', 'c', 'a', 'd']);
    expect(slotIds(moveSlot(day, 3, 0)), ['d', 'a', 'b', 'c']);
    expect(slotIds(moveSlot(day, 1, 9)), ['a', 'c', 'd', 'b']);
    expect(slotIds(moveSlot(day, 2, 2)), slotIds(day));
  });

  test('a slot is added at the end or where asked', () {
    final curl = newSlot(id: 'e', exerciseId: 'curl');
    expect(slotIds(addSlot(day, curl)), ['a', 'b', 'c', 'd', 'e']);
    expect(slotIds(addSlot(day, curl, at: 1)), ['a', 'e', 'b', 'c', 'd']);
  });

  test('a slot is removed, and put back where it was', () {
    final without = removeSlot(day, 'b');
    expect(slotIds(without), ['a', 'c', 'd']);
    expect(slotIds(addSlot(without, day.slots[1], at: 1)), slotIds(day));
    expect(removeSlot(day, 'nope'), same(day));
  });

  test('a slot is replaced by its edited self, keeping its place', () {
    final edited = updateSlot(day, withExercise(day.slots[2], 'dip'));
    expect(slotIds(edited), slotIds(day));
    expect(edited.slots[2].exerciseId, 'dip');
  });

  group('supersets', () {
    test('two neighbours become a superset with a free name', () {
      final grouped = groupWithNext(day, 'a');
      expect(groups(grouped), {'a': 'A', 'b': 'A', 'c': null, 'd': null});
      expect(groups(groupWithNext(grouped, 'c')), {
        'a': 'A',
        'b': 'A',
        'c': 'B',
        'd': 'B',
      });
    });

    test('a superset takes the next exercise in', () {
      final three = groupWithNext(groupWithNext(day, 'a'), 'b');
      expect(groups(three), {'a': 'A', 'b': 'A', 'c': 'A', 'd': null});
    });

    test('two supersets joined become one', () {
      final pairs = groupWithNext(groupWithNext(day, 'a'), 'c');
      expect(groups(groupWithNext(pairs, 'b')).values.toSet(), {'A'});
    });

    test('the last slot and grouped neighbours have nothing to group', () {
      expect(canGroupWithNext(day, 'd'), isFalse);
      expect(canGroupWithNext(groupWithNext(day, 'a'), 'a'), isFalse);
      expect(canGroupWithNext(day, 'a'), isTrue);
      expect(groupWithNext(day, 'd'), same(day));
    });

    test('leaving a superset of two ends it', () {
      final grouped = groupWithNext(day, 'a');
      expect(groups(ungroup(grouped, 'a')).values.nonNulls, isEmpty);
    });

    test('leaving a superset of three keeps the other two', () {
      final three = groupWithNext(groupWithNext(day, 'a'), 'b');
      expect(groups(ungroup(three, 'b')), {
        'a': 'A',
        'b': null,
        'c': 'A',
        'd': null,
      });
    });

    test('removing an exercise ends the superset it leaves alone', () {
      final grouped = groupWithNext(day, 'a');
      expect(groups(removeSlot(grouped, 'b')), {
        'a': null,
        'c': null,
        'd': null,
      });
    });

    test('a slot dragged out of its superset leaves it', () {
      final three = groupWithNext(groupWithNext(day, 'a'), 'b');
      expect(groups(moveSlot(three, 0, 3)), {
        'b': 'A',
        'c': 'A',
        'd': null,
        'a': null,
      });
      // A superset left with one exercise is none.
      final two = groupWithNext(day, 'a');
      expect(groups(moveSlot(two, 1, 3)).values.nonNulls, isEmpty);
    });

    test('a slot dragged between two of a superset joins it', () {
      final three = groupWithNext(groupWithNext(day, 'a'), 'b');
      final joined = moveSlot(three, 3, 1);
      expect(slotIds(joined), ['a', 'd', 'b', 'c']);
      expect(groups(joined).values, everyElement('A'));
    });

    test('a slot moved inside its superset stays in it', () {
      final three = groupWithNext(groupWithNext(day, 'a'), 'b');
      final moved = moveSlot(three, 0, 2);
      expect(slotIds(moved), ['b', 'c', 'a', 'd']);
      expect(groups(moved), {'b': 'A', 'c': 'A', 'a': 'A', 'd': null});
    });
  });
}
