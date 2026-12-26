import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/wellness/lighter_session.dart';

const _warmUp = PlannedSet(type: SetType.warmup);

Slot _slot(String id, List<PlannedSet> sets) =>
    Slot(id: id, exerciseId: id, sets: sets);

List<num?> _rir(Slot slot) => [
  for (final set in slot.sets)
    if (set.type == SetType.working) set.rir,
];

void main() {
  group('Go lighter', () {
    test('one more rep in reserve on working sets with a RIR target', () {
      final slot = _slot('squat', const [
        _warmUp,
        PlannedSet(rir: 2),
        PlannedSet(rir: 1),
        PlannedSet(),
      ]);
      final lighter = withOneMoreInReserve(slot);
      expect(_rir(lighter), [3, 2, null]);
      // The warm-up stays.
      expect(lighter.sets.first.type, SetType.warmup);
      expect(lighter.sets, hasLength(4));
    });

    test('no RIR target: the slot is left as it is, and no patch', () {
      final slot = _slot('curl', const [PlannedSet()]);
      expect(identical(withOneMoreInReserve(slot), slot), isTrue);
      expect(oneMoreInReservePatch(slot), isNull);
    });

    test('the patch keeps what the slot was patched with before', () {
      final slot = _slot('press', const [PlannedSet(rir: 2)]);
      final patch = oneMoreInReservePatch(slot, {'note': 'kept'})!;
      expect(patch['note'], 'kept');
      expect(patch['sets'], isNotNull);
    });

    test('one less in reserve takes it back, never under 0', () {
      final slot = _slot('squat', const [PlannedSet(rir: 0), PlannedSet()]);
      expect(_rir(withOneLessInReserve(withOneMoreInReserve(slot))), [0, null]);
      expect(_rir(withOneLessInReserve(slot)), [0, null]);
    });

    test('taking the patch back leaves nothing when it was all ours', () {
      final slot = _slot('press', const [PlannedSet(rir: 2)]);
      final patch = oneMoreInReservePatch(slot)!;
      expect(oneLessInReservePatch(slot, patch), isNull);
    });

    test('taking the patch back keeps what the lifter patched', () {
      final slot = _slot('press', const [PlannedSet(rir: 2)]);
      final patch = oneMoreInReservePatch(slot, {'note': 'kept'})!;
      expect(oneLessInReservePatch(slot, patch), {'note': 'kept'});
    });

    test('the patch counts from the slot as the lifter patched it', () {
      final slot = _slot('press', const [PlannedSet(rir: 2)]);
      final edited = {
        'sets': [
          {'rir': 1},
          {'rir': 1},
        ],
      };
      final patch = oneMoreInReservePatch(slot, edited)!;
      expect(patch['sets'], [
        {'x': 2, 'rir': 2},
      ]);
      final back = oneLessInReservePatch(slot, patch)!;
      expect(back['sets'], [
        {'x': 2, 'rir': 1},
      ]);
    });
  });
}
