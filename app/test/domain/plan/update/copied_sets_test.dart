import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/slot_change.dart';
import 'package:soretoday/domain/plan/update/copied_sets.dart';
import 'package:soretoday/domain/program_resolver.dart';

import 'update_fixture.dart';

/// A swap as the old app made it: with every field of the exercise in it.
SlotChange _swap(String slotId, List<Map<String, Object?>> sets) => SlotChange(
  slotId: slotId,
  cycle: 1,
  weekNumber: 1,
  dayId: 'd1',
  patch: {
    'exercise': 'dip',
    'note': null,
    'warmups': [
      {'reps': '10'},
    ],
    'sets': sets,
    'extensions': null,
    'technique': null,
    'restNote': '2 min',
    'input': null,
  },
);

void main() {
  final old = twoDayPlan();
  final corrected = twoDayPlan(effort: [1, 0], pressReps: '6-8', version: '2');

  Slot trained(List<SlotChange> swaps, {int week = 2}) => resolveRunDay(
    corrected,
    swaps,
    cycle: 1,
    weekNumber: week,
    dayId: 'd1',
  ).slots.first;

  List<(String?, num?)> working(Slot slot) => [
    for (final set in slot.sets)
      if (set.type == SetType.working) (set.reps?.label, set.rir),
  ];

  test('a swap that copied the sets of the plan follows the new ones', () {
    final swap = _swap('d1.press', const [
      {'reps': '8-10', 'rir': 0, 'rest': 120},
      {'reps': '8-10', 'rir': 1, 'rest': 120},
    ]);
    expect(working(trained([swap])), [('8-10', 0), ('8-10', 1)]);

    final following = withoutCopiedSets([swap], plans: [old]);
    expect(following.single.patch, {'exercise': 'dip', 'note': null});
    final slot = trained(following);
    expect(slot.exerciseId, 'dip');
    expect(working(slot), [('6-8', 1), ('6-8', 0)]);
  });

  test('the sets of another week of the plan are a copy, too', () {
    final swap = SlotChange(
      slotId: 'd2.squat',
      cycle: 1,
      weekNumber: 1,
      dayId: 'd2',
      patch: const {
        'exercise': 'dip',
        'sets': [
          {'reps': '5', 'rir': 1},
        ],
      },
    );
    expect(withoutCopiedSets([swap], plans: [old]).single.patch, {
      'exercise': 'dip',
    });
  });

  test('sets the lifter changed stay changed, over the new ones', () {
    // One more set than planned; the first one is the plan's.
    final swap = _swap('d1.press', const [
      {'reps': '8-10', 'rir': 0, 'rest': 120},
      {'reps': '8-10', 'rir': 1, 'rest': 120},
      {'reps': '15', 'rir': 2},
    ]);
    final following = withoutCopiedSets([swap], plans: [old]);
    expect(working(trained(following)), [('6-8', 1), ('6-8', 0), ('15', 2)]);
  });

  test('other swaps and those left as they are do not change', () {
    final swap = _swap('d1.press', const [
      {'reps': '8-10', 'rir': 0, 'rest': 120},
      {'reps': '8-10', 'rir': 1, 'rest': 120},
    ]);
    const plain = SlotChange(
      slotId: 'd1.row',
      cycle: 1,
      weekNumber: 1,
      dayId: 'd1',
      patch: {'exercise': 'dip', 'restNote': '2 min'},
    );
    const back = SlotChange(
      slotId: 'd1.row',
      cycle: 2,
      weekNumber: 1,
      dayId: 'd1',
    );
    final swaps = [swap, plain, back, _swap('gone', const [])];
    final result = withoutCopiedSets(swaps, plans: [old], left: {'d1.press'});
    expect(
      [for (final each in result) each.toJson()],
      [for (final each in swaps) each.toJson()],
    );
  });
}
