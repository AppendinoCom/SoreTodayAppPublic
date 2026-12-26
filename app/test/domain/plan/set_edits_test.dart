import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/slot_change.dart';
import 'package:soretoday/domain/plan/edit/slot_edit.dart';
import 'package:soretoday/domain/plan/edit/slot_patch.dart';
import 'package:soretoday/domain/program_resolver.dart';

Map<String, Object?> _set(String reps, num rir, {int rest = 120}) => {
  'reps': reps,
  'rir': rir,
  'rest': rest,
};

/// Three weeks of bench press that progress: RIR down, reps down, a set
/// more in week 3.
final _program = Program.fromJson({
  'id': 'p',
  'name': 'P',
  'exercises': [
    {'id': 'press', 'name': 'Bench press'},
  ],
  'days': [
    {
      'id': 'd1',
      'name': 'Upper',
      'slots': [
        {
          'id': 's',
          'exercise': 'press',
          'sets': [_set('8-10', 3), _set('8-10', 3)],
        },
      ],
    },
  ],
  'weeks': [
    <String, Object?>{},
    {
      'patches': {
        's': {
          'sets': [_set('6-8', 2), _set('6-8', 2)],
        },
      },
    },
    {
      'patches': {
        's': {
          'sets': [_set('4-6', 1), _set('4-6', 1), _set('4-6', 0)],
        },
      },
    },
  ],
});

Slot _slotIn(List<SlotChange> changes, int week) => resolveRunDay(
  _program,
  changes,
  cycle: 1,
  weekNumber: week,
  dayId: 'd1',
).slots.single;

/// The lasting change of [edit] made in week 1.
SlotChange _changeInWeek1(
  Slot Function(Slot slot) edit, {
  SlotChange? earlier,
}) {
  final before = _slotIn([?earlier], 1);
  return SlotChange(
    slotId: 's',
    cycle: 1,
    weekNumber: 1,
    dayId: 'd1',
    patch: composeSlotPatches(
      earlier?.patch,
      lastingSlotPatch(before, edit(before)),
    ),
    changedAt: DateTime.utc(2026, 12, 12),
  );
}

Slot _withSets(Slot slot, List<PlannedSet> sets) => Slot.fromJson({
  ...slot.toJson()..remove('sets'),
  'sets': [
    for (final set in sets) {...set.toJson(), 'type': set.type.name},
  ],
});

Slot _withRir(Slot slot, int index, num? rir) {
  final sets = [...slot.sets];
  final json = sets[index].toJson();
  if (rir == null) {
    json.remove('rir');
  } else {
    json['rir'] = rir;
  }
  sets[index] = PlannedSet.fromJson(json);
  return _withSets(slot, sets);
}

List<Object?> _of(Slot slot, Object? Function(PlannedSet set) field) => [
  for (final set in slot.sets) field(set),
];

void main() {
  test('the day it is made on, the change reads exactly as edited', () {
    final change = _changeInWeek1(
      (slot) => addIntensitySet(_withRir(slot, 0, 2), SetType.myoRep),
    );
    final today = _slotIn([change], 1);
    expect(_of(today, (s) => s.rir), [2, 3, null]);
    expect(today.sets.last.type, SetType.myoRep);
  });

  test('a RIR target moves by the same step in later weeks, never below '
      '0, and their reps and set counts stay as planned', () {
    final change = _changeInWeek1((slot) => _withRir(slot, 0, 2));
    final week2 = _slotIn([change], 2), week3 = _slotIn([change], 3);
    expect(_of(week2, (s) => s.rir), [1, 2]);
    expect(_of(week2, (s) => s.reps?.label), ['6-8', '6-8']);
    expect(_of(week3, (s) => s.rir), [0, 1, 0]);
    expect(_of(week3, (s) => s.reps?.label), ['4-6', '4-6', '4-6']);
  });

  test('a RIR target turned off is off in every week', () {
    final change = _changeInWeek1(
      (slot) => _withRir(_withRir(slot, 0, null), 1, null),
    );
    expect(_of(_slotIn([change], 3), (s) => s.rir), [null, null, 0]);
  });

  test('reps changed apply where a week planned the same reps; a week '
      'with its own reps keeps them', () {
    final change = _changeInWeek1((slot) {
      final sets = [...slot.sets];
      sets[0] = PlannedSet.fromJson({...sets[0].toJson(), 'reps': '10-12'});
      return _withSets(slot, sets);
    });
    expect(_of(_slotIn([change], 1), (s) => s.reps?.label), ['10-12', '8-10']);
    expect(_of(_slotIn([change], 2), (s) => s.reps?.label), ['6-8', '6-8']);
  });

  test('an intensity set added goes into every later week after its own '
      'working sets', () {
    final change = _changeInWeek1(
      (slot) => addIntensitySet(slot, SetType.myoRep),
    );
    final week3 = _slotIn([change], 3);
    expect(_of(week3, (s) => s.type), [
      SetType.working,
      SetType.working,
      SetType.working,
      SetType.myoRep,
    ]);
    expect(_of(week3, (s) => s.rir), [1, 1, 0, null]);
  });

  test('a set added copies each week\'s own last set; one taken away '
      'takes away each week\'s last', () {
    final added = _changeInWeek1(addWorkingSet);
    expect(_of(_slotIn([added], 2), (s) => s.reps?.label), [
      '6-8',
      '6-8',
      '6-8',
    ]);
    expect(_of(_slotIn([added], 3), (s) => s.rir), [1, 1, 0, 0]);

    final removed = _changeInWeek1(
      (slot) => _withSets(slot, slot.sets.take(1).toList()),
    );
    expect(_of(_slotIn([removed], 3), (s) => s.rir), [1, 1]);
  });

  test('a second lasting change keeps the first', () {
    final first = _changeInWeek1((slot) => _withRir(slot, 0, 2));
    final second = _changeInWeek1(
      (slot) => addIntensitySet(slot, SetType.drop),
      earlier: first,
    );
    final week2 = _slotIn([first, second], 2);
    expect(_of(week2, (s) => s.rir), [1, 2, null]);
    expect(week2.sets.last.type, SetType.drop);
  });
}
